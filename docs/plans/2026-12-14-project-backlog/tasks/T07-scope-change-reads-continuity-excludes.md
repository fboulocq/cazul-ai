# T07 — scope-change reads, continuity excludes

- **Plan:** [plan.md](../plan.md) · S02 · AC07
- **Blocked by:** T01
- **Estimate:** 80-100k
- **Skills:** write-skill, documentation-conventions

## Goal

- scope-change checks the backlog for items the change overlaps and, when a plan takes one, notes it so close-task deletes it.
- continuity says backlog items never go into `state.md`, only its link when relevant.

## Where

- `flow/scope-change/SKILL.md:12` — step 1, read overlapping items
- `flow/scope-change/SKILL.md:31-37` — step 10, an item taken by the plan
- `flow/continuity/SKILL.md:21` — items never in `state.md`
- `flow/continuity/assets/state-template.md:35` — same rule in its comment

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `2289cf1`
- **Tokens:** 51k
- **Locations:** 0 outside, 0 wrong

## Notes

—
