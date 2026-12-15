# T02 — Images

- **Plan:** [plan.md](../plan.md) · S01 · AC02
- **Blocked by:** —
- **Estimate:** 85-120k
- **Skills:** documentation-conventions, dependency-conventions

## Goal

- `docs/assets/wordmark.png`: a compact wordmark (the two blue waves and «cazul-ai»), much shorter than the 1280×400 banner; a crop of `docs/assets/banner.png` or a redesign in the same style.
- `docs/assets/social-preview.png`: 1280×640, under 1 MB, with the mark and an evergreen line such as «Engineering workflows for Claude Code»; no version number.
- Both rendered from checked-in sources (SVG or HTML) by one documented command, e.g. `scripts/render-images.ps1`, with headless Edge or Chrome; no new repo dependency (if none is available, stop and ask).
- The command checks dimensions and size.
- Do not delete `coast.png` or `hl-*.png` (T03).
- Executor: Codex, at the human's request.

## Where

- `docs/assets/banner.png` — source mark (read only)
- `docs/assets/wordmark.*`, `docs/assets/social-preview.*` — new sources and PNGs
- `scripts/render-images.ps1` — new, with usage in its header

## Done when

- The command runs and produces both PNGs; dimensions and size are checked
- Both images look right when opened

## Implemented

—

## Notes

—
