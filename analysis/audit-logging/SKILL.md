---
name: audit-logging
description: Audit whether an application's logs let someone rebuild its flows and propose improvements. Use when you must evaluate the logging of a service, job or flow, not the logs of code being changed.
---

# Audit logging

The question: **with the ID support has, can someone who does not know the code tell what happened, to which entity, with what result and where to look next?** It measures whether a flow can be investigated, not how many logs exist. How to write a log is skill `logging-conventions`; this skill checks existing code against it.

## Steps

1. **Agree on depth:**

   | Mode | When | Delivers |
   |---|---|---|
   | Quick | One suspicion | Bounded trace and a recommendation |
   | Focused (default) | One incident or flow | The whole flow, normal and failing case |
   | Broad | An API or a set of workers | Every entry point and representative flows per family (the researcher reads it: skill `delegate-work`, «Research») |

   If something material is missing, ask 1 to 3 questions: which ID does support start with? What does success mean: received, stored, published or processed at the destination? Is there an authorized environment to observe? Do not ask what the repo answers.
2. **Inventory** without touching code:
   - Real versions, entry points (endpoints, consumers, jobs, scheduled tasks) and their boundaries (database, broker, HTTP, third parties).
   - The logging library and its context, event ID and tracing mechanisms. Counting calls is not coverage.
   - Where business IDs and the correlation ID are born, change and propagate.
   - The destination's configuration (sinks, indexes, retention) only to learn what arrives, without copying credentials. Code that emits a field does not prove it is indexed.
3. **Rebuild each chosen flow**, rejection, exception, retry, duplicate and cancellation included. If a step does not exist, do not invent it. Use the [trace template](assets/flow-trace.md). The before/after example of skill `logging-conventions` (its `assets/flow-example.md`) shows the pattern: «before» is what this audit detects, «after» is where the plan points.
4. **Evaluate each event** against skill `logging-conventions`, one axis at a time:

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
5. **Record findings** with ID `LOG-01`, priority, evidence state, `Verified source` and `path:line` (skill `documentation-conventions`, «Analysis»). For logging, `Confirmed in code` does not prove that no other component records the event, and `Unverified` (no access to configuration or telemetry) does not prove the step failed. Logging criteria for priority:
   - **Urgent:** demonstrated leak of secrets or sensitive data.
   - **High:** a critical flow cannot be rebuilt, or a log claims a success that did not happen.
   - **Medium:** missing fields, level or exception in a relevant branch, or volume with a proven cost.
   - **Low:** names or consistency that do not prevent investigating.

   Example: **LOG-01 — Publication shown as final processing** (High, Confirmed in code). `src/orders/publisher:87` says the destination processed the order, but only the publication was confirmed. Support may close an incident wrongly. Change: say «published» and let the consumer log the processing. Verification: a test captures the event and fails if it claims processing.

   A missing log does not prove the operation does not happen.
6. **Propose the plan** grouped by flow, not by log call: fix messages, add missing milestones, improve fields or correlation, adopt event IDs if approved, cut proven volume. Each group with criteria and tests that capture the logs (skill `logging-conventions`, step 10). Changes to sinks, retention, indexes, acknowledgements, retries or transactions go apart: they are not «just logging».
7. **Deliver** in the chat: priority findings, coverage and limits, decisions to approve and next step. If asked to save it, use the analysis template from skill `documentation-conventions`, area `logging`; the tables of steps 3 and 4 go in «Specialized detail»; the findings go in «Findings». To implement, `scope-change` builds the plan with this analysis in `Origin`.

## Tools

- The logging library's official documentation, in the installed version (skill `coordinator`, «Tools»).
- The tracing or observability standard the project uses, from its official source.

## Constraints

- Read-only: do not edit code, configuration, sinks or dashboards. Do not run the app or query external systems without permission.
- Do not invent event IDs, fields, volumes or results. Say which sources you consulted.
- Do not copy secrets or personal data into the report: the location and the category are enough.
- If the human returns with something already audited, check only whether it still holds; do not repeat the audit.
