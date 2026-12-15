---
name: consider-change-council
description: Runs the consider-change design workflow through a council of independent AI delegates in parallel — Claude Opus and Gemini Neon by default, plus GPT Astra when asked — via GitHub Copilot, then merges their findings, impact ratings and questions into one hybrid design and leads a single decision interview. Use whenever the user wants several models, a second opinion, a council, a panel or a cross-check on how to approach a feature, change or bug fix ("ask the council…", "get Gemini's take too", "consider this with three delegates", "triangulate how we should…"), or invokes consider-change-council by name. For a single-model design discussion use consider-change instead; not for direct "implement X" commands.
---

# Consider Change — Council

Run [consider-change](../consider-change/SKILL.md) with several independent delegates at once, then act as the chair: merge what they found, settle what they disagree on with evidence, and put only the genuinely open decisions to the user — once, in one voice, in consider-change's question format.

The point of the council is independence. Different models notice different callers, edge cases and risks, and a recommendation that two models reach separately is worth more than one model's guess. So delegates work blind to each other, and you do the reconciliation.

You need the consider-change skill: read its `SKILL.md` now if it isn't already in context. Everything there still applies — read-only until approval, impact rubric, design tree, numbered yes-format questions, final design summary, decision records. This skill only changes *how the first assessment is produced*.

## The council

| Delegate | Model (via GitHub Copilot) | When |
| --- | --- | --- |
| **Opus** | Claude Opus | always |
| **Neon** | Gemini Neon | always |
| **Astra** | GPT Astra | only when the user asks for three delegates, "the full council", or names GPT/Astra |

Default to two. Add Astra only on request — it costs a third run and rarely changes a low-impact answer. If the user asks mid-session ("bring in Astra too"), run Astra alone on the current request (`--only astra`) and fold its report into the synthesis.

All delegates run through the GitHub Copilot CLI (`copilot`), each as its own headless, read-only process with a different `--model`. Model IDs are set by environment variables with defaults in `scripts/run_council.sh` (`COUNCIL_MODEL_OPUS`, `COUNCIL_MODEL_NEON`, `COUNCIL_MODEL_ASTRA`). If Copilot rejects a model name, run `copilot --help` to see the accepted `--model` values, rerun with the matching ID in the variable, and tell the user which ID you used so they can make it permanent.

## 1. Frame the request

Before launching anything, write the request down so every delegate gets the same brief. Restate the user's ask, add any context from the conversation that the code can't tell them (constraints the user mentioned, earlier decisions, what's out of scope), and name the project root. Keep it factual — don't steer the delegates toward your own preferred design, or you lose the independent second look you came for.

Save it as `request.md` in a run folder under the scratchpad or `/tmp` (not in the project — the project stays untouched until approval).

Do your own quick orientation in parallel only if it helps you judge the reports later; the delegates do the deep investigation.

## 2. Convene the council

Launch all delegates in parallel with the bundled script, from the project root:

```bash
bash <this-skill>/scripts/run_council.sh --request <run>/request.md --out <run> [--with-astra]
```

The script builds each delegate's prompt from [references/delegate-brief.md](references/delegate-brief.md) plus the consider-change skill and its references, starts one `copilot -p … --model …` per delegate in the background, waits for all of them (with a timeout), and writes `<run>/<delegate>.md` with each report and `<run>/<delegate>.log` with its stderr. It also compares `git status` before and after and warns if any delegate changed the project. Run it in the background if your harness supports that and keep the user posted; a delegate can take several minutes on a large codebase.

Each delegate does consider-change's steps 1–3 *up to the first question round* and stops: it cannot talk to the user, so instead of asking it reports its findings, impact rating, design sketch, and the questions it would ask, with options and a recommendation.

If a delegate fails (CLI missing, auth expired, timeout, unknown model), say so plainly and continue with the reports you have — a council of one is still an assessment, but tell the user it wasn't cross-checked. If `copilot` itself is not installed or not signed in, stop and tell the user how to fix it (`npm install -g @github/copilot`, then `copilot` once to sign in) rather than silently falling back to a single model.

If the script warns that the project changed, show the user the changed paths and ask before reverting anything — don't clean up on your own.

## 3. Synthesise the hybrid

Read every report fully, then build one assessment. [references/synthesis.md](references/synthesis.md) has the detailed method; in short:

- **Facts**: merge findings. Where delegates agree, keep it. Where only one found something, or they contradict each other, check the code yourself — facts are settled by reading the code, never by majority vote and never by asking the user.
- **Impact**: re-score the rubric dimension by dimension using the merged facts. Show each delegate's total next to yours so the user sees the spread, and explain any dimension where they differed.
- **Design**: build the hybrid — take the strongest elements from each proposal (one delegate's data model, another's rollout or test plan) when they fit together, and say where each came from. When two approaches are genuinely incompatible, don't blend them into a compromise neither delegate would defend; turn the fork into a question.
- **Questions**: merge duplicates, drop ones the code answers, and turn every real disagreement between delegates into a question. Mark consensus recommendations and split ones differently (see the format below).

## 4. Present to the user

Open with a short **council report**, then continue exactly as consider-change does for the merged impact level (low → summarise and propose; medium/high → design summary plus the first question round).

```
## Council: <short title>   — Impact: <level> (<score>/12)
Delegates: Opus <score> · Neon <score> [· Astra <score>]

**Agreed**: the key findings all delegates reached.
**Caught by one**: findings only one delegate raised, each marked ✔ verified in code / ✘ not borne out.
**Disagreed**: where they split, in one line each — becomes a question below unless the code settled it.
**Hybrid**: one or two sentences on which parts of the design come from whom.
```

Then the design summary and questions. Questions keep consider-change's numbering and yes-format, with one addition — show where the recommendation comes from:

- **Consensus** — every delegate recommended the same option: `➡️ **Yes** = a) … — council consensus.`
- **Split** — delegates recommended different options: list each delegate's pick and reason in one line under the options, then give *your* recommendation as chair with the reason that broke the tie. The user should see the disagreement, not just its winner.
- **Raised by one** — only one delegate saw the decision at all: say who, so the user knows it wasn't cross-checked.

Keep consider-change's limit of about six questions per round; consensus questions on small points are the first to defer or bundle.

## 5. Continue the interview

From here you are the single voice. Run the remaining rounds, the final design summary, decision records and implementation exactly as consider-change describes — the council's job is done once the hybrid is on the table.

Reconvene the council only when it earns its cost: the user's answers open a large new branch of the design tree the delegates never considered, or a high-impact decision hinges on a fact you can't settle by reading the code. Then write a short follow-up request (the settled decisions plus the new question) and run the script again with that request; present the result as a mini council report before the question.

In the final design summary, keep a one-line note under **Decisions** for any decision where the council was split, so the reasoning survives into decision records.
