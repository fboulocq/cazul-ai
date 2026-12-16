# T05 — Flow skills name the new owners

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T03
- **Estimate:** 60-75k
- **Skills:** write-skill

## Goal

- Every reference in `flow/` to a moved section names `technical-design-conventions` or `diagram-conventions`.
- A row that names both the Technical Design and another rule is split so each names its owner.

## Where

- `flow/design-solution/SKILL.md:20,26,30,43`
- `flow/scope-change/SKILL.md:40`
- `flow/start-project/SKILL.md:52,54`
- `flow/implement-task/SKILL.md:43`
- `flow/review-changes/SKILL.md:63,66,67`
- `flow/close-task/SKILL.md:32`
- `flow/interview-decisions/SKILL.md:16`

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `grep -rn "documentation-conventions" flow/` shows no moved section name

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** this commit (hash in the delivery)
- **Tokens:** ~20k
- **Locations:** 0 outside, 0 wrong; split rows: `close-task:32` (README/guides vs Technical Design), `implement-task:43` (two rows), `review-changes:63` (both skills named); Backlog/ADR/analysis references in `flow/` stay in `documentation-conventions`

## Notes

—
