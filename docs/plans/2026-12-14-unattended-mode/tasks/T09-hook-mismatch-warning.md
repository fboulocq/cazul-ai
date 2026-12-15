# T09 — Hook mismatch warning

- **Plan:** [plan.md](../plan.md) · S03 · AC08
- **Blocked by:** T02
- **Estimate:** 130-150k
- **Skills:** write-skill

## Goal

- `session-start.sh` reads `CLAUDE_PLUGIN_OPTION_UNATTENDED` (default `off`) and the `Unattended:` line of `state.md`; prints one warning line naming both when they differ; nothing when they match or both are off
- New scenarios in `hooks/test-hooks.ps1` for match, mismatch and a missing line

## Where

- `hooks/session-start.sh:67` — read and warn, after the size warnings and outside the `compact | resume` case (:76-102), so it runs every session
- `hooks/test-hooks.ps1:41-63` — `New-Project` gets a `state.md` fixture; add `CLAUDE_PLUGIN_OPTION_UNATTENDED` to the cleared list; scenarios

## Done when

- `pwsh -NoProfile -File hooks/test-hooks.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `852355d`
- **Tokens:** 70k
- **Locations:** 0 outside, 0 wrong

## Notes

- Orchestrator adjustment to the warning text broke `test-hooks.ps1` (unescaped backticks, and the test expects the exact text); reverted in `0e2a856`. The hook says «on only when both are on and equal»: the rule does not say which value wins with `local` and `branch`; left for the final review.
- The `Skills` line names write-skill, but the task edits a hook and its tests: the executor loaded ground-rules, testing-conventions and code-readability.
- `test-hooks.ps1` 1.0 s limit is tight on this machine (baseline also tripped once): 97 OK.
