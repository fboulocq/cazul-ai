# T08 — Branch mode and other stops

- **Plan:** [plan.md](../plan.md) · S02 · AC07
- **Blocked by:** T01
- **Estimate:** 65-80k
- **Skills:** write-skill, git-conventions

## Goal

- `git-conventions`: exception for `branch` mode: push the plan branch and open a PR, never touching `main`, never merge or tag
- `verify-running-app` and `dependency-conventions` name that unattended stops at their effects and new dependencies (one pointer each)

## Where

- `conventions/git-conventions/SKILL.md:45,55` — branch exception
- `flow/verify-running-app/SKILL.md:34` — pointer
- `conventions/dependency-conventions/SKILL.md:69` — pointer

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `3054cef`
- **Tokens:** 49k
- **Locations:** 0 outside, 0 wrong

## Notes

- `git-conventions:55` (Constraints) needed no change.
