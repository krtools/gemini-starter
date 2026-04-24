# Rules: Refunds

Status: Confirmed
Date: 2026-04-22
Implementation: src/services/refunds.ts
Related spec: docs/specs/001-refund-support.md

<!--
  EXAMPLE DOCUMENT — reference only.
  Produced via the domain-rules skill and then reviewed/corrected by the user.
  Note the stable IDs (R1, I1, E1) that tests and logic-reviewer will cite.
-->

## Sources

- `docs/specs/001-refund-support.md` (primary)
- Slack message from Finance 2026-04-18 (reason code list)
- User confirmation 2026-04-19 (same-currency assumption, append-only)

## Rules

- **R1.** A refund may only be issued against a charge in `settled` state. Any other state returns `CHARGE_NOT_REFUNDABLE`. Source: spec §Success criteria 3.
- **R2.** The sum of refund amounts against a single charge must not exceed the charge's original amount. Partial refunds stack. Source: spec §Open questions 1 (resolved).
- **R3.** Refund amount must be a positive integer in cents. Zero and negative amounts return `INVALID_AMOUNT`. Source: implicit from spec; confirmed by user 2026-04-19.
- **R4.** Refund currency must equal the original charge's currency. Cross-currency refunds return `CURRENCY_MISMATCH`. Source: spec §Assumptions 1.
- **R5.** Refund reason code must be one of: `duplicate_charge`, `service_not_delivered`, `quality_issue`, `policy_goodwill`, `other_see_note`. Any other value returns `INVALID_REASON`. Source: Finance Slack 2026-04-18.
- **R6.** When reason code is `other_see_note`, the `note` field is required (non-empty after trim). Other reason codes may optionally include a note. Source: Finance Slack 2026-04-18.
- **R7.** A successful refund emits a `refund_issued` audit event containing: refund ID, charge ID, amount, reason, agent ID, timestamp. Source: spec §Success criteria 5.

## Invariants

- **I1.** For any charge, `SUM(refunds.amount WHERE charge_id = X) <= charges.amount WHERE id = X`. Example violation: two concurrent `issueRefund` calls each pass the check independently and both write, exceeding the cap.
- **I2.** `refunds` is append-only. No UPDATE, no DELETE, ever. Example violation: a hotfix "correcting" a refund by mutating the row loses the audit trail.
- **I3.** Every refund row has a non-null `stripe_refund_id`. Example violation: a refund exists in our DB but was never confirmed by Stripe, meaning the customer was never actually refunded.
- **I4.** Every refund row has a corresponding `refund_issued` audit event with the same refund ID.

## Edge cases

- **E1.** Concurrent refunds against the same charge: must serialize. Use `SELECT ... FOR UPDATE` on the charge row before computing the refundable remainder. Expected: second request sees the first's effect and either succeeds (if room) or rejects with `REFUND_EXCEEDS_REMAINING`.
- **E2.** Stripe returns success but DB write fails: orphaned refund in Stripe. Expected: the idempotency key ensures a retry reaches Stripe as a no-op; the reconciliation job (out of scope for this doc, referenced as future work) catches any remaining orphans.
- **E3.** Stripe returns an error (e.g. `charge_already_refunded`): we do NOT write to our DB. Return the error code mapped to our error taxonomy.
- **E4.** Refund amount exactly equals remaining refundable: allowed. The charge's remaining becomes zero; future refund attempts return `REFUND_EXCEEDS_REMAINING`.
- **E5.** Charge was settled in a different currency than the site default: R4 still applies. Refund must be in the charge's original currency, which is stored on the charge row.

## Boundary conditions

- **Zero amount:** rejected per R3 (`INVALID_AMOUNT`).
- **Negative amount:** rejected per R3 (type system prevents at compile time via `Cents` branded type; runtime guard as defense-in-depth).
- **Amount = 1 cent:** allowed.
- **Amount = charge total:** allowed (full refund); future refunds rejected.
- **Amount > charge remaining:** rejected (`REFUND_EXCEEDS_REMAINING`).
- **Very large amounts:** our DB uses `int8` (bigint) for cents; max is ~9 quintillion cents. Not a practical concern.
- **Unicode in note:** allowed. Stored as UTF-8. No length limit; DB column is `text`.
- **Precision:** all amounts are integer cents. No floats anywhere in money math. Ever.

## Assumptions

All confirmed as of 2026-04-19.

- **A1.** Refund amounts are stored in the charge's original currency, not converted. Confirmed.
- **A2.** Agent ID is the internal auth user ID (UUID), not email. Confirmed.
- **A3.** Refunds do not trigger subscription state changes (no auto-cancel on full refund). **Pending user confirmation — DO NOT PROCEED past implementation without answer.**

## Out of scope

- Customer-initiated refunds (separate spec)
- Automated policy enforcement (e.g. time-limit on refunds)
- Multi-charge refunds (refunding across multiple original charges in one transaction)
- Chargebacks — different code path entirely, routed through `src/services/chargebacks.ts`
- Cross-currency refunds — explicitly rejected per R4

## Change log

- 2026-04-21: Initial draft produced via domain-rules skill.
- 2026-04-22: R4 and A1 added after user flagged currency ambiguity. A3 still open.
