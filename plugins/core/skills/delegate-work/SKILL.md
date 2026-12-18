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
     - Size: one plan task per assignment, with its `Estimate` so the executor knows the budget (plan template, skill `workflow-conventions`).
     - The task: a task file (skill `workflow-conventions`, «Plan files») is the assignment. Pass its path and open from the plan only that file and its index line; the executor reads the criterion of its `Plan` line in `plan.md` by ID (old format: those of its `Covers`). An old-format inline task goes copied: its `Estimate`, criteria and decisions.
     - Locations, for an implementation: the task's `Where` locations (old format: those in its `Estimate`) are a starting point; the executor verifies them, and reports what it touched outside the list and which ones were wrong.
     - Context: the paths of the model files, the model documents that exist (`docs/glossary.md`, `docs/technical-design/data-model.md`, `docs/technical-design/architecture.md`, `docs/contracts/`), the branch, only the skills from `## Skills` of `.cazul/project.md` that touch that assignment, and `## Structure` if it creates files.
     - The plan and the log are cited for reference, without sending the executor to read them whole.
     - Executor: its role agent already knows it is a delegated executor and has the flow skill loaded; what it must not do is stated in that skill.
   - Research: for broad investigations (spanning several folders, components or sources, more than 2-3 searches resolve), for the tensions before the interview and for estimating the draft tasks of a plan (skill `scope-change`, steps 4 and 8); ask for what the skill `research-question` returns. One researcher by default; up to 3 in parallel when the read splits into independent parts (different components or folders, or groups of tasks when estimating), each with its part. An estimating assignment follows the skill `scope-change`, step 8. Merge what they return and verify it (step 6). Do small searches yourself; the estimate too only for a one-task draft (skill `scope-change`, step 8).
   - Parallel implementers: the limit is `${user_config.parallel_implementers}` (default 1). With 1, one task at a time on the same tree; with more: [implementation](assets/implementation.md), «Parallel implementers».
   - Short description of the assignment (the one the tool shows, e.g. `description` of `Agent`): `<Role> · <stage> · <model>`, e.g. `Implement · S02 · <model>`. Role: `Implement`, `Review` or `Research`; without a plan, `—` in the stage; model: the one from `agent-routing.json`, the same you pass in the call. Without `model`, a Claude subagent runs with the orchestrator's model: always pass it, and when reporting name the model you passed.
5. **Move to the next candidate** from step 3 if the executor fails, does not respond, has no session, ran out of quota or ends with no verifiable result: the implementer, with no changes; the reviewer or researcher, with no report. First, cancel its work if still active and check with `git status` that the tree is as you left it; never two executors on the same tree (parallel implementers each have their own worktree). Say so in one line. In unattended mode, a task that stops stays `Blocked` and you delegate the next frontier task instead of waiting (skill `workflow-conventions`, «Unattended mode», «At a stop»).
6. **Supervise:** what an executor reports is not evidence until you verify it.
   - Implementation: check, then commit and record with [implementation](assets/implementation.md), «Supervise an implementation».
   - Review: it goes on that commit; verify its blockers before accepting them (skill `review-changes`).
   - Research: the researcher is read-only, so you save its report as it arrives (before using it) in `research/<topic>.md` of the plan folder, or `.cazul/research/<topic>.md` with no plan, filling the template of skill `research-question`. Then verify the evidence that supports the conclusion; open each `file:line` location it returns.
7. **Note in `state.md`, section «In flight»** (format in its template, skill `coordinator`, «Continuity»), who has each assignment and how to resume it, researchers included, to recover if the session is cut: before delegating, add the line; on each delivery, remove or change it.

If the human chooses to continue without configuration (step 2), the orchestrator handles it: it implements, and to review and research it uses the `reviewer` and `researcher` agents.

## Format

Rows of `agent-routing.json` (`role`, `priority`, `tool`, `model`, `effort`, `size`) and `criteria`: [routing format](assets/routing-format.md).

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
