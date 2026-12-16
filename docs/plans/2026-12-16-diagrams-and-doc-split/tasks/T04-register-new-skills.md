# T04 — Register the new skills

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T01, T02
- **Estimate:** 50-65k
- **Skills:** write-skill

## Goal

- `.claude-plugin/plugin.json` `skills` lists both new skills, sorted.
- `docs/skills.md` has a row for each new skill and the `documentation-conventions` row says what it keeps.
- `AGENTS.md` «Kit coherence» names `technical-design-conventions` as the owner of the domain glossary and `diagram-conventions` where diagrams are meant.

## Where

- `.claude-plugin/plugin.json:38` — two new entries
- `docs/skills.md:75` — row text and two new rows
- `AGENTS.md:30,34-35` — owners

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `claude plugin validate .` passes

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** this commit (hash in the delivery)
- **Tokens:** ~20k
- **Locations:** 0 outside, 0 wrong; `plugin.json` entries and new `docs/skills.md` rows already done in T01/T02; `AGENTS.md:34-35` (analysis template, backlog) stay in `documentation-conventions`; also filled T01-T03 commit hashes

## Notes

—
