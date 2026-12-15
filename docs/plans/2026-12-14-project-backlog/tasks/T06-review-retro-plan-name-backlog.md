# T06 — Review, retrospective and plan name the backlog

- **Plan:** [plan.md](../plan.md) · S02 · AC06
- **Blocked by:** T01
- **Estimate:** 90-120k
- **Skills:** write-skill, documentation-conventions, plan-conventions

## Goal

- A declined polish task leaves its Suggestions for close-task to record in the backlog.
- The retrospective compares pending work against the backlog too.
- The plan template's «Out of scope» comment says the exclusion stays there and work worth doing later goes to the backlog at close.

## Where

- `flow/review-changes/SKILL.md:99` — declined polish
- `meta/retrospective/SKILL.md:23` — compare with the backlog
- `conventions/plan-conventions/assets/plan.md:84` — «Out of scope» guidance (in the opening comment, not a new label)

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` and `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` pass

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `b567807`
- **Tokens:** 47k
- **Locations:** 0 outside, 1 wrong (plan template :84 is the heading; the guidance went in the opening comment, :5)

## Notes

—
