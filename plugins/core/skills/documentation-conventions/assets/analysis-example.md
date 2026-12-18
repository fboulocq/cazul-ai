<!-- Reference example (fictional project): an invented ordering domain, shown filled in. It shows the expected level; the findings, measurements, paths and dates belong to this example, not to any repo. Same domain as `glossary-example.md`, `architecture-example.md` and `rules-example.md`; the decision it leads to is `adr-example.md`. -->
# Slow and duplicated order confirmation

- **Type:** Audit
- **Created:** 2026-12-01
- **Scope:** the order confirmation flow of the Orders API (`POST /orders/{id}/confirm`), from the request to the invoice; goal: p95 under 500 ms and one invoice per order
- **Evidence base:** release 2.3.0 of the example app, staging environment with last month's anonymized orders, one week of production metrics; no access to the invoicing service's code

> **Status:** complete for the confirmation; the order history screen was left out and has its own pending analysis.

## Index

- [Summary for deciding](#summary-for-deciding)
- [Scope](#scope)
- [Findings](#findings)
- [Proposals](#proposals)
- [Decisions](#decisions)
- [Measurements](#measurements)
- [Continuity](#continuity)

## Summary for deciding

Confirming an order takes 2.1 s at p95, and 0.4 % of last week's confirmed orders ended with two invoices. Both come from the same place: the API waits for the external invoicing service inside the request and retries without an idempotency key. Recommendation: issue the invoice from the Invoicing worker through a queue, with the order ID as idempotency key. Pending decision: who voids the duplicated invoices already issued.

## Scope

- **Inspected:** the confirm handler, its database transaction and its call to the invoicing service; 200 confirmations replayed in staging; production latency and invoice counts for one week.
- **Left out:** the order history screen and the order entry form.
- **Could not be verified:** how the invoicing service handles two requests with the same idempotency key at the same moment, because its code is not available; its documentation says it returns the first invoice.

```mermaid
sequenceDiagram
    participant C as Web client
    participant A as Orders API
    participant D as Database
    participant I as Invoicing service
    C->>A: POST /orders/{id}/confirm
    A->>D: begin transaction, mark the order confirmed
    A->>I: issue invoice (p95 1.8 s, no idempotency key)
    I-->>A: invoice or timeout
    A->>D: store the invoice, commit
    A-->>C: 200, or 504 after 3 s
```

## Findings

| ID | Priority | Evidence | Finding and consequence | Location | Verified source |
|---|---|---|---|---|---|
| PERF-01 | High | Confirmed at runtime | The confirmation waits for the invoicing service inside the request; its p95 of 1.8 s is 86 % of the 2.1 s the customer waits | `src/api/controllers/orders/confirm.ts:42` | Staging trace of 200 replayed confirmations |
| PERF-02 | High | Confirmed in code | After a timeout the API retries the issue with no idempotency key; when the first request had succeeded, the order gets two invoices that are voided by hand | `src/api/controllers/orders/confirm.ts:57` | Invoicing service documentation, «Idempotent requests»; 41 duplicated invoices in one week of production data |
| PERF-03 | Medium | Confirmed in code | The database transaction stays open during the external call, holding the order's row lock for up to 3 s; other writes to that order wait behind it | `src/api/controllers/orders/confirm.ts:38` | Database documentation, «Row-level locks»; lock waits in the staging trace |
| PERF-04 | Low | Hypothesis | The order total is computed twice per confirmation, in the handler and in the invoice payload; about 4 ms, not measured in isolation | `src/api/controllers/orders/confirm.ts:30` | None yet: a profile of the handler would confirm it |

## Proposals

| Findings | Proposal | How it is verified |
|---|---|---|
| PERF-01, PERF-03 | Store the confirmation and an outbox row in one short transaction and answer; the Invoicing worker issues the invoice from the queue | p95 of the confirmation under 500 ms on the same 200 replayed confirmations |
| PERF-02 | Send the order ID as idempotency key on every issue, including retries | A test that repeats the issue after a timeout gets the same invoice; zero duplicated invoices in a week |
| PERF-04 | Compute the total once with the rule `Order total` and pass it on | The existing rule tests pass; measure it only if it still shows in a profile |

## Decisions

| Decision | Recommendation | Status |
|---|---|---|
| Can the order show as confirmed before its invoice exists? | Yes, with «Invoice in progress» on the order screen | ✅ 2026-12-04 — chat; recorded in [ADR-0001](adr-example.md) |
| Who voids the 41 duplicated invoices already issued? | Accounting, from a list the team exports | ⏳ pending |

## Measurements

| Measurement | Before | Target | How it was measured |
|---|---|---|---|
| Confirmation p95 | 2.1 s | under 500 ms | 200 replayed confirmations in staging |
| Invoicing service p95 | 1.8 s | not ours | Same trace, span of the outbound call |
| Duplicated invoices | 41 of 10,250 orders (0.4 %) | 0 | One week of production data |

## Continuity

- **Next step:** plan the move of the invoice issue to the Invoicing worker, taking PERF-01, PERF-02 and PERF-03.
- **Plans and ADRs:** [ADR-0001](adr-example.md); no plan yet.

## Material changes

| Date | What changed |
|---|---|
| 2026-12-01 | First version |
| 2026-12-04 | Decision on showing the order before its invoice, with ADR-0001 |

---

Last updated: 2026-12-04
