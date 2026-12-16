# T02 — Create diagram-conventions

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 50-65k
- **Skills:** write-skill, documentation-conventions

## Goal

- New skill `conventions/diagram-conventions` with the «Diagrams» section (format by where it is read, view by the question, rules) and the Mermaid and C4 links from «Tools».
- `assets/diagram-examples.md` moves with `git mv`.
- The «use them without waiting to be asked» paragraph becomes a pointer to skill `ground-rules`, «Brevity» (S04 writes the rule there).
- `description` with «Use when», at most 200 characters, no double quotes and no `: `.

## Where

- `conventions/documentation-conventions/SKILL.md:181-207` — Diagrams, to move
- `conventions/documentation-conventions/SKILL.md:212` — Mermaid and C4 links
- `conventions/documentation-conventions/assets/diagram-examples.md` — to move

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `git ls-files --eol` shows LF for every touched file

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit (hash in the delivery)
- **Tokens:** ~25k
- **Locations:** 2 outside (Diagrams section and Mermaid/C4 Tools line removed from `documentation-conventions/SKILL.md`, from T03; `plugin.json` and `docs/skills.md` rows, from T04, required by the validator), 0 wrong

## Notes

—
