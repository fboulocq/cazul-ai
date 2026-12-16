---
name: audit-performance
description: Diagnose slowness or high resource use in a flow and prepare measurable improvements. Use when something is slow or before optimizing a flow.
---

# Audit performance

The question: **how can the application do the same thing faster and with fewer resources, without changing contracts, transactions or effects?** A faster operation that changes results is not an optimization.

## Steps

1. **Agree on depth:**

   | Mode | When | Delivers |
   |---|---|---|
   | Quick | One concrete symptom | Candidate causes and what to measure |
   | Focused (default) | One flow | Findings, measurement scenarios and plan |
   | Broad | Inventory of the system (the researcher reads it: skill `delegate-work`, «Research») | Prioritized map; go deep only on critical flows |

   Ask 1 to 3 questions, only if they change the scope.
2. **Get context.** Real versions (runtime, ORM, database, drivers), environment, hardware, SLO if any and available metrics. If there are no numbers, note «baseline pending»; do not call a time «slow» without context or a target.
3. **Trace the flow:** entry → domain → database or ORM → I/O, HTTP or broker → output. Count queries, roundtrips, materializations and transaction boundaries when the code shows them. Note how many times it repeats (1, 1,000, 100,000) and with what concurrency. If the flow crosses components, delegate the trace to the researcher (skill `delegate-work`, «Research»).

   If the flow shares data or resources with other processes, add a «What runs at the same time» table, drawn with the concurrency view (skill `diagram-conventions`); «load pending» where there is no data:

   | Process | Trigger | Frequency or peak | Reads | Writes | What protects it |
   |---|---|---|---|---|---|
4. **Review each surface** the flow touches:

   | Surface | Signals | Evidence to look for | Caution |
   |---|---|---|---|
   | Database and ORM | N+1, full query, missing index, high tracking, one save per row | Generated SQL, execution plan, roundtrips, batch size | Changing batches or transactions changes partial failures; disabling tracking does not always preserve semantics |
   | CPU and memory | Allocations, large objects, GC, hotspots | Counters, traces, profiler | Seeing a `Select` does not prove where the CPU goes |
   | Concurrency | Locks, thread pool, queues, synchronous blocking | Step 3 «What runs at the same time», measured contention, timings, configuration | Parallelizing can saturate the database or the broker |
   | HTTP and messaging | External latency, retries, timeouts, ack | Metrics per dependency, correlation | Do not alter idempotency or delivery guarantees (skill `resilience-recovery`) |
   | Serialization | Large payloads, double passes, copies | Approximate size, memory and CPU | Do not change the contract or an observable order |

   If the bottleneck is outside the service (infrastructure, third party), do not promise local improvements.
5. **Record findings.** Each with an ID, priority, evidence state and `Verified source` (skill `documentation-conventions`, «Analysis»), `path:line`, probable or proven cause, consequence, minimal change and characterization tests (what cannot change):

   | ID | What it is |
   |---|---|
   | `PERF-01` | Improvement that preserves the observable result |
   | `BUG-01` | Alters behavior; approved separately, not as an optimization |
   | `RISK-01` | Possible resource limit; needs verification or an environment decision |

   Performance criteria for priority:
   - **Urgent:** ongoing degradation that affects users or compromises the service.
   - **High:** a critical flow misses its target or scales badly with real volume.
   - **Medium:** provable cost or latency in a relevant flow.
   - **Low:** minor improvement or no demonstrated impact.

   `Confirmed in code` proves the pattern, not how much it costs. `Confirmed at runtime` requires a measurement with command, SHA and environment.

   Example: **PERF-01 — One save per row in the import** (Medium, Confirmed in code). `src/import/order_job.py:42` commits the transaction inside the `for` loop. Impact unknown until measured. Change: group saves without changing the transaction boundary. Characterization: same final count and same behavior on an invalid row. Measurement: `BM-01`.
6. **List the measurements:** one `BM` scenario per question, designed per skill `benchmark-performance` (dataset, volumes, metrics, baseline, environment, cut-off). The audit defines what to measure; it does not run it. The scope and scenarios go in the [template](assets/performance-detail.md).
7. **Propose the plan** grouped by flow, not by query: minimal change, conservative alternative, consistency risks, characterization tests and the `BM` that validates it. If a baseline is needed to choose a technique, ask only for that measurement.
8. **Deliver** in the chat: priority findings, coverage and limits, decisions and next step. If asked to save it, use the analysis template from skill `documentation-conventions`, area `performance`; the template from step 6 goes in «Specialized detail». To implement, `scope-change` builds the plan with this analysis in `Origin`.

## Tools

- Official documentation of the stack, in the installed version (skill `coordinator` identifies the source per component).
- Running the `BM`s: skill `benchmark-performance`, plus the stack's benchmark skill if the project has one (`## Skills` in `project.md`).

## Constraints

- Read-only: do not modify code, tests, schema, dependencies, configuration, Git or infrastructure.
- Do not run loads, intrusive profilers or queries on real or production data without a specific scenario, environment and permission.
- Do not recommend cache, parallelism, batches, retries or disabling tracking without analyzing semantics, transactions and versions.
- Do not invent numbers: without a measurement, «pending», never «0 ms» or an improvement percentage.
- Do not confuse total time with p95, throughput with latency, or a synthetic benchmark with production.
- Do not create a plan per finding: group by flow.
