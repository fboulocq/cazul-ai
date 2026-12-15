# T01 — Backlog rule and template

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 76-92k
- **Skills:** write-skill, documentation-conventions

## Goal

- A «Backlog» section in `documentation-conventions`: file `docs/backlog.md`, offered once (refusal `no backlog (declined YYYY-MM-DD)`), content in `Docs language` and labels in English.
- The file opens with `Next ID: BL-NN`; one line per item `- BL-01 — <what> — <why it was left / risk> — origin: <link> — YYYY-MM-DD`; IDs never reused; done or dropped items deleted.
- What enters (out of scope worth doing, declined Suggestions, accepted deferred risks linked to their decision, baseline controls left for later) and what never does (blockers, missing mandatory controls, unconfirmed hypotheses); audit findings linked with the analysis path.
- Who writes (close-task) and who reads (coordinator, scope-change), named, not redefined.
- Template `assets/backlog.md`; a row in the docs catalog; the `BL-NN` owner in the `AGENTS.md` vocabulary.

## Where

- `conventions/documentation-conventions/SKILL.md:15-29` — catalog row for `docs/backlog.md`
- `conventions/documentation-conventions/SKILL.md:~111` — new «Backlog» section after «Technical Design»
- `conventions/documentation-conventions/assets/backlog.md` — new template
- `AGENTS.md:30-41` — vocabulary line: backlog items `BL-01`, skill `documentation-conventions`

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- The section states every decision above and links the template

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `4e4cfeb`
- **Tokens:** 57k
- **Locations:** 0 outside, 0 wrong (section at :125 and row at :26, inside the expected areas)

## Notes

- Orchestrator adjustments: template `Next ID` set to `BL-02`, since the template shows a sample `BL-01` item.
- The research ref `documentation-conventions/SKILL.md:59` was wrong; the refusal wording mirrors «Technical Design» (:113) and `project-template.md:59`.
