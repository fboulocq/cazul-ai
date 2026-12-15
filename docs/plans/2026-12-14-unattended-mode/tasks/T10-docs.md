# T10 — Docs for unattended mode

- **Plan:** [plan.md](../plan.md) · S03 · AC09
- **Blocked by:** T01, T02, T03, T04, T05, T06, T07, T08
- **Estimate:** 55-70k
- **Skills:** documentation-conventions, changelog-conventions

## Goal

- Option row in the configuration guide
- README and README.es.md mention it where the options are listed
- CHANGELOG [Unreleased] Added entry
- Technical Design processes: how unattended runs and where it stops

## Where

- `docs/guides/configuration.md:27` — option row
- `README.md:180`, `README.es.md:180` — options sentence
- `CHANGELOG.md:15` — Unreleased Added
- `docs/technical-design/processes.md:19-29` — «Start or resume a session»: unattended run
- `docs/technical-design/index.md:21-28` — process table, if a row changes

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `d239cce`
- **Tokens:** 62k
- **Locations:** 0 outside, 2 wrong

## Notes

- `configuration.md:27` and `CHANGELOG.md:15` were off by one; `index.md` needed no change.
