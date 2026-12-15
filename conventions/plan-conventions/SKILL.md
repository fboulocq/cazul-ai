---
name: plan-conventions
description: Plan contract (mode, tasks, estimates, log, review, summary, templates). Use when you create or edit a plan or its tasks; type, risk, statuses and checker are in workflow-conventions.
---

# Plan conventions

Single source for the plan and its files. Change type, risk, plan statuses, the glossary and the plan checker are in the skill `workflow-conventions`; the others name this skill without redefining it.

## Plan and log

The mode comes from the risk and the number of tasks: the tasks, estimated before approval (who estimates and how, skill `scope-change`). A task is one assignment and one commit, whose `Estimate` is a worst-case range (its locations go in the task's `Where`); the stage is the unit of review and groups tasks.

| Risk | Tasks | Mode | What it is |
|---|---|---|---|
| Low | — | Direct | Scope and test in the chat, no plan |
| Moderate | One task, all clear | Minimal plan | Problem, criteria and one stage; at most one interview round |
| Moderate or Critical | Several tasks, all clear | One pass | Full interview before approval |
| Moderate or Critical | Long or uncertain | Staged | Approved in broad strokes; each stage is scoped with a short round when reached |

Critical never goes in Direct or Minimal plan. When in doubt, the next one in the order Direct → Minimal plan → One pass → Staged. The plan declares its mode in the `Mode` field of `Status` (Direct has no plan, so it is not declared).

- **Vertical task:** a narrow, complete path through all the layers it touches, demoable on its own, not a layer or a step. Exception: a wide refactor goes expand–contract (add the new beside the old, move the callers, remove the old), one task per step.
- **`Blocked by`:** IDs of earlier tasks, or `—`. Work the frontier: only tasks whose blockers are Done start.
- **`Model`:** optional line of a task file in the new format, for a task that touches the data model, a contract or a sensitive rule: entities and rule names separated by `, `, then contracts after ` · ` (`Order, Customer · POST /orders`). The checker validates the format and warns (`WARNING`, never an error) about each piece it does not find, only if the repo has `docs/glossary.md` or `docs/technical-design/`: entities, in the `Term` or `In code` column of the glossary and in the headings of `docs/technical-design/data-model.md`; rule names, in the headings of `docs/technical-design/rules.md`, beside those; contracts, as text in a file under `docs/contracts/` (if it exists). Case is ignored.
- **Discovery task:** one whose result decides the following tasks. Its `Estimate` is `open (discovery) · budget <N>k`. On reaching the budget it stops and returns its findings; the orchestrator re-plans the dependents.
- **Floor:** the minimum real cost of a task in this repo, taken from the last 3 `summary.md` (skill `scope-change`). An `Estimate` does not go below it; with no history, say so. It is the lower bound; the cap is the upper one.
- **Two formats:** the new one (compact `Status`, criteria inside their stage, one file per task) is what the [plan template](assets/plan.md) and the [task template](assets/task.md) write; the old one (`Acceptance criteria` section, `Covers`, `Assignment`, free-text `Implemented`, tasks inline in a minimal plan) stays valid, is not migrated and keeps every rule it had. The checker detects which one a plan is; read and edit a plan in its own format.
- **One criterion, one stage:** a criterion lives inside the stage that delivers it; a task's `Plan` line names its stage and the one criterion it serves (a polish task from `review-changes` serves none and writes `polish` instead).
- **One file per task:** every task is `tasks/TNN-<slug>.md` (see the [task template](assets/task.md)), a minimal plan's too; the stage has one index line per task, and `[x]` with ` · <real>k / <lo>-<hi>k` when done (real is the `Tokens` of its `Implemented`; the range is the original `Estimate`). Run time is recorded only from the harness (`duration_ms`) in `Implemented` `Time`, never wall clock or effort, and there is no size line per stage: `Size` is the only place.
- **`Implemented`:** the fields `Executor`, `Commit`, `Tokens`, `Locations` and the optional `Time`, written by the orchestrator after supervising (skill `delegate-work`); the stage's `Review` line is `pending`, `at the end` or `round N · <result> → [review](review.md#<anchor>)`, and the reviewer and the detail live in `review.md`.
- **Needs from human:** optional field of a stage for what only the human can give and blocks it (a domain, credentials, a legal review, a model change the implementer stopped for: skill `implement-task`, Constraints). Before starting a stage, check its `Needs from human`; if something is missing, stop and ask the human. The copy to `state.md` is in the skill `continuity`. The checker does not validate it (free text).
- **Unattended changes:** provisional `⏳` changes and `🤖` adjustments are written in `Decisions` as the [plan template](assets/plan.md) shows; the rule is in skill `workflow-conventions`, «Unattended mode».
- **Task cap:** a task whose `Estimate` reaches 180k at any ceiling (the original upper end, the re-estimate or a discovery budget) is split before delegating: the real cost can exceed the estimate and at smaller session windows it leaves little room before autocompact. Below that it stays whole. The checker fails a pending task at the cap and only warns on a done one. Only the human changes the cap; the agent never raises it.
- **Correction round:** a task with its own review or a second opinion (screens, auth, security) writes the round apart: `Estimate: 110-140k · correction 80-150k`, also after a re-estimate (`70-90k → 120-150k (after T03) · correction 80-150k`). Other tasks fold it into the range. Past ~120k tokens used the round goes to another executor (skill `delegate-work`). The task cap applies to each part, and `Size` Tasks adds both. The `Reviews` row of `Size` counts a second round in stages that change validators or many skills.
- **Re-estimating:** after approval, keep the original value and append the new one: `Estimate: 80-100k → 200-250k (after T03)`. A second re-estimate chains another arrow: `80-100k → 200-250k (after T03) → 230-280k (after T05)`. The summary compares the actual against the first range. If any range, the original or a re-estimate, reaches the cap, split the task before delegating it (numbering as in the plan template).
- **Lesson that names tasks:** `Lesson: <what it taught> → T46, T47` (or a range, `→ T50-T57`) in `## Notes` names the pending tasks it applies to (the arrow and IDs are optional). Apply it at once: re-estimate each one with `(after TNN)`, the lesson's task, and split it if it reaches the cap. The checker warns about a named pending task without that `(after TNN)` (any in the chain counts), about an unknown ID and about a closing arrow that starts with a task ID but is not such a list.
- **One per job:** reuse the current plan; do not create a parallel one or migrate existing ones: the old and the new format coexist.
- **Location:** `docs/plans/YYYY-MM-DD-description/plan.md`, with the [plan template](assets/plan.md) (how to fill each field is in its opening comment).
- **`review.md`:** in the same folder, with the [review template](assets/review.md): one section per review round and one for the adversarial review. Create it with the first recorded review and link it from the stage's `Review`.
- **`log.md`:** in the same folder, with the [log template](assets/log.md). It is the log; create it only if something does not fit in one line of the plan (surprise, decision with options, measurement, red run of a bug).
- **Analysis:** if the plan derives from one, link it in `Origin`; if it is long, save it as `<area>-analysis.md` in the plan's folder (skill `documentation-conventions`, «Analysis»).
- **`summary.md`:** in the same folder, with the [summary template](assets/summary.md), when closing the whole plan (skill `close-task`): what was done, what was decided and discarded and why, and what it taught. Fixed titles, to compare the summaries of all plans. Link it in the plan's `Summary`.
