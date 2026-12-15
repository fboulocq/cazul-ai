# T09 — Polish: review suggestions F01-F03

- **Plan:** [plan.md](../plan.md) · S03 · polish
- **Blocked by:** T08
- **Estimate:** 40-60k
- **Skills:** write-skill

## Goal

Close the Suggestions F01, F02 and F03 of the final review ([review](../review.md#s03--round-1)), approved by the human on 2026-12-14.

## Where

- `tests/sessions/language-dual/scenario.json:6`, `tests/sessions/language-english/scenario.json:6`, `tests/sessions/language-spanish/scenario.json:7` — F01: follow-up answers the backlog question; expected `project.md` check includes the `Backlog` line
- `flow/review-changes/SKILL.md:97` — F02: findings noted for other work go to the backlog through `close-task`
- `flow/interview-decisions/SKILL.md:11` — F03: an accepted deferred risk becomes a backlog item at close (pointer only)

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` and `pwsh -NoProfile -File scripts/test-run-session.ps1` pass
- Each of F01-F03 meets its `Closes when` in `review.md`

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `29f97fe`
- **Tokens:** 48k
- **Locations:** 0 outside, 0 wrong

## Notes

—
