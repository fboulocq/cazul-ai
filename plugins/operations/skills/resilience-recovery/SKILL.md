---
name: resilience-recovery
description: Design or review how an operation with persistent effects recovers from interruptions, unknown results and repeats. Use when an operation can be lost, duplicated or left half done.
---

# Resilience recovery

Central question: **if the process stops here and starts again, what was done, how do we know, and who continues?**

It doesn't apply to side-effect-free reads, validation errors or crashes with no pending work. It doesn't impose queues, brokers or asynchronous processing.

## Steps

1. **Agree on the promise.** Operation, identity, participants, effects, and what *accepted* and *completed* mean. Which loss, repeat or delay is tolerated. Ask only what changes the solution; don't invent deadlines or guarantees.
2. **Reconstruct the progress.** Locate persisted states, transactions, acknowledgments and triggers. Separate what is in memory from what is recoverable. That A finished doesn't prove B is still runnable.
3. **Examine each boundary:** stop before and after saving and before and after producing the effect, lost response, repeated delivery and concurrent executors. Choose the mechanism with the [gap table](assets/failure-boundaries.md#gaps).
4. **Resolve repetition.** A timeout doesn't prove the effect didn't happen. You need a stable identity and a destination contract that allows querying or repeating without duplicating. If there is neither, stop for human intervention. Retries or local deduplication don't guarantee a single effect.
5. **Define who recovers:** owner, how it discovers the pending work, coordination among executors and retry limit. An expired job may still be running on the previous executor. What can't be resolved stays in a queryable state with cause, owner and procedure; a log is not enough.
6. **Check according to risk** with the [scenarios](assets/failure-boundaries.md#scenarios): interrupt, keep the storage, resume and look at the business result, not just the local state. A simulated exception doesn't prove recovery after a crash.
7. **Deliver** the boundary table and the findings.

## Delivery

| ID | Interruption point | What remains (persisted, external, unknown) | Who detects and continues | How it avoids repeating | Evidence |
|---|---|---|---|---|---|
| `RES-01` | After saving the order, before enqueueing | Order saved; message lost | No one | Not applicable | Confirmed in code |

- Findings with location, impact, mechanism (existing or proposed), priority and evidence status (skill `documentation-conventions`).
- If you only inspected: «mechanism identified; recovery not executed».
- If a diagram helps (sequence or states), reuse the table's IDs (skill `technical-design-conventions`, «Diagrams»).

## Tools

- Official documentation of the real storage, protocol and destination: their guarantees override generic patterns.
- Reference patterns in the [asset](assets/failure-boundaries.md#sources).

## Constraints

- The review is read-only; designing doesn't authorize implementing.
- Injecting failures, restarting processes, replaying messages or touching external destinations requires an authorized environment and effects. Never in production.
- Don't turn code reading into an operational guarantee: state what is still to be executed.
