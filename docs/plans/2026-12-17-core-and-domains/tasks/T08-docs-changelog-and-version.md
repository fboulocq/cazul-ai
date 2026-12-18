# T08 — Docs, CHANGELOG and version

- **Plan:** [plan.md](../plan.md) · S04 · AC06
- **Blocked by:** T07
- **Estimate:** 80-120k
- **Skills:** documentation-conventions, changelog-conventions

## Goal

- README, `README.es.md`, `site/es/` and the English site show the core path and the domains with install commands.
- `docs/technical-design/` processes and index match the new skills.
- `CHANGELOG.md` 2.0.0 Breaking: moved source, merged and split skills, how to update; version bumped in every `plugin.json`.
- `.cazul/project.md` paths updated.

## Where

- `README.md`, `README.es.md`, `site/`
- `docs/technical-design/`, `docs/skills.md`
- `CHANGELOG.md`, `plugins/*/.claude-plugin/plugin.json`
- `.cazul/project.md`

## Done when

- the kit validator passes
- both READMEs list the same domains

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 82k
- **Time:** 2m 00s
- **Locations:** 0 outside, 0 wrong

## Notes

- The orchestrator corrected the CHANGELOG validator bullet to match `scripts/check-skills.ps1`.
