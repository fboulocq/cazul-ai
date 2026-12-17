---
name: background-jobs-conventions
description: Rules for background work (workers, scheduled jobs, in-memory queues) covering shutdown, overlap, failures and tests. Use when a change runs work outside a request, on a schedule or from a queue.
---

# Background jobs conventions

Stack-agnostic. The stack's own skill says which API implements each rule.

## Steps

1. **Understand the job.** Before choosing technology, answer:

   | Question | Decides |
   |---|---|
   | Continuous, at startup, every interval or at a business time? | Host and schedule |
   | At least once, at most once or best effort? | Durability and idempotency |
   | How many replicas? Can it overlap with itself, with another replica or with a manual trigger? | Exclusion |
   | What if the process restarts midway? Are missed turns recovered? | Persisted state |
   | Can the app live without the job, or must its failure degrade the app? | Health and failure policy |

   If a synchronous operation is enough, there is no job.
2. **Choose host and schedule.** Prefer what the repo already uses; no scheduler library or broker without a requirement and permission:

   | Need | Option | Watch for |
   |---|---|---|
   | Continuous loop or consumer | Long-lived worker in the app process | Scope per unit of work, cancellation, capacity |
   | Interval | Worker with a timer | Ticks are not calendar times and missed ones are not recovered across a restart or outage |
   | Business time | The CRON or calendar library already in the repo | Time zone, daylight saving, missed turns |
   | Queue inside one process | Bounded in-memory queue | Lost on restart |
   | Commands that cannot be lost | Table, outbox, broker or durable scheduler, with approval | Retries, idempotency, owner across nodes |
   | Finite task at startup | Startup hook | Do not block startup |
3. **Structure.** The worker is long-lived and holds no per-work state or connections: create a fresh dependency scope for each unit of work and resolve the data access there. The worker body stays thin (schedule and scope); the logic goes in a testable service. No unsupervised fire-and-forget. Example: [periodic worker](assets/periodic-worker.md).
4. **Overlap and durability.**
   - A process-local lock protects one process. With several replicas you need a lease with expiry, a transactional lock or a distributed scheduler.
   - Decide what happens when another trigger arrives while it runs: reject, queue, merge or postpone. CRON and manual triggers share the same mechanism.
   - Bounded queue: writing waits for room or fails fast, by choice. An acknowledgment from an in-memory queue means admitted, not processed.
   - Delivery, lease, owner, retries and rerun of work that can be lost, repeated or left half done: skill `resilience-recovery`; do not redo it here.
5. **Time.**
   - A pause after the work is not an exact interval.
   - A fixed-period timer does not overlap if the loop waits for the work, but while the process runs it can catch up missed ticks.
   - CRON: validate the format, make the business time zone explicit (never the machine's silently) and decide what happens with nonexistent or repeated hours. Compute the next run from the current instant and handle having no next occurrence.
   - Without persisted state, turns missed during an outage are not recovered: do not promise it.
   - Clock and zone conversions: skill `datetime-conventions`.
6. **Cancellation and shutdown.**
   - Pass the cancellation signal to every wait and every call that accepts it.
   - A cancellation is normal shutdown only if the host's own signal is the one raised; a timeout or a cancel of another operation is a failure.
   - On shutdown, finish or abandon the current unit of work within a bounded time, release locks and leases, and leave it recoverable. Test that bound.
7. **Failures and operation.**
   - For each error type decide: stop the process, go on to the next turn, pause with backoff, or fail the durable command. An unhandled error that silently kills the loop is a bug; swallowing every error is another.
   - Do not change the host's default reaction to an unhandled error (stopping the process) without a recorded reason.
   - Log start, result, duration, counts, skips and the last successful run; not one line per record. How to log: skill `logging-conventions`.
   - Liveness and readiness: skill `observability-baseline`, OBS-04; the alert on a job with no success, OBS-05. The threshold for «no success for X hours» comes from the SLA; do not invent it.
8. **Configuration.** Interval, cron, zone, concurrency and timeouts are validated at startup. `Enabled`, `Cron` and `TimeZone` are defined here; if the job archives or purges, units and retention belong to skill `archive-and-purge`. A manual trigger needs authentication, authorization and audit (skill `security-baseline`).
9. **Test** with skill `testing-conventions`. Control the clock (skill `testing-conventions`) or use a schedule abstraction:

   | What | Cases |
   |---|---|
   | Schedule | First turn, work longer than the period, invalid cron, daylight saving, restart |
   | Lifecycle | New scope per unit of work, start, stop, cancellation, shutdown timeout |
   | Overlap | Two simultaneous triggers, release after a failure, manual against CRON, several replicas |
   | Queue | Full capacity, rejection, restart with pending items |
   | Failures | Transient and permanent errors, retries, alerts |
   | Operation | Logs with IDs, last run, health, invalid configuration |

## Tools

The stack's official documentation for its host, timer, queue and shutdown APIs, in the installed version (skill `coordinator`, «Tools»).

## Constraints

- Do not run a worker against real data or external services without permission (skill `verify-running-app`, step 4).
- Do not promise exactly-once, recovery of missed turns or global exclusion with a local lock.
- Do not expose a manual trigger for destructive operations without authentication.
