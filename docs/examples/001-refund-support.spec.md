# Refund support for subscription customers

Status: Confirmed
Date: 2026-04-20
Owner: example

<!--
  EXAMPLE DOCUMENT — reference only. Delete or move before starting real work.
  This is what a spec produced by the requirements-analyst agent looks like
  after a few rounds of iteration with the user.
-->

## Problem

Customer support spends ~3 hours per week manually issuing refunds via the Stripe dashboard. We have no record of refund reasons in our own system, which makes it impossible to analyze patterns or detect abuse. Support also occasionally issues refunds that exceed the original charge, requiring manual correction.

## Users and use cases

- **Support agents** resolving billing complaints — need to issue partial or full refunds with a reason code, from our admin UI, without touching Stripe.
- **Finance** — needs a report of all refunds in a period, grouped by reason, for monthly close.
- **Engineering** (read-only) — needs to see refund history for a specific subscription when debugging.

Not in this cycle: customer-initiated self-serve refunds.

## Success criteria

1. Support can issue a refund against any settled charge from the admin UI in fewer than 30 seconds end-to-end.
2. Every refund record includes: charge ID, amount, currency, reason code, agent ID, timestamp, and optional free-text note.
3. Attempting to refund more than the remaining refundable amount on a charge returns a specific error code and does not call Stripe.
4. A CSV export of refunds for a date range is available via the admin UI.
5. Refund events appear in the subscription's audit log within 5 seconds of issuance.

## In scope

- Admin-UI button and form for issuing a refund
- Server-side refund endpoint with validation
- Persistence of refund records in our own DB (not just Stripe's)
- Reason code enum (to be defined during planning; finance will provide the list)
- CSV export endpoint for finance
- Audit log entry on every refund

## Out of scope

- Customer self-serve refunds (separate cycle)
- Automated refund policy enforcement (e.g. "only refund within 30 days")
- Chargeback handling
- Multi-currency conversion at refund time
- Partial refunds that span multiple charges
- UI for editing or deleting refund records (append-only)

## Constraints

- Must use Stripe as the refund rail. We are not migrating.
- Response to the admin UI must complete within 3 seconds at p95, including the Stripe API call.
- Compliance requires audit log entries for all financial actions; this must route through the existing audit-log service, not be bolted on.
- No new third-party dependencies beyond what's already in `package.json`.

## Open questions

1. ~~Should we allow multiple refunds against the same charge that sum to the original amount?~~ **Resolved:** Yes, up to the charge total. See R2.
2. ~~What's the reason code list?~~ **Resolved:** Finance provided: `duplicate_charge`, `service_not_delivered`, `quality_issue`, `policy_goodwill`, `other_see_note`.
3. What happens if Stripe returns an error after our DB write but before the user sees a response? (Pending — need to confirm with engineering during planning.)

## Assumptions

1. ~~Refunds will always be in the same currency as the original charge~~ — **Confirmed** by user 2026-04-18.
2. ~~Agent ID is the support user's internal auth ID, not their email~~ — **Confirmed**.
3. Refunds do not trigger subscription state changes (e.g. canceling the subscription). **Awaiting confirmation.**
