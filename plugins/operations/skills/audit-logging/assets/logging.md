# Logging audit

It measures whether a flow can be investigated, not how many logs exist: can someone who does not know the code tell what happened, to which entity, with what result and where to look next? How to write a log is skill `logging-conventions`; this audit checks existing code against it. For the logs of code being changed, `logging-conventions` alone.

## Specific steps

- **Questions** (only if missing): which ID does support start with? What does success mean: received, stored, published or processed at the destination? Is there an authorized environment to observe?
- **Inventory** without touching code:
  - Entry points (endpoints, consumers, jobs, scheduled tasks) and their boundaries (database, broker, HTTP, third parties).
  - The logging library and its context, event ID and tracing mechanisms. Counting calls is not coverage.
  - Where business IDs and the correlation ID are born, change and propagate.
  - The destination's configuration (sinks, indexes, retention) only to learn what arrives, without copying credentials. Code that emits a field does not prove it is indexed.
- **Path:** rebuild each chosen flow step by step with the [trace template](logging-trace.md). The before/after example of skill `logging-conventions` shows the pattern: «before» is what this audit detects, «after» is where the plan points.
- **Evaluate each event**, one axis at a time:

  | Axis | Check | Rule in `logging-conventions` |
  |---|---|---|
  | Message | Understood without expanding fields: what happened and its result | Step 2 |
  | IDs | Business IDs, propagated across layers and searchable | Steps 2 and 6 |
  | Structure | Fixed template with named fields | Step 2 |
  | Level | By real consequence | Step 4 |
  | Exception | The exception object, once, in the responsible layer | Step 5 |
  | Detours | Retry, duplicate, rejection, cancellation, partial success | Steps 2 (retry), 3 (rejection), 5 (cancellation) and 10 (duplicates) |
  | Volume | Events per entity, frequency, cardinality | Step 7 |
  | Sensitive data | Secrets, personal data, payloads, headers | Step 8 (`security-baseline`, AUD-03) |
  | Correlation | Trace ID, context and how far it really propagates | Step 6 (`observability-baseline`, OBS-02) |
  | Chain | Each stage shares the reference with the previous one and says what follows | Step 2 |

  Security events (login, authorization failures, admin actions) are checked against AUD-01 and AUD-02 of skill `security-baseline`; do not restate them here.
- **Finding:** `Confirmed in code` does not prove that no other component records the event, and `Unverified` (no access to configuration or telemetry) does not prove the step failed. A missing log does not prove the operation does not happen.
- **Plan:** grouped by flow, not by log call: fix messages, add missing milestones, improve fields or correlation, adopt event IDs if approved, cut proven volume. Each group with tests that capture the logs (skill `logging-conventions`, step 10). Changes to sinks, retention, indexes, acknowledgements, retries or transactions go apart: they are not «just logging».
- **Specialized detail:** the trace and the axis table.

## Priority

- **Urgent:** demonstrated leak of secrets or sensitive data.
- **High:** a critical flow cannot be rebuilt, or a log claims a success that did not happen.
- **Medium:** missing fields, level or exception in a relevant branch, or volume with a proven cost.
- **Low:** names or consistency that do not prevent investigating.

Example: **LOG-01 — Publication shown as final processing** (High, Confirmed in code). `src/orders/publisher:87` says the destination processed the order, but only the publication was confirmed. Support may close an incident wrongly. Change: say «published» and let the consumer log the processing. Verification: a test captures the event and fails if it claims processing.

## Sources

- The logging library's official documentation, in the installed version.
- The tracing or observability standard the project uses, from its official source.
