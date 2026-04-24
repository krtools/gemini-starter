# docs/

Artifacts produced by the agent workflow. All committed to git so they're reviewable, diffable, and blamable.

## Folders

- **`specs/`** — Written by `requirements-analyst`. One spec per feature, numbered sequentially (`001-<slug>.md`). Captures the problem, success criteria, constraints, scope, assumptions, and open questions. Does NOT describe the solution.
- **`plans/`** — Written by `tech-planner`. Matches spec numbers. Breaks a confirmed spec into independently verifiable phases, affected files, risks, and rollback plan.
- **`rules/`** — Optional. Written via the `domain-rules` skill for business logic domains (money, state machines, regulated data). Each rule, invariant, and edge case has a stable ID (`R1`, `I1`, `E1`) so tests and reviewers can cite them.
- **`examples/`** — Reference examples of what good specs, plans, and rules docs look like. Read these once to calibrate expectations, then ignore them in day-to-day work.

## Naming

Sequential three-digit numbering keeps things in order without bikeshedding. A spec and its plan share the number:

```
docs/specs/001-refund-support.md
docs/plans/001-refund-support.md
```

Rules docs live next to the code they govern (`src/refunds.rules.md`) when the domain is single-file. For cross-cutting domains, they live in `docs/rules/<domain>.md`.

## Lifecycle

Status in each doc's frontmatter:
- `Draft` — Still being iterated on, not yet confirmed.
- `Confirmed` — User has signed off, downstream work can proceed.
- `Superseded` — Later spec/plan replaced this one. Keep the file; add a link to the successor.

Nothing is ever deleted from these folders. They're the record of what was decided and when.
