# T08 — ERD on top of the data model

- **Plan:** [plan.md](../plan.md) · S02 · AC04
- **Blocked by:** T01
- **Estimate:** 50-65k
- **Skills:** write-skill, technical-design-conventions

## Goal

- The data model template opens with the keys-only Mermaid `erDiagram`; the rule (entities, PK and FK only, no other attributes) lives once, in `technical-design-conventions`.
- The Technical Design template links the data model's ERD instead of drawing it; «State files» stays for projects without a database.
- The examples follow.

## Where

- `conventions/technical-design-conventions/assets/data-model.md:7` — ERD block
- `conventions/technical-design-conventions/assets/technical-design.md:10,30-48` — link instead of ERD
- `conventions/technical-design-conventions/assets/data-model-example.md:6`
- `conventions/technical-design-conventions/SKILL.md` — «Mandatory» ERD bullet and «Data model» bullet

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` passes

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** this commit
- **Tokens:** 45k
- **Locations:** 0 outside; `technical-design.md` index also drops its separate data model line (the ERD line links it)

## Notes

—
