# Impact rubric

Use this when the project has no impact or risk scale of its own. It borrows the shape of change-risk assessment used in change management (impact × reversibility, with hard triggers for sensitive areas) and applies it to a code change.

Score each dimension 0, 1 or 2. Score the change as you would actually implement it, after investigation — not the size of the user's sentence.

| Dimension | 0 | 1 | 2 |
| --- | --- | --- | --- |
| **Footprint** — how much code is touched | One function or file, local | Several files within one module or layer | Multiple modules, layers, packages or services |
| **Contracts** — interfaces others rely on (public/internal APIs, events, CLI flags, config keys, file formats, user-facing flows) | None changed | Additive, backward compatible | Breaking, or consumers must change in step |
| **Data** — persistent state | No change | Additive (new field/table, nullable column) | Transforming or destructive migration, backfill, change of meaning of existing data |
| **Business rules** — what the domain/users experience | No visible behaviour change (refactor, restoring clearly intended behaviour) | One rule or flow changes | New domain concept, or several rules/flows change |
| **Reversibility** — cost of undoing it | A revert undoes it | Needs coordination to undo (flag, deploy order, cache/queue drain) | Hard to undo (data loss, external consumers, published contract, security-sensitive) |
| **Uncertainty** — how settled the what and how are | Requirements and approach clear | A few open questions | Unclear requirements or several viable approaches with real trade-offs |

## Level

- **Low**: total 0–3
- **Medium**: total 4–7
- **High**: total 8–12

## Overrides (raise the level, never lower it)

- Any **2** in Contracts, Data or Reversibility → at least **Medium**.
- Touches authentication, authorisation, payments, personal data, or cryptography → at least **Medium**.
- **Uncertainty 2** → at least **Medium**: the interview exists precisely to remove that uncertainty.
- Two or more dimensions at **2** → **High**.

## Presenting it

Keep it to a table and a line:

| Dimension | Score | Why |
| --- | --- | --- |
| Footprint | 1 | `cart/` service + controller |
| Contracts | 1 | new optional `coupon` field on `POST /orders` |
| Data | 1 | nullable `coupon_code` column |
| Business rules | 1 | discount applied before tax |
| Reversibility | 0 | revert + drop column |
| Uncertainty | 1 | stacking rules unclear |

**Total 5/12 → Medium.**

Mention any override that fired. A bug fix's score reflects the fix: a one-line guard is usually low, while a bug caused by a wrong data model can be high.
