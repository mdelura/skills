# Synthesising council reports

The goal is one assessment that is better than any single report: every real finding kept, every error dropped, every genuine disagreement surfaced as a choice for the user. Work through the reports in this order — facts first, because the rating, the design and the questions all rest on them.

## 1. Facts

Put every finding from every report into one list, grouped by area (module, data, contract, test, convention).

- **Agreed** (two or more delegates, consistent): keep. Spot-check the most load-bearing ones anyway; models can share a wrong assumption.
- **Unique** (one delegate only): verify in the code. Unique findings are where a council pays off — a caller the others missed, a test that pins the old behaviour — and also where hallucinations hide. Keep it if it holds, drop it if it doesn't, and note which it was in the council report.
- **Contradictory**: read the code and settle it. Never resolve a factual conflict by vote or by asking the user.
- **Unknowns** a delegate flagged: try to resolve them yourself; carry what remains into the risks section.

For a bug, compare root-cause claims especially carefully. If delegates point at different causes, reproduce or trace until one is confirmed; if you can't, present the competing hypotheses honestly rather than picking the most popular.

## 2. Impact

Re-score each rubric dimension against the merged facts — don't average the delegates' totals. A dimension where delegates differ by 2 points usually means one of them found something (or misread something); find out which. Apply overrides as consider-change's rubric says; if any delegate triggered an override, check whether it really applies.

Report your score as the council's, with each delegate's total beside it. If your level differs from all delegates', say why in one line.

## 3. Hybrid design

Lay the proposals side by side, layer by layer: business rules, data model, code placement, contracts/API, migration and rollout, tests.

- **Same approach in all**: adopt it; note "consensus".
- **Compatible differences**: combine the strongest parts — one delegate's schema, another's migration plan, a third's edge-case tests — and check the combination is coherent (the pieces must fit together, not just each be good). Attribute each borrowed part briefly.
- **Incompatible approaches** (e.g. store in a new table vs. extend an existing one): don't invent a halfway house. The fork becomes a question, with each approach as an option and the delegates' reasons as trade-offs.
- **A gap** none covered (rollout, failure behaviour, observability): add it yourself if it's needed, and say it came from the chair.

## 4. Questions

1. Pool every question from every report, including their "Later" lists.
2. Merge duplicates and near-duplicates; keep the clearest wording and the most concrete trade-offs from any version.
3. Drop questions the code answers — answer them in the findings instead.
4. Add a question for every incompatible design fork and every split recommendation that the code can't settle.
5. Classify each: **consensus**, **split** or **raised by one** (see SKILL.md for how each is shown).
6. Rebuild the design tree from the merged set and compute the first round's frontier as consider-change describes. Delegates often order questions differently; prerequisites decide, not who asked first.
7. Renumber continuously from the session's current question number.

When you break a tie as chair, give the reason that decided it — usually a fact from the code, a project convention, or reversibility (prefer the option that is cheaper to undo when the evidence is even).

## 5. Sanity check before presenting

- Every factual claim in your summary is verified or marked as a hypothesis.
- No delegate's real concern has silently disappeared — if you dropped one, you know why.
- The user can see where the council agreed and where it didn't.
- The first round still respects the ~six-question limit.
