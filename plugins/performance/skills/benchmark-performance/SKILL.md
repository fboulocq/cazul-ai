---
name: benchmark-performance
description: Design and run a repeatable performance measurement, or compare two versions, with baseline and variation. To find the cause, audit-performance. Use when there is a performance question to measure.
---

# Benchmark performance

A measurement answers one concrete question: **«is version X with N items better than Y, without changing the result?»** It is not an audit or an optimization: finding the cause is `audit-performance`, which hands you its `BM` scenarios. Only measured numbers go in the report (rule «do not invent numbers», skill `audit-performance`).

## Steps

1. **Define the question** as a scenario card (`BM-01`, `BM-02`… one per question) with the [template](assets/benchmark-report.md): operation, correct result, baseline and candidate (SHA), volumes and success criterion. If something material is missing, ask 1 to 3 questions; do not invent thresholds.
2. **Choose the instrument:**

   | Scenario | Instrument | Why |
   |---|---|---|
   | Algorithm, serialization, allocations, pure function | The stack's microbenchmark tool, if the repo has one | Warmup, iterations and memory are handled |
   | Database with writes | Console harness plus a disposable database | Control of state and cleanup; tools that repeat runs on their own are dangerous with writes |
   | Real HTTP API | HTTP harness or an approved load tool | Errors, concurrency and end-to-end latency |
   | Worker or broker | Isolated harness plus observing the queue | Publish, consume and persist are separate stages |
   | Only checking that it works | Skill `verify-running-app` | There is no performance question |

   A microbenchmark says nothing about the throughput of the whole API. Do not add dependencies to the app to measure.
3. **Ask permission for each effect** (the table in skill `verify-running-app`, step 4): database and target, maximum volume, concurrency, duration and cleanup. Approving the code does not authorize inserting 100,000 rows. Production, never by default.
4. **Fix the protocol** and write it in the card:
   - Same data generator, with a fixed seed, for baseline and candidate.
   - Cold start and warm start, separately. Warmup stays outside the measurement.
   - A bounded number of runs (for example 3), alternating the order of the versions.
   - Volume steps (1,000 → 10,000 → 100,000), only if the previous one came out correct and the next one is authorized.
   - Cut-off conditions: error, timeout, CPU, memory or connections out of limit, unexpected external effect or failed cleanup.
   - Environment noted: hardware, runtime and dependency versions, configuration, network, background load.
5. **Run each repetition:** prepare or reset the data → measure only the work → **validate the result** (counts, data, effects) → clean up. A repetition that does not validate or does not clean up gives no sample. An algorithm that loses records is not faster: it is wrong.
6. **Save the run while it happens**, as `run.md` (skill `verify-running-app`, step 6): environment, data, commands, each repetition. At the end, the comparison goes in `benchmark.md` next to it, from the template.
7. **Compare honestly:**
   - Required: duration per run, attempted, confirmed, errors, throughput (confirmed / seconds), SHAs and environment.
   - If available: CPU, memory, allocations, GC, queries; p95 or p99 only with enough individual samples.
   - Medians and range, without inflating precision. `speedup = baseline median / candidate median`; that formula does not apply to throughput.
   - Memory at the end of a run is not the peak; allocation volume is not live memory.
   - If the machine, data, network or configuration changed, it is `Not comparable`.
8. **Deliver one state**, with the real differences, the limits and what is missing to decide:

   | State | When |
   |---|---|
   | `Measured` | The runs validated and the comparison holds |
   | `Partial` | Only some volumes, runs or metrics were measured |
   | `Not comparable` | Something besides the version changed between the runs |
   | `Blocked` | It could not run: permission, environment or a cut-off condition |

   A scenario with no run stays «pending execution», never a number. An integrity bug that shows up is a finding to report (skill `scope-change`), not something to fix so the measurement passes.

## Tools

- Official documentation of the measurement tool and of the stack, for the installed version.
- Stack-specific harnesses and tools: the stack's benchmark skill, if the project has one (`## Skills` in `project.md`).

## Constraints

- Do not modify production code or add packages to the app to measure.
- Do not delete databases or tables the test did not create. If a run leaves partial state, stop and record it.
- Do not raise the volume after a problem or repeat a failed run until it «passes».
- Do not present a number that was not measured, nor a single run as a proven improvement.
