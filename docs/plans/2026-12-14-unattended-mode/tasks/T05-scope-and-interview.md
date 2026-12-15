# T05 — Scope and interview for unattended

- **Plan:** [plan.md](../plan.md) · S02 · AC05
- **Blocked by:** T01, T04
- **Estimate:** 76-92k
- **Skills:** write-skill, scope-change, interview-decisions

## Goal

- `scope-change` step 8: with unattended on in the project, recommend One pass so the whole plan is approved at once
- `interview-decisions`: unattended answers a question inside an approved plan with its recommendation and 🤖; it stops on a stage round, a deferred risk and a term clash

## Where

- `flow/scope-change/SKILL.md:27` — step 8 (mode choice)
- `flow/interview-decisions/SKILL.md:11,16,19,24-30` — deferred risk, recommendations, «assume my recommendations», stage round

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `b3346a5`
- **Tokens:** 51k
- **Locations:** 0 outside, 0 wrong

## Notes

—
