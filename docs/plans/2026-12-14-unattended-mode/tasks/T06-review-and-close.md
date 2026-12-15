# T06 — Review and close with provisional work

- **Plan:** [plan.md](../plan.md) · S02 · AC06
- **Blocked by:** T04
- **Estimate:** 76-92k
- **Skills:** write-skill, review-changes, close-task

## Goal

- `review-changes`: unattended makes the polish task provisional; Suggestions it does not take stay in `review.md`, not declined; a stage with a provisional ⏳ is reviewed only after the human answers
- `close-task`: a provisional ⏳ blocks the close; a refusal reverts its commit and redoes the dependent tasks; adding to the backlog without asking never covers a deferred risk

## Where

- `flow/review-changes/SKILL.md:95,99-100` — round limit, polish task
- `flow/close-task/SKILL.md:18,33` — ⏳ check, backlog

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `8bf36ea`
- **Tokens:** 53k
- **Locations:** 0 outside, 0 wrong

## Notes

- Orchestrator adjustments: «Suggestions it does not take» → «Suggestions left out of it».
