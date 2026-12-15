# T02 — Switch: userConfig and state line

- **Plan:** [plan.md](../plan.md) · S01 · AC02
- **Blocked by:** T01
- **Estimate:** 76-92k
- **Skills:** write-skill, continuity

## Goal

- userConfig key `unattended`, string, options `off`, `local`, `branch`, default `off`, with a title and a description that say both switches must be on
- `state.md` template gets `- **Unattended:** off | local | branch` after `Plan`; `continuity` says who sets it (only the human) and that it is read with the userConfig

## Where

- `.claude-plugin/plugin.json:118` — new userConfig key after `plan_band`
- `flow/continuity/assets/state-template.md:3-6` — header line
- `flow/continuity/SKILL.md:12-17` — the line and who sets it
- `conventions/workflow-conventions/SKILL.md:88-136` — glossary English items `Unattended`, `off`, `local`, `branch` (the glossary test is case-sensitive)

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` passes (glossary-covers-flow-templates)
- `claude plugin validate .` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `5f75e69`
- **Tokens:** 50k
- **Locations:** 0 outside, 0 wrong

## Notes

—
