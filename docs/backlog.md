<!-- Labels in English; the text of each item in the `Docs language` (skill `ground-rules`, «Language»). One line per item: `- BL-01 — <what> — <why it was left / risk> — origin: <link> — YYYY-MM-DD`. Take the ID from `Next ID` and raise it; never reuse one. Delete an item when it is done or dropped. An audit finding links the analysis path, not only its ID. Rules: skill `documentation-conventions`, «Backlog». -->
# Backlog

Next ID: BL-07

- BL-01 — Record each task's executor run time (harness `duration_ms`) in `Implemented`, add it up per stage and give the real run total in `summary.md`; only run time counts, not the orchestrator's wall clock, which can span days — for later analysis of plan duration — origin: [project backlog plan](plans/2026-12-14-project-backlog/plan.md) — 2026-12-14
- BL-02 — Run the real `language-dual`, `language-english` and `language-spanish` sessions to confirm the coordinator records the `Backlog` line — their expected text changed in T09 and only the offline runner tests were run; each costs ~50k of quota — origin: [project backlog plan](plans/2026-12-14-project-backlog/review.md#s03--round-1) — 2026-12-14
- BL-03 — Record a scripted English demo session or terminal GIF and add it to the README — the README shows a real plan quote but no moving demo — origin: [readme showcase plan](plans/2026-12-15-readme-showcase/plan.md) — 2026-12-15
- BL-04 — Publish a GitHub Pages site for the kit — out of scope of the README showcase — origin: [readme showcase plan](plans/2026-12-15-readme-showcase/plan.md) — 2026-12-15
- BL-05 — Fix `conventions/documentation-conventions/assets/readme-example.md`, which still uses `banner.png` and the old README layout — its fix needs the human's yes — origin: [readme showcase plan](plans/2026-12-15-readme-showcase/plan.md) — 2026-12-15
- BL-06 — Upload `docs/assets/social-preview.png` as the GitHub social preview image in the repo settings (UI only, the human must do it) — origin: [readme showcase plan](plans/2026-12-15-readme-showcase/plan.md) — 2026-12-15
