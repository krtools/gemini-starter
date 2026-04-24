# Plan: Refund support for subscription customers

Spec: docs/specs/001-refund-support.md
Status: Confirmed
Date: 2026-04-21

<!--
  EXAMPLE DOCUMENT — reference only.
  Produced by the tech-planner agent after reading the spec and the codebase.
-->

## Approach

Add a `refunds` table parallel to the existing `charges` table, with a foreign key to the charge being refunded. Expose a POST endpoint that validates, calls Stripe, writes to our DB in a transaction, and emits an audit event. The admin UI gets a new modal triggered from the existing charge row.

Chose a separate table over extending `charges` because refunds are conceptually distinct events (append-only, multiple per charge allowed) and mixing them complicates queries. Matches the existing pattern where `invoices` and `invoice_line_items` are split.

## Affected areas

- `src/db/schema/refunds.ts` — (new) Drizzle schema for the refunds table
- `src/db/migrations/` — (new) Migration adding the table with FKs and indexes
- `src/services/refunds.ts` — (new) Core refund logic (validation, Stripe call, DB write)
- `src/services/refunds.rules.md` — (new) Rules doc for this module
- `src/routes/admin/refunds.ts` — (new) POST `/admin/refunds`, GET `/admin/refunds/export`
- `src/routes/admin/index.ts` — Register the new routes
- `src/services/audit.ts` — Add `refund_issued` event type (pattern from `charge_created`)
- `web/src/pages/admin/charges/[id].tsx` — Add "Issue refund" button and modal
- `web/src/lib/api/admin.ts` — Add `postRefund` and `exportRefunds` client functions

## Phases

### Phase 1: DB schema and migration

Outcome: The `refunds` table exists in dev and CI databases; no application code uses it yet.

Steps:
1. Create `src/db/schema/refunds.ts` with branded types (`RefundId`, `Cents`) and the reason-code enum.
2. Generate a migration via `pnpm db:generate`.
3. Apply locally; verify schema with `pnpm db:studio`.

Verification: `pnpm db:migrate` runs clean; `SELECT * FROM refunds LIMIT 0;` returns the expected columns.

### Phase 2: Rules doc (required before Phase 3)

Outcome: `src/services/refunds.rules.md` exists and is user-confirmed.

Steps:
1. Activate the `domain-rules` skill.
2. Extract rules from the spec, especially around max-refund-per-charge and currency handling.
3. Present to user for review.

Verification: User confirms the rules doc. Logic-reviewer can be run against it in Phase 4.

### Phase 3: Refund service + tests

Outcome: `src/services/refunds.ts` implements the refund flow with full unit and property-based test coverage.

Steps:
1. Write tests first, encoding every rule (R*), invariant (I*), and edge case (E*) from the rules doc. Include property-based tests (fast-check) for I1 and I2.
2. Implement `issueRefund(input)` function with discriminated-union result type (`{ok: true, refund} | {ok: false, error}`).
3. Wire Stripe call with timeout and retry policy matching existing `charges.ts`.
4. DB write inside a transaction.

Verification: All tests pass. Property tests run 1000+ iterations without violation.

### Phase 4: Logic review

Outcome: `logic-reviewer` approves `src/services/refunds.ts` against `src/services/refunds.rules.md`.

Steps:
1. Run `@logic-reviewer audit src/services/refunds.ts against src/services/refunds.rules.md`.
2. Fix any BLOCK or REVISE findings.
3. Re-run until APPROVE.

Verification: Logic-reviewer output is APPROVE or APPROVE_WITH_NOTES.

### Phase 5: Admin API endpoint

Outcome: POST `/admin/refunds` works end-to-end in dev.

Steps:
1. Add route handler in `src/routes/admin/refunds.ts`.
2. Wire auth middleware (existing `requireAdminRole` pattern).
3. Add `refund_issued` audit event.
4. Integration test with mocked Stripe.

Verification: Manual curl test issues a refund against a Stripe test charge; audit log contains the event.

### Phase 6: CSV export endpoint

Outcome: GET `/admin/refunds/export?from=&to=` streams CSV.

Steps:
1. Add route handler using existing `csv-stringify` dependency.
2. Test with date range that spans month boundary.

Verification: Downloaded CSV opens cleanly in a spreadsheet.

### Phase 7: Admin UI

Outcome: Support agents can issue a refund from the charge detail page.

Steps:
1. Add "Issue refund" button to `web/src/pages/admin/charges/[id].tsx`.
2. Build the modal (reason dropdown, amount input defaulting to max, note textarea).
3. Wire `postRefund` client function with optimistic UI.
4. Add loading/error states.

Verification: Manual QA — issue a refund against a test charge, confirm it appears in the list.

### Phase 8: Deploy behind feature flag

Outcome: Feature is live in production for internal testing before general rollout.

Steps:
1. Add feature flag `refunds_ui_enabled`.
2. Deploy with flag off.
3. Enable for one test support agent.
4. Monitor error rates for 48 hours.

Verification: No errors in logs; test agent successfully issues one refund.

## Business logic flag

Phases 2, 3, and 4 are the critical business logic phases. Do NOT proceed past Phase 2 without a user-confirmed rules doc.

## Risks and unknowns

- **Stripe timeout during DB write:** if Stripe returns success but our DB write fails, we have an orphaned refund in Stripe. Mitigation: idempotency key on the Stripe call + reconciliation job that checks for orphans nightly. Document in rules doc as E*.
- **Currency edge cases:** spec assumes same-currency refunds; rules doc must enforce this at the type level.
- **Rate limiting:** high-volume support day could exceed Stripe's API limits. Mitigation: existing `stripe-rate-limiter` middleware handles this; just reuse.

## Deferred / follow-ups

- Customer self-serve refunds (separate cycle, per spec)
- Automated policy enforcement (e.g. "only within 30 days") — needs product input
- Refund analytics dashboard for finance — wait until we have 1 month of data

## Rollback plan

- Phase 1-2: Drop migration. No app code depends yet.
- Phase 3-6: Revert commits; no user-facing change since feature flag stays off.
- Phase 7-8: Disable feature flag. Users see no button. Refunds already issued remain in the DB and Stripe — do not attempt to reverse.
