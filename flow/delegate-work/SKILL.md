---
name: delegate-work
description: Delegate a role (implement, review or research) to the executor in `.cazul/agent-routing.json`, with a fallback, and supervise its delivery. Use when a skill asks for another agent to do it.
---

# Delegate work

## Roles

| Role | Who |
|---|---|
| Orchestrator | The session the human opened: scopes, delegates, supervises and closes |
| Implementer | Whoever runs `implement-task` |
| Reviewer | Whoever reviews the commits of a piece of work with `review-changes`, read-only, except for the temporary copy used for mutations (skill `review-changes`) |
| Researcher | Whoever runs `research-question` |

## Steps

1. **Read the configuration** in `.cazul/agent-routing.json` of the open repo, its `claude-code` list: per role, executors with priority, tool, model and effort (optional). It is personal to each repo and lives outside Git: it is created from the [template](assets/agent-routing-template.json) and the human edits it.
2. **If it does not exist or has no rows for the role, stop before delegating or implementing** and ask: create it from the template (skill `coordinator` or `sync-setup`) or continue without configuration (see below). The same if the candidate's tool has no active session (commands in [tools](assets/tools.md)). Do not go on without an answer.
3. **Pick the executor**, in this order:
   1. Candidates: the rows of the role, by priority (1 first): for a trivial change (see [Trivial change](#trivial-change)) the rows with `size: trivial` first; otherwise only the rows without `size`.
   2. For review, the model does not matter, the agent does: the reviewer is new in round 1 and never the one that implemented, not even resumed, nor the orchestrator if it implemented; in later rounds it may be resumed under the conditions of step 4. The same model as the implementer is fine.
   3. Apply the human's criteria in `agent-routing.json`, if any.
   4. Keep the one with the lowest remaining priority number.

   Never choose an executor that is not in `agent-routing.json`.
4. **Delegate.** Before each attempt, announce in one line with the reason ("Review: <tool · model · effort> · priority 1, a new agent, not the implementer") and go on without waiting for an answer.
   - Each assignment goes to a new executor, which ends with its delivery. Only exceptions: resume the same executor only if all of this holds:
     1. Same role, and the same stage of the same plan (no plan: the same request).
     2. The assignment is one of:
        - Fix the IDs of a review of that stage, review its next round, or, for the reviewer, receive the mutation results that `review-changes` asks for (the round does not exceed the maximum of `review-changes`).
        - The next task of the stage (no plan: the next piece of the request), role `Implement`, sequential (`parallel_implementers` 1), whose `Where` overlaps what the executor already touched or read. The executor's returned tokens plus the upper end of that task's `Estimate` must stay under the cap in 4.
        - Research: a follow-up question on the same topic, under the same cap.
     3. Its ID is in `state.md` (step 7).
     4. It used less than about 120k tokens (the figure the tool returned, step 6). Past that, the assignment goes to a new executor, self-sufficient (for a correction, the IDs to fix and their evidence).

     Say so in the attempt line: "Resuming implementer `<id>`: fixes F01 of S02" or "Resuming implementer `<id>`: next task T03, shares <files>". A new plan or topic always goes to a new executor. Reviewer independence is unchanged: a reviewer is never an implementer of that work.
   - Before implementing, prepare the branch yourself (skill `implement-task`).
   - Self-sufficient assignment: what it carries.
     - Language: written in English (skill `ground-rules`, «Language»); it states the `Docs language` (line of `.cazul/project.md`, skill `ground-rules`, «Language») for what the executor writes in files.
     - Size: one plan task per assignment, with its `Estimate` so the executor knows the budget (plan template, skill `plan-conventions`).
     - The task: a task file (skill `plan-conventions`, «One file per task») is the assignment. Pass its path and open from the plan only that file and its index line; the executor reads the criterion of its `Plan` line in `plan.md` by ID (old format: those of its `Covers`). An old-format inline task goes copied: its `Estimate`, criteria and decisions.
     - Locations, for an implementation: the task's `Where` locations (old format: those in its `Estimate`) are a starting point; the executor verifies them, and reports what it touched outside the list and which ones were wrong.
     - Context: the paths of the model files, the model documents that exist (`docs/glossary.md`, `docs/technical-design/data-model.md`, `docs/technical-design/architecture.md`, `docs/contracts/`), the branch, only the skills from `## Skills` of `.cazul/project.md` that touch that assignment, and `## Structure` if it creates files.
     - The plan and the log are cited for reference, without sending the executor to read them whole.
     - Executor: its role agent already knows it is a delegated executor and has the flow skill loaded; what it must not do is stated in that skill.
   - Research: for broad investigations (spanning several folders, components or sources, more than 2-3 searches resolve), for the tensions before the interview and for estimating the draft tasks of a plan (skill `scope-change`, steps 4 and 8); ask for what the skill `research-question` returns. One researcher by default; up to 3 in parallel when the read splits into independent parts (different components or folders, or groups of tasks when estimating), each with its part. An estimating assignment follows the skill `scope-change`, step 8. Merge what they return and verify it (step 6). Do small searches yourself, never the estimate (skill `scope-change`, step 8).
   - Parallel implementers: the limit is `${user_config.parallel_implementers}`; only if `${user_config.…}` is still visible (the tool did not substitute it), use 1.
     - With 1, one task at a time on the same tree, as above.
     - With N > 1, delegate at once up to N tasks that have no pending `Blocked by` and whose locations do not overlap, each to a new executor in its own worktree; the rest wait.
     - Besides what each task edits, check what it only uses (layouts, shared components), and give plumbing that no task owns (database connection, formats, time zone) to a single task that goes first.
     - When one stops for a model change (skill `implement-task`, Constraints), compare the `Model` line and locations of the tasks in progress with the pieces in doubt: let go on those that do not touch them, hold without a commit those that do, and take one question to the human with what stopped and what is held (in unattended mode, record it per skill `workflow-conventions`, «Unattended mode», «At a stop»; do not ask).
     - Worktrees, their database and ports, branches and local merges: skill `git-conventions`.
   - Short description of the assignment (the one the tool shows, e.g. `description` of `Agent`): `<Role> · <stage> · <model>`, e.g. `Implement · S02 · <model>`. Role: `Implement`, `Review` or `Research`; without a plan, `—` in the stage; model: the one from `agent-routing.json`, the same you pass in the call. Without `model`, a Claude subagent runs with the orchestrator's model: always pass it, and when reporting name the model you passed.
5. **Move to the next candidate** from step 3 if the executor fails, does not respond, has no session, ran out of quota or ends with no verifiable result: the implementer, with no changes; the reviewer or researcher, with no report. First, cancel its work if still active and check with `git status` that the tree is as you left it; never two executors on the same tree (parallel implementers each have their own worktree). Say so in one line. In unattended mode, a task that stops stays `Blocked` and you delegate the next frontier task instead of waiting (skill `workflow-conventions`, «Unattended mode», «At a stop»).
6. **Supervise:** what an executor reports is not evidence until you verify it.
   - Implementation: check, then commit and record.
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
     6. If the actual cost exceeds the upper end of the `Estimate` range by more than 30 %, or a discovery task runs out of its budget, write at once a `Lesson:` line in the task's `## Notes` (task template, skill `plan-conventions`), naming with `→ TNN` the pending tasks it applies to, and re-estimate those tasks right then (skill `plan-conventions`, «Plan and log»); if it is useful beyond the plan, also in «Learnings» of `.cazul/project.md`.
   - Review: it goes on that commit; verify its blockers before accepting them (skill `review-changes`).
   - Research: the researcher is read-only, so you save its report as it arrives (before using it) in `research/<topic>.md` of the plan folder, or `.cazul/research/<topic>.md` with no plan, filling the template of skill `research-question`. Then verify the evidence that supports the conclusion; open each `file:line` location it returns.
7. **Note in `state.md`, section «In flight»** (format in skill `continuity`), who has each assignment and how to resume it, researchers included, to recover if the session is cut: before delegating, add the line; on each delivery, remove or change it.

If the human chooses to continue without configuration (step 2), the orchestrator handles it: it implements, and to review and research it uses the `reviewer` and `researcher` agents.

## Format

`agent-routing.json` has the `claude-code` list and `criteria`. Each row of the list:

- `role`: `Implement`, `Review` or `Research`.
- `priority`: the order in which each executor of the same role is tried (step 3).
- `tool`: the executor's tool.
- `model`: the model alias, which Claude Code resolves (https://code.claude.com/docs/en/subagents#choose-a-model).
- `effort`: optional; absent if the model does not support it.
- `size`: optional; `trivial` marks an `Implement` or `Review` row used only for trivial changes (see [Trivial change](#trivial-change)); rows without `size` serve everything else. No trivial `Review` row → the normal rows.

`criteria` is a list of texts from the human that add to the kit's, never replace them. To change a model, change only `model`.

## Trivial change

With or without a plan (a plan task can be trivial), a change is trivial only if all hold; if any fails, it is not:

1. Up to 2 files and about 20 lines.
2. You already know the exact location (`file:line`) and the exact change (the line to change or the text to write): nothing to investigate or decide.
3. One command or reading the diff checks it.
4. It needs at most one skill.

- Who: with an `Implement` row `size: trivial`, delegate to it (step 3), with the exact location and change in the assignment. Without one, the orchestrator makes it itself (code, tests, documentation or CHANGELOG): it already knows the exact change, and an assignment would cost an executor's startup (~25k tokens) to apply it; it follows `implement-task` steps for it (tests per strategy, check command, commit), and in a plan task `Executor` is `orchestrator · <model>` and `Tokens` `—` (step 6).
- Guards: before editing, announce in one line the human sees: "Trivial: `<file:line>`, ~N lines, check `<command>` → <executor or orchestrator>"; if you cannot write it, or the location or current text is not as expected, delegate to the normal rows. Before the commit, `git diff --stat`, for your own change and for a delegated one on delivery: more than 2 files or about 20 lines → reject (your own: `git restore` those files) and delegate to the normal rows.
- Review: without a plan, code goes to the `Review` row with `size: trivial` (never the one who implemented); documentation or CHANGELOG only, your diff check is enough. In a plan, the stage review applies as usual.

## Tools

Invocations and how to check the active session: [tools](assets/tools.md).

## Constraints

- Do not choose or name models outside the repo's `.cazul/agent-routing.json`; if a criterion looks wrong, propose the change to the human.
- Do not delegate commits, push or questions to the human.
- A question or report from an executor goes to the human in `Language` (skill `ground-rules`, «Language»); never paste its English text.
