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

- **Executor:** Codex, then Claude Code · opus (design) and sonnet (final)
- **Commit:** `62531a0`
- **Tokens:** 540k
- **Locations:** 2 outside, 2 wrong

## Notes

- Orchestrator adjustments: the Goal above (banner crop, waves) was superseded by the human's round 4 decision: direction L, sources `docs/assets/wordmark.html` (1280×220) and `docs/assets/social-preview.html`; `wordmark.svg` was dropped. Outside `Where`: `docs/assets/wordmark.html` and `prototype/images/` (proposal record); wrong: `wordmark.*` as an SVG and `banner.png` as the source.
- Tokens are the harness `subagent_tokens` of 9 assignments (Codex 4 × ~22k, Claude opus 4, sonnet 1); Codex's own tokens are outside the count.
- Lesson: a visual redesign with an open direction is a discovery: 4 design rounds (A-L) took 540k against 85-120k for a crop. Estimate open visual design as `open (discovery) · budget <N>k` with the human's choice as the stop, and show directions before finalizing.
