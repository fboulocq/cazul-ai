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

- **Executor:** Claude Code · sonnet
- **Commit:** `8e5dc1e`
- **Tokens:** 57k
- **Locations:** 0 outside, 1 wrong (template line is :9 and comment :11, not :5-8)

## Notes

- Orchestrator adjustments: `Backlog` added to the glossary row of `workflow-conventions` (haiku, 44k) so `glossary-covers-flow-templates` passes; the template path became a `<file, usually docs/backlog.md>` placeholder, since the glossary test reads `|` values as terms.
- `sync-setup` does not yet add the `Backlog` line to an existing `project.md`: T03.
