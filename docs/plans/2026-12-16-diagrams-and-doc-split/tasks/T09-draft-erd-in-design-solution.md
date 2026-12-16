# T09 — Draft ERD in design-solution

- **Plan:** [plan.md](../plan.md) · S02 · AC05
- **Blocked by:** T08
- **Estimate:** 50-65k
- **Skills:** write-skill

## Goal

- When presenting the data piece, `design-solution` draws a draft ERD in the chat: the touched entities and their direct neighbors, new or changed ones marked as a proposal (for example `Pago["Pago (nuevo)"]`), only if there is a database.
- In an existing project it draws only what the change touches; format by where it is read: skill `diagram-conventions`.

## Where

- `flow/design-solution/SKILL.md:28` — step 3.2

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** this commit
- **Tokens:** 10k
- **Locations:** 0 outside

## Notes

—
