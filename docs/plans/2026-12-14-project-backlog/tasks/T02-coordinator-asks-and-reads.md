# T02 — Coordinator asks and reads the backlog

- **Plan:** [plan.md](../plan.md) · S01 · AC02
- **Blocked by:** T01
- **Estimate:** 76-92k
- **Skills:** write-skill, documentation-conventions

## Goal

- When creating `.cazul/`, the backlog is one more option in the single memory question, and the answer is recorded in `project.md`.
- The coordinator reads the backlog when picking the next work and lists its relevant items in «Before leaving it alone».
- Items never go into `project.md`.

## Where

- `flow/coordinator/SKILL.md:14-16` — step 2, memory question and record
- `flow/coordinator/SKILL.md:23` — step 3, read the backlog when picking work
- `flow/coordinator/SKILL.md:40` — «Before leaving it alone»
- `flow/coordinator/assets/project-template.md:5-8` — `- **Backlog:** docs/backlog.md | no backlog (declined YYYY-MM-DD)` line, with its comment

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- The question is asked once and the line format matches T01

## Implemented

—

## Notes

—
