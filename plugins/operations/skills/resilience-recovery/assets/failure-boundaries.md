# Failure boundaries and recovery

Stack-agnostic criteria. Check each mechanism against the documentation of the real storage and destination.

## Gaps

| Gap | What to ask | Options |
|---|---|---|
| Saved, but what had to be scheduled was lost | Do the progress and the intent stay together? | Outbox in the same transaction, queryable pending state or change capture. Define who consumes and recovers |
| The destination executed, but the response or the local record was lost | Is there a queryable identity or a safe repeat? | Query and reconcile, or resend with the same identity. With neither, intervene before repeating |
| A finished and B didn't run | Is B discovered after a crash? | Progress persisted per step and a recoverer. Compensation if the business asks for it. Don't repeat A |
| The message was acknowledged before the effect | Does the acknowledgment erase the only obligation? | Produce the effect before acknowledging, or move the obligation to a durable record |
| Work in progress after a stop | How is abandonment detected and who takes it over? | Atomic claim with expiry; control the previous executor |
| Cron, manual run and consumer coincide | Do they share identity and exclusion? | Atomic transitions or shared coordination; an in-memory lock doesn't cover other instances |

- An outbox doesn't make the external send and its mark atomic: there can be repeated deliveries.
- Compensation is another business effect and can fail; it needs its own recovery.
- Choose the minimum mechanism for the agreed guarantee and say what risk remains.

## Repetition and concurrency

| Topic | Rule |
|---|---|
| Identity | A business operation is not an attempt. Same key across retries; a new key for a new intent, even if the content matches |
| Idempotency | Check-then-send leaves a race. Recording the key before acting can suppress work that was never done. Don't assume the destination honors the key because you send it |
| Unknown result | A «not found» can be temporary (eventual consistency or a request in flight). It is not permission to resend |
| Lease | Expiring it doesn't stop the previous executor. Whoever applies the effect rejects the late ones (version, token or destination idempotency) |
| Retries | Separate transient, permanent and unknown failures. Budget, growing wait with jitter and a final state when exhausted. Add up the retries the client and transport already do |
| Closing | Success requires all steps committed. Permanent errors visible and with an owner, no infinite loops |

## Scenarios

Choose the critical points of the real flow, not the whole matrix. Fix the environment, test data, allowed effects and cleanup.

| Scenario | What the recovery demonstrates |
|---|---|
| Crash between saving and scheduling | After restart, the pending work is discovered without the request or the previous memory |
| Effect done, response lost | The next attempt recognizes it without duplicating it |
| Crash between A and B | B continues without repeating A |
| Expired claim with the previous executor still active | Late effects are rejected |
| Redelivery or concurrent manual trigger | The same operation adds no effects; a new equivalent one is processed |
| Permanent error or retries exhausted | It stays pending and queryable, with cause and owner |

- Unit tests: transitions and retry policy.
- Isolated integration: persistence, atomicity and concurrency of the real mechanism.
- A provider double checks the modeled contract, not the provider.

## Sources

- [AWS: making retries safe with idempotent APIs](https://aws.amazon.com/builders-library/making-retries-safe-with-idempotent-APIs/)
- [AWS: transactional outbox](https://docs.aws.amazon.com/prescriptive-guidance/latest/cloud-design-patterns/transactional-outbox.html)
- [Microsoft: asynchronous request-reply](https://learn.microsoft.com/en-us/azure/architecture/patterns/asynchronous-request-reply)
- [Microsoft: compensating transaction](https://learn.microsoft.com/en-us/azure/architecture/patterns/compensating-transaction)
