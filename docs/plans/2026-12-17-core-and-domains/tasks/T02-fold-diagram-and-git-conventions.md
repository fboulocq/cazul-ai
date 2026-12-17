# T02 — Fold diagram and git conventions into core skills

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** T01
- **Estimate:** 60-90k
- **Skills:** write-skill

## Goal

- `diagram-conventions` becomes a section of `technical-design-conventions`; `git-conventions` a section of `ground-rules`, each within the 6,000-character cap or with an asset.
- Every skill that names them names the new section.
- Both old skills are deleted (MAJOR).

## Where

- `plugins/core/skills/technical-design-conventions/SKILL.md` — diagrams section
- `plugins/core/skills/ground-rules/SKILL.md` — git section
- every skill naming `diagram-conventions` or `git-conventions`

## Done when

- `grep -rn "diagram-conventions\|git-conventions" plugins/` returns only CHANGELOG-style history
- the kit validator passes

## Implemented

- **Executor:** Claude Code · sonnet (with T03)
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 46k
- **Time:** 4m 54s
- **Locations:** 0 outside, 0 wrong

## Notes

- `technical-design-conventions` is 9.9k characters, over the 6k cap (it was 9.2k before) → backlog, split later.
- Delivered together with T03; tokens split evenly.
