---
name: consider-change
description: Think a code change through with the user before writing it. Rates the impact of a feature, behaviour change or bug fix (low / medium / high), summarises and diagrams the business logic and implementation in Mermaid, grills the user through numbered decision rounds for medium/high changes, and offers architecture/business decision records. Use when the user is deliberating rather than commanding — asks you to consider, think through, weigh up or figure out how to add a feature, change existing behaviour or fix a bug ("how should we…", "what would it take to…", "I'm thinking about…", "not sure how to approach…"). Skip it when the user directly says to implement, add or fix something; just do that.
---

# Consider Change

Turn a change request into an agreed design before touching code. The user stays in charge of every *decision*; you do all the *legwork* (reading code, tracing flows, finding facts) so their attention goes only to choices that are genuinely theirs.

Stay read-only until the user approves the final design. Reading files, searching, and running existing tests or the app to observe behaviour are all fine; editing, creating, or deleting project files waits for the go-ahead.

## 1. Classify and investigate

Name the request type, because it shapes what you investigate:

- **Feature** — new behaviour. Find where it would plug in, the nearest existing pattern to imitate, and what it touches.
- **Change** — existing behaviour altered. Map the current behaviour precisely (this is the "before" you will diagram) and every caller or consumer that relies on it.
- **Bug** — behaviour differs from intent. Locate the root cause before rating anything: the rating is about the *fix*, and a one-line symptom can hide a design flaw. Reproduce it if you cheaply can (existing test, small script, running the app). If you cannot pin the cause down, say so and present the leading hypotheses as part of the assessment rather than guessing silently.

Investigate the codebase until you can describe the change concretely: which modules, which data, which contracts, which tests. For a broad sweep, dispatch exploration sub-agents when available and keep going with what you already know while they run. Facts are your job; never ask the user something the code can answer.

Also check for project conventions you should respect: `CLAUDE.md` / `AGENTS.md`, `CONTRIBUTING.md`, PR templates, existing `docs/adr/` or similar decision folders, glossaries like `CONTEXT.md`.

## 2. Rate the impact

If the project already defines a change-risk or impact scale (a PR template with a risk field, a contributing guide, a team convention in `CLAUDE.md`), use it and map its levels onto the low / medium / high paths below. Otherwise score the change with the rubric in [references/impact-rubric.md](references/impact-rubric.md): six dimensions, 0–2 each, plus a few overrides that bump the level.

Present the assessment compactly — a small table of the dimensions with a one-line reason each, the total, and the resulting level. The user can override the level ("treat it as medium"); accept that and follow the matching path. Re-rate whenever new information or an answer moves a dimension, and say so when the level changes.

## 3a. Low impact — summarise and propose

Tell the user it is low impact and why, then give the **design summary** (section 4) in its short form: a few sentences on business logic, a short list of implementation steps and files, and a diagram only when it clarifies something the prose does not (a changed branch in a flow, a before/after). If there are one or two small decisions, ask them using the question format below. End by proposing to start implementation and wait for the user's yes.

## 3b. Medium / high impact — grill through the design tree

Start with the design summary of what you already know (business logic and implementation, with diagrams), clearly marking what is still open. Then interview the user.

Map the open decisions as a **design tree**: every decision branches into the decisions that hang off it (choosing "store drafts server-side" opens "how long are drafts kept?"; choosing local storage does not). Work it in **rounds**. The **frontier** is every decision whose prerequisites are already settled — the questions you can ask *now* without guessing at answers you haven't heard. Ask the frontier in one round, then wait. A question whose answer depends on another question still open in this round belongs to a later round.

Keep a round to about **six questions** so each one gets real thought rather than a skim-and-yes. When the frontier is bigger, ask first the questions that unblock the most downstream decisions (usually business rules before implementation details, and the big structural forks before small conventions). Hold the rest for the next round, and say at the end of the round how many are waiting and what they cover.

Cover both layers: business decisions (rules, edge cases, who sees what, what happens on failure, what's out of scope) and implementation decisions (where the code lives, data shape, migration strategy, API shape, rollout, testing). Business decisions usually come first because implementation hangs off them.

### Question format

Number questions continuously across the whole session (round 2 starts where round 1 ended) so answers like "3 yes, 4 b" are never ambiguous. Each question states what is being decided, the options, the trade-offs, and your recommendation, worded so a plain **yes** accepts it:

```
**Q3. Should drafts be stored server-side?** (pick one)
Drafts currently live only in memory and vanish on reload.
- **a) Server-side table** — survives devices and reloads; needs a migration and a cleanup job. ✅ recommended
- **b) Browser localStorage** — no backend work; lost when switching devices, ~5 MB cap.
- **c) Both** — most resilient; two sources of truth to reconcile.

➡️ **Yes** = a) server-side table, because users already switch between phone and desktop (see `SessionService`).

---

**Q4. Which events should trigger an autosave?** (pick any)
- **a) Every 30 s while typing** ✅
- **b) On blur** ✅
- **c) On every keystroke** — simplest, but heavy on the API.

➡️ **Yes** = a + b.
```

Make the trade-offs concrete to this codebase — name the files, costs, and consequences — so the user understands what they are choosing, not just which label sounds nicer. When an option has a consequence the user might not anticipate (a breaking change, extra operational burden, a security implication), say it plainly.

Close each round with a one-line reply hint, e.g. *"Reply 'yes' to accept all recommendations, or answer by number (e.g. '3 yes, 4 a only')."* Anything the user doesn't address stays open — carry it to the next round rather than assuming the recommendation.

### Between rounds

After each answer: record the settled decisions, recompute the frontier (settled answers unblock new branches, and sometimes prune others), re-rate impact if needed, and ask the next round. Start each round with a short **settled so far** list so the user can catch a misunderstanding early.

The number of rounds follows the tree, not a quota: a medium change might settle in one or two rounds, a high one may take several. The interview is done when the frontier is empty — every branch visited, nothing silently assumed.

For high-impact changes, ask about **phasing** in the first round: whether to ship the work in independently shippable phases, with your proposed split. Phasing sits near the root of the tree — it decides which questions must be settled now and which can wait for a later phase — so it can't wait until the big choices are made. Refine the phase boundaries later as answers come in.

## 4. Final design summary

When every decision is settled (or immediately, for low impact), present the design summary. Read [references/diagrams.md](references/diagrams.md) to pick diagram types; use the diagram that fits the situation, not one of each.

```
## Design: <short title>   — Impact: <level> (<score>/12)

### Business logic
What changes for users / the domain, in plain language. Rules, edge cases, failure behaviour, and what is explicitly out of scope.
<diagram if it helps: flowchart, state, or user-facing sequence — before/after for changes and bugs>

### Implementation
Approach in a few sentences, then the concrete plan:
- files/modules to add or change, with what changes in each
- data / schema / migration changes
- contract changes (API, events, config) and compatibility
<diagram if it helps: sequence, class, ER, C4>

### Decisions
Numbered list of every settled decision with the chosen option (Q-numbers preserved).

### Verification
Tests to add or update, and how you will confirm it works.

### Risks & follow-ups
Anything known but deliberately deferred.
```

For low impact, collapse this to a few lines per heading and drop empty sections.

Ask the user to approve the design. On a correction, update the affected decisions (and anything downstream of them in the tree), then re-present only what changed.

## 5. Offer decision records (medium / high)

For medium and high impact changes, alongside the final summary, propose recording the decisions that deserve it as architecture decision records (ADRs) or business decision records (BDRs). Read [references/decision-records.md](references/decision-records.md) for which decisions qualify, where records go, and the template. Offer them as numbered questions in the same yes-format, listing each proposed record by title. Write only the ones the user accepts; they can be written before implementation (status *accepted*) so the code and the record land together.

If no decision qualifies, say so in one line rather than padding with trivial records.

## 6. Implement

Start once the user approves. Follow the approved plan; if reality contradicts a settled decision mid-implementation (a hidden caller, a constraint the code reveals), pause and put the new decision to the user in the same question format instead of improvising around it. Finish by reporting what changed against the plan, including anything that diverged and why.
