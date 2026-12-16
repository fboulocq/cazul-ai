# T13 — Hook brevity line names diagrams

- **Plan:** [plan.md](../plan.md) · S04 · AC08
- **Blocked by:** T12
- **Estimate:** 70-90k
- **Skills:** write-skill

## Goal

- The start hook's brevity line adds the diagram trigger in a few words.
- `hooks/test-hooks.ps1` `$brevityLine` stays byte-identical to it.

## Where

- `hooks/session-start.sh:50`
- `hooks/test-hooks.ps1:23`

## Done when

- `pwsh -NoProfile -File hooks/test-hooks.ps1` passes (rerun once if only the 1 s time check fails)
- `claude plugin test .` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit
- **Tokens:** 30k
- **Locations:** 0 outside

## Notes

—
