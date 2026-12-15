# T11 — Off when the switches differ

- **Plan:** [plan.md](../plan.md) · S03 · AC08
- **Blocked by:** T10
- **Estimate:** 50-65k
- **Skills:** write-skill, workflow-conventions

## Goal

- Fix review F01: the mode is on only when both switches are on and equal; when they differ it is off. One definition in `workflow-conventions`; the others name it

## Where

- `conventions/workflow-conventions/SKILL.md:143` — the definition
- `conventions/git-conventions/SKILL.md:45` — `branch` means both switches set to `branch`
- `flow/coordinator/SKILL.md:41` — names the rule
- `flow/continuity/SKILL.md:21` — same wording
- `hooks/session-start.sh:79` — text already says «both are on and equal»; only check it matches

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `51c7698`
- **Tokens:** 44k
- **Locations:** 0 outside, 0 wrong

## Notes

- The hook text already matched; not changed.
