# Implementation: parallel and supervision

Part of skill `delegate-work`.

## Parallel implementers

- With N > 1, delegate at once up to N tasks that have no pending `Blocked by` and whose locations do not overlap, each to a new executor in its own worktree; the rest wait.
- Besides what each task edits, check what it only uses (layouts, shared components), and give plumbing that no task owns (database connection, formats, time zone) to a single task that goes first.
- When one stops for a model change (skill `implement-task`, Constraints), compare the `Model` line and locations of the tasks in progress with the pieces in doubt: let go on those that do not touch them, hold without a commit those that do, and take one question to the human with what stopped and what is held (in unattended mode, record it per skill `workflow-conventions`, «Unattended mode», «At a stop»; do not ask).
- Worktrees, their database and ports, branches and local merges: skill `ground-rules`, «Git».

## Supervise an implementation

Check, then commit and record.

1. Diff within scope, following the conventions for what it touched (the same ones `implement-task` loads, tests and their data included), and tests run by you.
2. With `tdd`, check the delivery has the red runs (with `after`, the bug's red run) and pass them to the reviewer; do not re-verify them by reverting code. What is missing, fix it or send it back according to `coordinator` (Constraints).
3. Compare what it touched with the approved design (the task's `Model` line and the model documents): a model change the design does not have is not accepted; stop it as a pending of the human (skill `implement-task`, Constraints).
4. Compare the skills it reported loading with those of the assignment, and what it touched outside the locations or found wrong with the list you sent.
5. Only then make the commit and mark the plan (skill `implement-task`, steps 5 and 6) with the executor that did it. Fill the task's `Implemented` fields:
   - `Executor`: tool · model, with `resumed` at the end if it was resumed; `orchestrator · <model>` when the orchestrator made a trivial change itself; a delegated one reports normally.
   - `Commit`.
   - `Tokens`: as the tool returns them (for example `subagent_tokens`; never the executor's own count). For a resumed executor, the returned figure minus the one at its previous delivery (so it compares with the `Estimate`), marked `resumed`. Trivial change made by the orchestrator: `—`.
   - `Time` (optional): the executor's run time as the tool reports it (`duration_ms`, formatted in the task template), never the orchestrator's wall clock; same resumed and trivial-change rules as `Tokens`.
   - `Locations`: how many it touched outside `Where` and how many were wrong, as it reported and you checked.
   - An old-format plan keeps its `Implemented` line.
6. If the actual cost exceeds the upper end of the `Estimate` range by more than 30 %, or a discovery task runs out of its budget, write at once a `Lesson:` line in the task's `## Notes` (task template, skill `workflow-conventions`), naming with `→ TNN` the pending tasks it applies to, and re-estimate those tasks right then (skill `workflow-conventions`, «Mode» and «Plan files»); if it is useful beyond the plan, also in «Learnings» of `.cazul/project.md`.
