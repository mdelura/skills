# Diagrams

Diagrams exist to let the user confirm something faster than prose would. Draw one when it shows structure or flow the user needs to check; skip it when a sentence says the same thing. Two small focused diagrams beat one sprawling one — aim for roughly 15 nodes or fewer each.

Use Mermaid in ```` ```mermaid ```` fences. Label which layer a diagram belongs to (**Business logic** or **Implementation**) so the user knows what they are confirming.

## Choosing a type

| You need to show | Use | Layer |
| --- | --- | --- |
| A user journey or decision logic (what happens when…) | `flowchart` | Business |
| Lifecycle of an entity (order: draft → paid → shipped) | `stateDiagram-v2` | Business (or Implementation for internal states) |
| Interaction over time between user, components, services | `sequenceDiagram` | Either |
| Classes/types and their relationships | `classDiagram` | Implementation |
| Tables and relations, schema changes | `erDiagram` | Implementation |
| Where the change sits in the system (systems, containers, components) | `C4Context` / `C4Container` / `C4Component` — or a `flowchart` with `subgraph`s if C4 rendering is a problem | Implementation (High impact especially) |
| Phased rollout or migration steps | `flowchart LR` or `gantt` | Implementation |

Typical picks: low-impact bug fix → maybe one before/after flowchart or none; medium feature → a business flowchart or state diagram plus an implementation sequence diagram; high-impact change → add a C4 container/component view showing what moves.

## Showing change

Users confirm a *change*, so make the delta visible:

- **Before / after**: for changes and bugs, draw the current flow and the new flow side by side (two diagrams, or two `subgraph`s).
- **Highlight**: mark new or changed elements with a class and say what the colours mean.

```mermaid
flowchart TD
    A[Checkout submitted] --> B{Coupon provided?}
    B -- no --> D[Calculate tax]
    B -- yes --> C[Validate & apply discount]:::new
    C --> D
    D --> E[Create order]
    classDef new fill:#d4f8d4,stroke:#2e7d32
```
*Green = new.*

For a bug, mark the faulty path in the "before" diagram (e.g. a red class on the step where it goes wrong) and the corrected path in the "after".

## Syntax pitfalls

- Quote labels containing parentheses, colons, or other punctuation: `A["Validate (server)"]`.
- Avoid a node id of `end` in flowcharts; it is a reserved word.
- Keep `classDef` colours readable on both light and dark backgrounds (mid-tone fills, dark strokes).
- Mermaid renders in GitHub, most IDE markdown previews, and many chat UIs; in a plain terminal it shows as source, so make diagrams readable as text too (meaningful node labels, not `A1`, `A2`).
