# T04 — Plan format for unattended decisions

- **Plan:** [plan.md](../plan.md) · S02 · AC04
- **Blocked by:** T01
- **Estimate:** 76-92k
- **Skills:** write-skill, plan-conventions, workflow-conventions

## Goal

- Plan template comment: `🤖 <decision> — because <reason> — orchestrator (unattended), YYYY-MM-DD` and provisional `⏳ <change> — because <reason> — orchestrator (unattended), YYYY-MM-DD · commit <sha>`; the frozen-Decisions sentence names them as the only exception
- Log template: a provisional change with options goes to the log too, if it does not fit in one line
- `plan-conventions` «Plan and log» names provisional changes where it covers `Needs from human` and re-estimating
- Edits stay inside the template comments, so the glossary test needs no new term; `test_check_plan.ps1` still passes

## Where

- `conventions/plan-conventions/assets/plan.md:5,36-41` — format and exception
- `conventions/plan-conventions/assets/log.md:37-38` — provisional changes
- `conventions/plan-conventions/SKILL.md:32` — pointer

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `9204772`
- **Tokens:** 50k
- **Locations:** 0 outside, 0 wrong

## Notes

- `plan.md:36-41` (Decisions examples) left untouched: the formats live in the template comment, so the glossary test needs no new term.
