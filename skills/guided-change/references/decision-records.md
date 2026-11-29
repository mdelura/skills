# Decision records

A decision record captures *that* a decision was made and *why*, so a future reader (human or agent) doesn't "fix" something that was deliberate or re-open a settled debate.

- **ADR — architecture decision record**: technical shape. Data model, integration pattern, technology with lock-in, module boundaries, migration strategy, deliberate deviation from the obvious approach.
- **BDR — business decision record**: domain rules and policy. "Coupons don't stack", "Refunds only within 30 days", "Deleted accounts are anonymised, not erased". These often live only in someone's head and get lost.

## Which decisions qualify

Propose a record only when all three hold:

1. **Hard to reverse** — changing your mind later costs real effort (migration, broken consumers, retraining users).
2. **Surprising without context** — a reasonable reader of the code would wonder "why on earth this way?"
3. **A real trade-off** — there were genuine alternatives and one was picked for specific reasons.

The interview's settled questions are the candidates; usually only a few pass. Easy-to-reverse or obvious choices don't need a record.

## Where they go

Follow the project's existing convention if there is one (`docs/adr/`, `docs/decisions/`, `adr/`, `architecture/decisions/`, an existing BDR folder, etc.) — match its numbering, filename style and template.

Otherwise use `docs/adr/` and `docs/bdr/`, created lazily when the first record is written. Number sequentially per folder: `0001-short-slug.md`. Scan the folder for the highest number and increment.

## Template

Keep it short; a record can be a paragraph. Include optional sections only when they carry something.

```md
# {NNNN}. {Short title of the decision}

- Status: accepted
- Date: {YYYY-MM-DD}

## Context
{What prompted the decision: the problem, forces, constraints. 1–4 sentences.}

## Decision
{What was decided, stated plainly.}

## Consequences
{Optional: non-obvious downstream effects, good and bad.}

## Considered options
{Optional: rejected alternatives and why, when the rejection isn't obvious.}
```

Status values: `proposed | accepted | deprecated | superseded by NNNN`. When a new record replaces an old one, update the old one's status.

## Offering them

Present the candidates as numbered questions in the session's usual yes-format, continuing the question numbering:

```
**Q12. Record these decisions?** (pick any)
- **a) ADR: Store drafts in a server-side table with 30-day TTL** ✅
- **b) BDR: Drafts are private to their author, never shared** ✅

➡️ **Yes** = write both, in `docs/adr/` and `docs/bdr/`.
```
