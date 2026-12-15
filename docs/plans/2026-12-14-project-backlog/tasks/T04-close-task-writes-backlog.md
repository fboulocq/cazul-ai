# T04 — close-task writes the backlog

- **Plan:** [plan.md](../plan.md) · S02 · AC04
- **Blocked by:** T01
- **Estimate:** 76-92k
- **Skills:** write-skill, documentation-conventions, plan-conventions

## Goal

- On closing a plan, close-task adds one backlog item per piece worth doing later (out of scope, declined Suggestions, accepted deferred risks, baseline controls left for later), with the next ID, without asking.
- The summary's «Left for other work» links the `BL` items instead of copying them.
- It deletes the items the plan resolved and lists added and deleted items in the close report; with no backlog, it lists the pending items in the chat.

## Where

- `flow/close-task/SKILL.md:33` — summary step: link `BL` items
- `flow/close-task/SKILL.md:35-38` — delete resolved items
- `flow/close-task/SKILL.md:41` — close report lists items; no-backlog case in the chat
- `conventions/plan-conventions/assets/summary.md:58-60` — «Left for other work» links items

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` and `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` pass

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `63372ad`
- **Tokens:** 50k
- **Locations:** 0 outside, 0 wrong

## Notes

—
