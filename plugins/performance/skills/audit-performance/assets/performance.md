# Performance audit

A faster operation that changes results is not an optimization.

## Specific steps

- **Context:** environment, hardware, SLO if any and available metrics. Without numbers, note «baseline pending»; do not call a time «slow» without context or a target.
- **Path:** entry → domain → database or ORM → I/O, HTTP or broker → output. Count queries, roundtrips, materializations and transaction boundaries when the code shows them. Note how many times it repeats (1, 1,000, 100,000) and with what concurrency.

  If the flow shares data or resources with other processes, add a «What runs at the same time» table, drawn with the concurrency view (skill `technical-design-conventions`, «Diagrams»); «load pending» where there is no data:

  | Process | Trigger | Frequency or peak | Reads | Writes | What protects it |
  |---|---|---|---|---|---|
- **Surfaces:**

  | Surface | Signals | Evidence to look for | Caution |
  |---|---|---|---|
  | Database and ORM | N+1, full query, missing index, high tracking, one save per row | Generated SQL, execution plan, roundtrips, batch size | Changing batches or transactions changes partial failures; disabling tracking does not always preserve semantics |
  | CPU and memory | Allocations, large objects, GC, hotspots | Counters, traces, profiler | Seeing a `Select` does not prove where the CPU goes |
  | Concurrency | Locks, thread pool, queues, synchronous blocking | «What runs at the same time», measured contention, timings, configuration | Parallelizing can saturate the database or the broker |
  | HTTP and messaging | External latency, retries, timeouts, ack | Metrics per dependency, correlation | Do not alter idempotency or delivery guarantees (skill `resilience-recovery`) |
  | Serialization | Large payloads, double passes, copies | Approximate size, memory and CPU | Do not change the contract or an observable order |

  If the bottleneck is outside the service (infrastructure, third party), do not promise local improvements.
- **Finding:** probable or proven cause, and characterization tests (what cannot change). The ID says what it is:

  | ID | What it is |
  |---|---|
  | `PERF-01` | Improvement that preserves the observable result |
  | `BUG-01` | Alters behavior; approved separately, not as an optimization |
  | `RISK-01` | Possible resource limit; needs verification or an environment decision |

  `Confirmed in code` proves the pattern, not how much it costs. `Confirmed at runtime` requires a measurement with command, SHA and environment.
- **Measurements:** one `BM` scenario per question, designed per skill `benchmark-performance` (dataset, volumes, metrics, baseline, environment, cut-off). The audit defines what to measure; it does not run it. Scope and scenarios go in the [template](performance-detail.md).
- **Plan:** grouped by flow, not by query: minimal change, conservative alternative, consistency risks, characterization tests and the `BM` that validates it. If a baseline is needed to choose a technique, ask only for that measurement. Do not recommend cache, parallelism, batches, retries or disabling tracking without analyzing semantics, transactions and versions.
- **Numbers:** without a measurement, «pending», never «0 ms» or an improvement percentage. Do not confuse total time with p95, throughput with latency, or a synthetic benchmark with production.
- **Specialized detail:** the template above.

## Priority

- **Urgent:** ongoing degradation that affects users or compromises the service.
- **High:** a critical flow misses its target or scales badly with real volume.
- **Medium:** provable cost or latency in a relevant flow.
- **Low:** minor improvement or no demonstrated impact.

Example: **PERF-01 — One save per row in the import** (Medium, Confirmed in code). `src/import/order_job.py:42` commits the transaction inside the `for` loop. Impact unknown until measured. Change: group saves without changing the transaction boundary. Characterization: same final count and same behavior on an invalid row. Measurement: `BM-01`.

## Sources

- Running the `BM`s: skill `benchmark-performance`, plus the stack's benchmark skill if the project has one (`## Skills` in `project.md`).
