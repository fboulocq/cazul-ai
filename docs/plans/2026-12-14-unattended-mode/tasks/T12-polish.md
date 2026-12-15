# T12 — Polish from the final review

- **Plan:** [plan.md](../plan.md) · S03 · polish
- **Blocked by:** T11
- **Estimate:** 60-80k
- **Skills:** testing-conventions, documentation-conventions

## Goal

- F02: the hook warns only when `state.md` has an `Unattended:` line, so other repos get no noise
- F03: the state template says to keep the human's value and omit the line if absent
- F04: the configuration guide, CHANGELOG and processes end their stop lists with a pointer to the full list

## Where

- `hooks/session-start.sh:68-80`, `hooks/test-hooks.ps1:313-334` — F02 and its scenarios
- `flow/continuity/assets/state-template.md:7` — F03
- `docs/guides/configuration.md:27`, `CHANGELOG.md:16`, `docs/technical-design/processes.md:28` — F04

## Done when

- `pwsh -NoProfile -File hooks/test-hooks.ps1` and `pwsh -NoProfile -File scripts/check-skills.ps1` pass

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `2f01442`
- **Tokens:** 66k
- **Locations:** 0 outside, 0 wrong

## Notes

- No red run: hook and tests changed together. The executor used `sed -i` once on `test-hooks.ps1`; `.gitattributes` normalizes line endings on commit.
