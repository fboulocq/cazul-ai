<!--
Two parts. Delete this comment and whatever does not apply.
- Scenario card: written before running (step 1), one per question. It is what `audit-performance` hands over. Without a run, its result is «pending execution».
- Report: `benchmark.md`, next to the `run.md` of the run (plan folder or `docs/verifications/`). Environment, data and commands are in `run.md`; here only the comparison.
Structure (headings, fields, fixed values) in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). Only measured numbers; say what could not be measured.
-->

## Scenario card

| Field | BM-01 |
|---|---|
| Question | Does grouping saves reduce the time without changing the final count? |
| Dataset | Synthetic and deterministic, fixed seed, unique keys, real-size payload |
| Volumes | 1,000 / 10,000 / 100,000, only the authorized ones |
| Metrics | Total duration, throughput, errors; CPU and memory if available |
| Baseline | SHA, configuration, hardware, runtime and database version, warmup, repetitions |
| Comparison | Same load, same environment, same functional results |
| Environment | Isolated database, reset between runs |
| Cut-off | Exceeds agreed time, resources or errors; permission missing; touches a third party |
| Result | Pending execution |

## Report

# Benchmark — BM-01 <scenario>

- **Result:** Measured | Partial | Not comparable | Blocked
- **Baseline:** `a1b2c3d`
- **Candidate:** `e4f5a6b`
- **Run:** [run.md](run.md)
- **Tool:** the stack's microbenchmark tool | console harness | other existing one

### Runs

| SHA | Records | Run | Duration (ms) | Confirmed | Errors | Records/s |
|---|---:|---:|---:|---:|---:|---:|
| `a1b2c3d` | 10,000 | 1 | 4,210 | 10,000 | 0 | 2,375 |
| `e4f5a6b` | 10,000 | 1 | 1,380 | 10,000 | 0 | 7,246 |

### Comparison

| Volume | Baseline median | Candidate median | Speedup | Range | Validity |
|---|---:|---:|---:|---|---|
| 10,000 | 4,190 ms | 1,402 ms | 2.99× | 3 runs, ±4 % | Comparable |

### Functional result

- Counts, data and effects equal in both versions.

### Limits

- CPU shared with another process during run 2.

### To decide

- The candidate is about 3 times faster with 10,000 records and the same result. 100,000 is still to be measured.
