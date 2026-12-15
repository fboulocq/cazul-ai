# README that shows real evidence, and a repo people can find

## Status

- **Status:** Closed
- **Type · Risk · Mode:** DOCS · Moderate · One pass
- **Created · Approved · Closed · Updated:** 2026-12-15 · 2026-12-15 — chat · 2026-12-15 · 2026-12-15
- **Origin:** direct request
- **Summary:** [summary.md](summary.md)

## Problem

The README reads generic: a wordmark banner, a decorative coast image and five stock-style icons, and «evidence» is claimed but never shown. A visitor sees no proof in the first screen, a team lead finds no cost, footprint or safety answers, and Google does not find the repo («cazul» gets corrected to «casual»).

**Found while investigating** ([tensions](research/tensions.md), [discoverability](research/discoverability.md), [visitor](research/critic-first-visitor.md), [Codex](research/codex-second-opinion.md), [tech lead](research/critic-tech-lead.md)):

- `README.md:5-31`: banner, badges and two paragraphs before any proof; Install starts at `:149`.
- `README.md:33-92`: the coast and the icons repeat the mermaid and carry no information.
- `docs/plans/2026-12-14-project-backlog/plan.md:52-54` and `run.md`: a criterion proven by a real session.
- `docs/plans/2026-12-14-unattended-mode/review.md:13,26`: a real blocker the review caught (F01).
- Task SHAs are not on `main`: PR #2 was squashed.
- GitHub repo search uses name, description and topics, not the README.

## Solution

- A new `README.md` from the approved [prototype](prototype/README.md): plain-text opening, a real criterion and run, a real `state.md`, a dated «real plan» box, a short flow with a glossary, «What it touches», «Safety» and «Cost»; links pinned to `v1.1.0`.
- `README.es.md` translated in the same commit.
- The uninstall cleanup table moves to `docs/guides/uninstall.md`.
- Two images rendered from files in the repo: a compact wordmark and a 1280×640 social card.
- The same searchable wording in `plugin.json` (with `homepage`) and `marketplace.json`.

## Decisions

- ✅ Show a real criterion proven by a real session (backlog AC03) and a short real `state.md`, not a «catch up» capture — because a capture is in Spanish and exposes local paths and other plugins — human, 2026-12-15 · [round 1](interview.md#round-1)
- ✅ A dated «real plan, 1.1.0» box that leads with blocker F01, then 647k actual vs 892-1,089k estimated, and says what the figures exclude and that no real unattended run was made — because the numbers are a snapshot and must not oversell — human, 2026-12-15 · [round 2](interview.md#round-2)
- ✅ Remove the coast image and the icons; a 6-node mermaid linking `docs/skills.md` — because they repeat the flow and look generic — human, 2026-12-15 · [round 1](interview.md#round-1)
- ✅ «Cost», «What it touches» and «Safety» blocks before Install; the uninstall table to a guide — because a team cannot approve a trial without them — human, 2026-12-15 · [round 2](interview.md#round-2)
- ✅ Only two images, rendered from checked-in sources with a documented command, made by Codex — because nothing generic and nothing that goes stale; Codex at the human's request — human, 2026-12-15 · [round 3](interview.md#round-3)
- ✅ Images follow direction L: the drawn «Chevron» wordmark (geometric «C-», two-storey «a») and a social card with the real plan and the loop, figures scoped to the whole plan — because the banner crop read as the old banner; chosen among directions A-L by Codex and Claude opus — human, 2026-12-15 · [round 4](interview.md#round-4)
- ✅ Evidence wording: «a test, a run in the app, or for docs-only changes a review of the text — with its commit» — because most of the kit's own criteria close on review of text — human, 2026-12-15 · [round 2](interview.md#round-2)
- ✅ No terminal GIF in this plan; a scripted English demo session goes to the backlog — because a GIF ages fastest and a real capture leaks private data — human, 2026-12-15 · [round 2](interview.md#round-2)
- ✅ GitHub description and topics changed by the orchestrator with `gh` (done 2026-12-15); the social card is uploaded by the human in Settings — because they are repo settings outside Git — human, 2026-12-15
- ✅ One review at the end — because the plan has one stage of docs only — orchestrator, 2026-12-15

## Stages

### S01 — A README with real evidence and a findable repo

- **Review:** round 1 · no blockers → [review](review.md#s01--round-1)

- [x] **AC01 — Uninstall guide**
  When someone wants to remove the kit → The system must give, in `docs/guides/uninstall.md`, the commands and the table of what the kit leaves in each repo and how to remove it → And the guides link it.
  Tested in a link check of the guide and both guides, and `scripts/check-skills.ps1` · Evidence: links checked by reading; table identical to the README one (diff); `check-skills.ps1` OK · commit `764841a`

- [x] **AC02 — Reproducible images**
  When the images must be rebuilt → The system must render `docs/assets/wordmark.png` and the 1280×640 `docs/assets/social-preview.png` (under 1 MB) from checked-in sources with one documented command.
  Tested in a run of the render command and a check of sizes and dimensions · Evidence: `pwsh -NoProfile -File scripts/render-images.ps1` exit 0 (1280×220, 20,991 B; 1280×640, 105,959 B); PNGs byte-identical to the approved renders · commit `62531a0`

- [x] **AC03 — README with evidence first, in both languages**
  When a visitor opens the repo → The system must show, in `README.md` and `README.es.md`, the plain-text opening and a real criterion with its run in the first screen, then the «real plan» box, «What it touches», «Safety» and «Cost», with links pinned to `v1.1.0` → And every relative link and anchor resolves, inbound `#install` links still work and no file references the removed images.
  Tested in a link and anchor check of both READMEs, `scripts/check-skills.ps1` and the review of the text · Evidence: throwaway link and anchor check of both READMEs and `docs/guides/*.md`: 0 problems; `v1.1.0` targets exist (`gh api`); `git grep` for `coast.png` and `hl-[1-5]` empty; both READMEs LF; `check-skills.ps1` OK · commit `f1af737`

- [x] **AC04 — Searchable manifests and records**
  When the plugin is listed or searched → The system must carry the README's opening wording in `plugin.json` (with `homepage`) and `marketplace.json` → And `CHANGELOG.md` has the `[Unreleased]` entry and `docs/backlog.md` holds the demo session, Pages site and stale README example items.
  Tested in `claude plugin validate --strict .` and reading the diff · Evidence: `claude plugin validate --strict .` and `claude plugin validate .` passed; `check-skills.ps1` OK; CHANGELOG diff only under `[Unreleased]`; backlog BL-03 to BL-06 · commit `17e5a41`

- [x] [T01 — Uninstall guide](tasks/T01-uninstall-guide.md) · 49k / 50-65k
- [x] [T02 — Images](tasks/T02-images.md) · 540k / 85-120k
- [x] [T03 — README pair](tasks/T03-readme-pair.md) · 76k / 90-130k
- [x] [T04 — Manifests and records](tasks/T04-manifests-and-records.md) · 57k / 60-80k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 285-395k |
| Reviews | 100-130k |
| Orchestrator and runs | 40-60k |
| Reserve | 40-60k |
| Total | 465-645k |

Floor 46k from the two closed summaries ([estimate](research/estimate.md)). Codex's tokens for T02 are outside the harness count.

## Risks

- **Numbers go stale:** the box is dated and pinned to `v1.1.0`.
- **Anchors break silently:** nothing in CI checks README links; T03 runs a link and anchor check by hand.

## Out of scope

- A terminal GIF or scripted demo session, a GitHub Pages site, and updating `readme-example.md` in `documentation-conventions` (another skill) — to the backlog in T04.
- Submitting to the Anthropic directory and to awesome-claude-code — the human does it (the list accepts repos 14 days after the first commit, from 2026-12-28).
