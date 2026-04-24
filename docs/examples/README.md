# Examples

Reference examples of what spec, plan, and rules documents look like when they're working well.

- `001-refund-support.spec.md` — a confirmed spec after 2-3 rounds of iteration
- `001-refund-support.plan.md` — the corresponding plan with 8 phases
- `refunds.rules.md` — the rules doc produced before implementation started

Read these once to calibrate. In real use, `specs/`, `plans/`, and `rules/` will fill up with your actual work; these examples stay here as a reference point.

The refund domain is useful as an example because it hits all the traps business logic usually falls into: money math, invariants, concurrent writes, external service coupling, and reason codes. If you can write this level of doc for your own domain, you're in good shape.
