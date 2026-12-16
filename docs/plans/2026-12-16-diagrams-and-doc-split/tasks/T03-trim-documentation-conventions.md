# T03 — Trim documentation-conventions

- **Plan:** [plan.md](../plan.md) · S01 · AC02
- **Blocked by:** T01, T02
- **Estimate:** 60-80k
- **Skills:** write-skill, documentation-conventions

## Goal

- `documentation-conventions` keeps Steps, Markdown basics, Facts/decisions/proposals, Analysis, ADR, Backlog, Tools and Constraints.
- The moved sections are removed; the Steps catalog rows for them name skill `technical-design-conventions` or `diagram-conventions`, without links into their folders.
- The `description` says what remains and names the two skills for the rest, within 200 characters.

## Where

- `conventions/documentation-conventions/SKILL.md:1-36` — description and Steps catalog rows 20-26
- `conventions/documentation-conventions/SKILL.md:102-123, 143-207` — remove the moved sections
- `conventions/documentation-conventions/SKILL.md:209-213` — Tools keeps only what is not about diagrams

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `grep -n "](assets/" conventions/documentation-conventions/SKILL.md` lists only readme, analysis, adr, guide and backlog assets

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit (hash in the delivery)
- **Tokens:** ~15k
- **Locations:** 0 outside, 0 wrong; section removal, catalog rows and Tools trim were already done in T01 and T02 (validator), this commit adds the description and a Diagram catalog row

## Notes

—
