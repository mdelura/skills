#!/usr/bin/env bash
# Run consider-change delegates in parallel through the GitHub Copilot CLI.
#
# Usage (from the project root):
#   run_council.sh --request <request.md> --out <dir> [--with-astra] [--only <names>]
#
# Writes <dir>/<delegate>.md (report), <dir>/<delegate>.log (stderr),
# <dir>/<delegate>.prompt.md (the prompt sent) and <dir>/summary.txt.
#
# Environment:
#   COUNCIL_MODEL_OPUS   Copilot model ID for Claude Opus  (default below)
#   COUNCIL_MODEL_NEON   Copilot model ID for Gemini Neon  (default below)
#   COUNCIL_MODEL_ASTRA  Copilot model ID for GPT Astra    (default below)
#   COUNCIL_TIMEOUT      seconds per delegate (default 1200)
#   COPILOT_BIN          Copilot CLI executable (default: copilot)
#   COUNCIL_COPILOT_FLAGS extra flags appended to every copilot call
#   CONSIDER_CHANGE_DIR  path to the consider-change skill folder
#                        (default: ../consider-change next to this skill)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
CONSIDER_CHANGE_DIR="${CONSIDER_CHANGE_DIR:-$(dirname "$SKILL_DIR")/consider-change}"

MODEL_OPUS="${COUNCIL_MODEL_OPUS:-claude-opus-5.5}"
MODEL_NEON="${COUNCIL_MODEL_NEON:-gemini-neon}"
MODEL_ASTRA="${COUNCIL_MODEL_ASTRA:-gpt-astra}"
TIMEOUT="${COUNCIL_TIMEOUT:-1200}"
COPILOT_BIN="${COPILOT_BIN:-copilot}"

request="" out="" with_astra=0 only=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --request) request="$2"; shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --with-astra) with_astra=1; shift ;;
    --only) only="$2"; shift 2 ;;   # comma-separated, e.g. "astra" to add one delegate later
    -h|--help) sed -n '2,21p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

[[ -n "$request" && -f "$request" ]] || { echo "error: --request <file> is required and must exist" >&2; exit 2; }
[[ -n "$out" ]] || { echo "error: --out <dir> is required" >&2; exit 2; }
[[ -f "$CONSIDER_CHANGE_DIR/SKILL.md" ]] || {
  echo "error: consider-change skill not found at $CONSIDER_CHANGE_DIR (set CONSIDER_CHANGE_DIR)" >&2; exit 2; }
command -v "$COPILOT_BIN" >/dev/null 2>&1 || {
  echo "error: GitHub Copilot CLI '$COPILOT_BIN' not found." >&2
  echo "Install it with 'npm install -g @github/copilot' and run 'copilot' once to sign in." >&2
  exit 3; }

mkdir -p "$out"
project_root="$(pwd)"

# Delegate roster: name|model
roster=("opus|$MODEL_OPUS" "neon|$MODEL_NEON")
[[ $with_astra -eq 1 ]] && roster+=("astra|$MODEL_ASTRA")
if [[ -n "$only" ]]; then
  all=("opus|$MODEL_OPUS" "neon|$MODEL_NEON" "astra|$MODEL_ASTRA")
  roster=()
  IFS=',' read -ra wanted <<<"$only"
  for entry in "${all[@]}"; do
    for w in "${wanted[@]}"; do [[ "${entry%%|*}" == "$w" ]] && roster+=("$entry"); done
  done
  [[ ${#roster[@]} -gt 0 ]] || { echo "error: --only matched no delegate (opus, neon, astra)" >&2; exit 2; }
fi

build_prompt() {  # $1 = delegate display name
  cat "$SKILL_DIR/references/delegate-brief.md"
  printf '\n\n---\n\nYour delegate name: **%s**\nProject root: `%s`\n' "$1" "$project_root"
  printf '\n---\n\n# The consider-change skill\n\n'
  cat "$CONSIDER_CHANGE_DIR/SKILL.md"
  for ref in "$CONSIDER_CHANGE_DIR"/references/*.md; do
    [[ -f "$ref" ]] || continue
    printf '\n\n---\n\n# Reference: references/%s\n\n' "$(basename "$ref")"
    cat "$ref"
  done
  printf '\n\n---\n\n# The request\n\n'
  cat "$request"
}

git_state() { git -C "$project_root" status --porcelain 2>/dev/null || true; }
before="$(git_state)"

# Read-only guard rails. Copilot needs tool approval to run headless; writes are denied
# explicitly, and the git status comparison below catches anything that slips through.
guard_flags=(
  --allow-all-tools
  --deny-tool 'write'
  --deny-tool 'shell(rm)' --deny-tool 'shell(mv)' --deny-tool 'shell(cp)'
  --deny-tool 'shell(git commit)' --deny-tool 'shell(git push)' --deny-tool 'shell(git checkout)'
  --deny-tool 'shell(git reset)' --deny-tool 'shell(git stash)' --deny-tool 'shell(git switch)'
  --deny-tool 'shell(npm install)' --deny-tool 'shell(pip install)'
)
# shellcheck disable=SC2206
extra_flags=(${COUNCIL_COPILOT_FLAGS:-})

declare -A pids models
for entry in "${roster[@]}"; do
  name="${entry%%|*}"; model="${entry#*|}"
  case "$name" in opus) display="Opus" ;; neon) display="Neon" ;; astra) display="Astra" ;; esac
  build_prompt "$display" >"$out/$name.prompt.md"
  echo "starting $display ($model)…"
  (
    cd "$project_root"
    timeout "$TIMEOUT" "$COPILOT_BIN" -p "$(cat "$out/$name.prompt.md")" \
      --model "$model" "${guard_flags[@]}" "${extra_flags[@]}" \
      >"$out/$name.md" 2>"$out/$name.log"
  ) &
  pids[$name]=$!
  models[$name]="$model"
done

status=0
: >"$out/summary.txt"
for name in "${!pids[@]}"; do
  if wait "${pids[$name]}"; then
    line="$name (${models[$name]}): ok — $out/$name.md"
  else
    rc=$?
    status=1
    reason="exit $rc"; [[ $rc -eq 124 ]] && reason="timed out after ${TIMEOUT}s"
    line="$name (${models[$name]}): FAILED ($reason) — see $out/$name.log"
  fi
  [[ -s "$out/$name.md" ]] || line="$line [empty report]"
  echo "$line" | tee -a "$out/summary.txt"
done

after="$(git_state)"
if [[ "$before" != "$after" ]]; then
  {
    echo "WARNING: the project's git status changed while delegates ran."
    echo "Before:"; echo "${before:-  (clean)}"
    echo "After:";  echo "${after:-  (clean)}"
  } | tee -a "$out/summary.txt" >&2
  status=4
fi

exit $status
