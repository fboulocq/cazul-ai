---
name: logging-conventions
description: Rules for the logs of the code you touch (messages, structured fields, correlation, levels, what to log, tests). Use when you write or review code that logs, including jobs and batches.
---

# Logging conventions

Stack-agnostic. The stack's own skill says which API implements each rule. Goal: someone who does not know the code rebuilds the path (**start → detours → result**) by searching for one business ID. The repo's conventions win, with the exception in skill `ground-rules`.

## Steps

1. **Look before writing.** Find the logging library, the repo's guide if there is one, and the logs of similar flows. Do not assume a provider, event IDs or a shared schema. Identify the business IDs of the operation, from which step they exist and whether they are sensitive. Check which fields the destination indexes: a context in the code does not prove it reaches the destination.
2. **Write each message as part of a story:** **operation + reference: result. What follows.** Example: «Could not publish order 12345 to Logistics (attempt 1 of 3): timeout. Retrying in 30 s.» Every stage carries the same reference, so filtering by it shows the whole flow ([before and after](assets/flow-example.md)).
   - Fixed message template with named fields; never string interpolation or concatenation of values into the text, so the fields stay searchable.
3. **Log only proven consequences.** Tell received, processed, published and consumed apart: «published» after a local enqueue is false.

   | Moment | Log | Avoid |
   |---|---|---|
   | Start or milestone | Reference, origin and target if useful | One info line per method |
   | Rejection | Rule, reference and consequence | An error or stack trace for an expected validation |
   | Final success | Confirmed effect (persisted, accepted by the destination) | Success on invoking, before confirming |
   | Final failure | Step, cause, reference and retries exhausted | Success and error for the same outcome |
4. **Pick the level by consequence:**

   | Level | For |
   |---|---|
   | Info | Useful milestones |
   | Warning | Recoverable rejections or something that needs attention |
   | Error | Failed operations with a consequence |
   | Critical / fatal | Only a serious compromise of the service |
   | Debug / trace | Diagnosis, not normal traffic |
5. **Log an exception once,** in the layer that knows the consequence, passing the exception object (not only its message). Not the same stack in every layer; no `catch` that logs and returns success. A cancellation from shutdown is not an error.
6. **Correlate:** the same business ID in every layer and message, plus the trace or correlation ID if one exists, through the context mechanism the library offers. Do not create a new ID per retry or turn an ID with leading zeros into a number.
7. **Control volume.** No log per item in mass batches: log summaries per batch; for jobs, batches and purges what to record is in skills `background-jobs-conventions` and `archive-and-purge`.
8. **Never log secrets, session IDs or needless personal data** (skill `security-baseline`, AUD-03, which also covers encoding the input). Full payloads or personal data only under an approved decision on classification and retention.
9. **Event IDs:** if the repo already uses them, keep them unique and stable. If not, propose adopting them separately; do not invent a taxonomy in the middle of a task. An event ID names a type of event, not an entity or a trace.
10. **Test** with skill `testing-conventions`, capturing the logs:

    | Case | Verify |
    |---|---|
    | Rejection | Reason, reference and level; no false exception |
    | Infrastructure error | Exception object and correlation; the operation is not shown as successful |
    | Retry that recovers | No terminal error per attempt |
    | Success | The final event matches a real effect |
    | Duplicates | The same failure does not appear in several layers |
    | Sensitive data | No keys, tokens or payloads (AUD-03) |

    Check level, fields, correlation and exception; not the exact message text, unless it is a contract.

## Tools

- **The logging library's official documentation** for the installed version (skill `coordinator`, «Tools»): templates, context, redaction, high-volume paths.

## Constraints

- Do not change global levels, sinks, indexes, APM configuration or packages without approved scope.
- Changing an event ID or a message template can break queries and dashboards: check before.
- Do not turn every method into a sequence of logs.
