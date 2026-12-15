# T07 — Executors stop by the rule

- **Plan:** [plan.md](../plan.md) · S02 · AC07
- **Blocked by:** T01
- **Estimate:** 76-92k
- **Skills:** write-skill, delegate-work, implement-task

## Goal

- `delegate-work`: in unattended mode, a stopped task stays `Blocked` and the orchestrator delegates the next frontier task
- `implement-task`: a model or contract change, a new dependency or a branch switch with uncommitted changes stops the task as today; unattended does not answer it

## Where

- `flow/delegate-work/SKILL.md:53,56,72` — frontier when a task stops
- `flow/implement-task/SKILL.md:22,89-97` — stops; add the dependency and data-deletion stops after :97

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

—

## Notes

—
