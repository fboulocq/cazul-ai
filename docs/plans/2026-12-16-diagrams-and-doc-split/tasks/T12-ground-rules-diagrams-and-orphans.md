# T12 — ground-rules owns diagrams and orphans

- **Plan:** [plan.md](../plan.md) · S04 · AC08
- **Blocked by:** T02
- **Estimate:** 60-75k
- **Skills:** write-skill

## Goal

- «Brevity»: if the human says they do not understand, or you explain the same thing twice, switch to a diagram or a worked example (format: skill `diagram-conventions`); the «only when the human asks» limit goes.
- «Scope»: remove the imports, variables and functions your change left unused; dead code that was already there is flagged, not removed. No stack example.
- `coordinator` line 36 and the `diagram-conventions` opening point to «Brevity».

## Where

- `conventions/ground-rules/SKILL.md:14,34`
- `flow/coordinator/SKILL.md:36`
- `conventions/diagram-conventions/SKILL.md` — opening paragraph

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `grep -rn "only when the human asks"` finds nothing

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit
- **Tokens:** 40k
- **Locations:** 0 outside; diagram-conventions opening already pointed to «Brevity»

## Notes

—
