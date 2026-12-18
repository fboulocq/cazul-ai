<!--
How to fill each field (delete this comment on delivery). The rules are in the skill `workflow-conventions`, «Mode» and «Plan files»; `check_plan.ps1` validates the result.
- Location: tasks/TNN-<slug>.md in the plan's folder; the slug is the title in kebab-case and the plan's index line links the file. The file is the assignment: the executor reads it, not the plan.
- Plan: `[plan.md](../plan.md) · S01 · AC01`, the stage and the one criterion it serves; a polish task, which serves no criterion, writes `polish` instead: `[plan.md](../plan.md) · S01 · polish`.
- Blocked by: `—` or IDs of earlier tasks.
- Estimate: the range alone, `70-90k`; re-estimated, `70-90k → 120-150k (after T03)`, and `→ 150-190k (after T05)` chained for each further one; with its own review or second opinion, the correction round apart, `110-140k · correction 80-150k`; discovery, `open (discovery) · budget <N>k`.
- Skills: the skills the executor loads before reading code.
- Model: optional, only when the task touches the data model, a contract or a sensitive rule; entities and rule names separated by `, `, then contracts after ` · `: `Order, Customer · POST /orders`. Delete the line if it does not apply. The checker warns about a piece it does not find in `docs/glossary.md`, the data model, `docs/technical-design/rules.md` or `docs/contracts/` (skill `workflow-conventions`).
- Goal: what has to remain and the decisions it needs, in 3-6 bullets.
- Where: one bullet per location, `` - `path:lines` — what changes ``; the executor verifies each before editing.
- Done when: one bullet per check, a command or an observable condition.
- Implemented: `—` until delivery; then four lines (five with Time), filled by the orchestrator after supervising (skill `delegate-work`): `- **Executor:** <tool · model>`, `- **Commit:** `<sha>``, `- **Tokens:** <n>k` (what the delegating tool reports), `- **Locations:** <N outside, M wrong>` (always present; `-` when Where had no locations) and optional `- **Time:** <duration>` after Tokens: `48s`, `3m 12s` or `1h 05m`, from the tool's `duration_ms` rounded to seconds (resumed executor: difference from the previous delivery, marked `resumed` as Tokens; trivial change by the orchestrator: `—`). Tasks without it stay valid.
- Notes: surprises and decisions that do not fit above, and orchestrator adjustments. A deviation that deserves it leaves a line `Lesson: <what it taught> → T46, T47` (skill `delegate-work`); the arrow and the pending tasks it applies to are optional, and those tasks are re-estimated at once (skill `workflow-conventions`).
-->

# T01 — <result of the task>

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** — | T01, T02
- **Estimate:** 70-90k
- **Skills:** <skill>, <skill>
- **Model:** <Entity>, <Entity> · <contract>

## Goal

- <what has to remain, and the decision it needs>

## Where

- `<path:lines>` — <what changes>

## Done when

- <command or condition>

## Implemented

—

## Notes

—
