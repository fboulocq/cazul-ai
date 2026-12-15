# T01 — Uninstall guide

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 50-65k
- **Skills:** documentation-conventions

## Goal

- New `docs/guides/uninstall.md` (English) with the README «Uninstall» content: uninstall the plugin, remove the marketplace, and the table of what the kit leaves in each repo and how to remove it.
- A back-link to the README like the other guides.
- `docs/guides/configuration.md` and `docs/guides/troubleshooting.md` link the new guide where they point to the README for installing and uninstalling.
- The README itself is not changed here (T03).

## Where

- `README.md:182-209` — source content (read only)
- `docs/guides/uninstall.md` — new
- `docs/guides/configuration.md:3` — also link the uninstall guide
- `docs/guides/troubleshooting.md:3` — same

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- Every relative link in the three guides resolves

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `764841a`
- **Tokens:** 49k
- **Locations:** 0 outside, 0 wrong

## Notes

—
