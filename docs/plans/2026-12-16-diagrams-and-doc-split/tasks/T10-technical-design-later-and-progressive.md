# T10 — Technical Design later and progressive

- **Plan:** [plan.md](../plan.md) · S02 · AC06
- **Blocked by:** T01
- **Estimate:** 80-100k
- **Skills:** write-skill, technical-design-conventions, documentation-conventions

## Goal

- The offer accepts «not now»: recorded as `later (BL-NN, YYYY-MM-DD)` with a backlog item when the project keeps one, offered again from that item; «never» stays `declined`.
- In an existing project the Technical Design may start partial: each change adds the sections it touches; «Mandatory» applies to what exists.
- `tests/sessions/design-decline` expected still holds.

## Where

- `conventions/technical-design-conventions/SKILL.md` — «Technical Design» paragraph
- `flow/scope-change/SKILL.md:40` — step 12
- `flow/coordinator/assets/project-template.md:60` — `later` value

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `grep -rn "declined"` shows the same wording in the three files

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** `8a48a65`
- **Tokens:** 25k
- **Locations:** 0 outside; the follow-up in `documentation-conventions` «Backlog» («Enters» and «Who writes» name the deferred Technical Design) was made by the orchestrator in `113d326`

## Notes

—
