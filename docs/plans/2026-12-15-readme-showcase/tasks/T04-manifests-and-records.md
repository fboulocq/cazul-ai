# T04 — Manifests and records

- **Plan:** [plan.md](../plan.md) · S01 · AC04
- **Blocked by:** T03
- **Estimate:** 60-80k
- **Skills:** changelog-conventions, documentation-conventions

## Goal

- `.claude-plugin/plugin.json`: `description` with the README opening wording; `homepage` `https://github.com/fboulocq/cazul-ai#readme`; searchable `keywords`.
- `.claude-plugin/marketplace.json`: the plugin description matches.
- `CHANGELOG.md` `[Unreleased]`: Added the uninstall guide; Changed the README (both languages), images and manifest metadata. Nothing under released versions.
- `docs/backlog.md`: items for a scripted English demo session or terminal GIF, a GitHub Pages site, and the stale `conventions/documentation-conventions/assets/readme-example.md` (its fix needs the human's yes); bump `Next ID`.

## Where

- `.claude-plugin/plugin.json:4,9-12` — description, keywords; add `homepage`
- `.claude-plugin/marketplace.json:12` — plugin description
- `CHANGELOG.md:9` — `[Unreleased]`
- `docs/backlog.md:4` — `Next ID`, new items

## Done when

- `claude plugin validate --strict .` and `claude plugin validate .` pass
- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `git diff -- CHANGELOG.md` touches only `[Unreleased]`

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `17e5a41`
- **Tokens:** 57k
- **Locations:** 0 outside, 0 wrong

## Notes

—
