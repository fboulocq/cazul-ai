<!-- Reference example (fictional project): an invented ordering domain, shown filled in. It shows the expected level; the decision, dates and sources belong to this example, not to any repo. Same domain as `glossary-example.md` and `architecture-example.md`; it comes from `analysis-example.md`. -->
# ADR-0001 — Invoices are issued by a separate worker, not inside the order confirmation

- **Status:** Accepted
- **Date:** 2026-12-03
- **Accepted:** 2026-12-04 — chat, after the order confirmation analysis
- **Origin:** [order confirmation analysis example](analysis-example.md), findings PERF-01 and PERF-02

## Context

When a **Customer** confirms an **Order**, the Orders API calls the external invoicing service and waits for the invoice before answering. That service answers in 1.8 s at p95 and sometimes does not answer at all: the confirmation inherits its slowness, and when the API retries after a timeout, the order can get a second invoice.

Constraints:

- Every confirmed order must end with exactly one invoice; a duplicate has to be voided by hand.
- The customer must see the order confirmed in under 500 ms at p95.
- The invoicing service cannot be changed; it accepts an idempotency key per request.

## Alternatives

| Alternative | Pros | Cons |
|---|---|---|
| Keep issuing inside the request, with a shorter timeout | No new component | Still slow at p95; a timeout does not say whether the invoice was issued |
| Issue in a background task inside the API process | Fast answer; no queue to operate | The pending invoice is lost if the process restarts; scaling the API multiplies the issuers |
| Store the confirmation and an outbox row in one transaction; the Invoicing worker takes it from a queue and issues with the order ID as idempotency key | Fast answer; nothing is lost on a restart; a repeat does not duplicate the invoice | One more component to deploy and watch; the invoice arrives seconds later |

## Decision

The Orders API stores the confirmed order and an outbox row in the same transaction and answers at once. The Invoicing worker takes each confirmed order from the queue and issues its invoice with the order ID as idempotency key, so a repeat returns the same invoice. The order screen shows «Invoice in progress» until the worker records it.

## Consequences

- Confirming no longer depends on the invoicing service: its slowness or outage delays the invoice, not the order.
- A retry, by the customer or by the worker, does not create a second invoice.
- It is accepted that the invoice arrives seconds after the confirmation, and that the worker and its queue need their own monitoring.

## When to reconsider

If the invoicing service starts answering in under 200 ms at p95 with an availability agreement, or if the business requires the invoice on the same screen as the confirmation.

---

Last updated: 2026-12-04
