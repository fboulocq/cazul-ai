# T01 — Create technical-design-conventions

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 60-80k
- **Skills:** write-skill, documentation-conventions

## Goal

- New skill `conventions/technical-design-conventions` with the sections Domain glossary, Technical Design, Architecture, Data model and contracts (with Contract conventions) and Rules and calculations, moved as they are.
- `description` with «Use when», at most 200 characters, no double quotes and no `: `.
- Its 12 assets move with `git mv`: glossary, glossary-example, technical-design, technical-design-example, architecture, architecture-example, data-model, data-model-example, contract-http, contract-message, rules, rules-example.
- Links from the moved assets to diagrams name skill `diagram-conventions`, «Diagrams», as text, not a link into its folder.

## Where

- `conventions/documentation-conventions/SKILL.md:102-110` — Domain glossary, to move
- `conventions/documentation-conventions/SKILL.md:112-123` — Technical Design, to move
- `conventions/documentation-conventions/SKILL.md:143-179` — Architecture, Data model and contracts, Rules and calculations, to move
- `conventions/documentation-conventions/assets/technical-design.md:28,62`, `conventions/documentation-conventions/assets/architecture.md:32` — Diagrams links to rewrite as skill names

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `git ls-files --eol` shows LF for every touched file

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit (hash in the delivery)
- **Tokens:** ~75k
- **Locations:** 2 outside (catalog rows and section removal in `documentation-conventions/SKILL.md`, from T03; `plugin.json` and `docs/skills.md` rows, from T04, required by the validator), 1 extra (`assets/technical-design.md:62` named `documentation-conventions`, «Architecture»)

## Notes

—
