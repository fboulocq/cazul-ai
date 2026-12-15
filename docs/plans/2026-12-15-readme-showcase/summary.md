# Summary — README that shows real evidence, and a repo people can find

- **Plan:** [plan.md](plan.md)
- **Closed:** 2026-12-15
- **Type · Risk:** DOCS · Moderate

## What was done

The README (English and es-AR) now opens with what the plugin does, then shows a real criterion with its session run and commit, a real `state.md`, a dated «real plan» box, and Cost, What it touches and Safety before Install. A drawn wordmark header and a 1280×640 social card are rendered from checked-in HTML by `scripts/render-images.ps1`. The uninstall table moved to a guide, and the manifests carry searchable wording, `homepage` and keywords.

## Decisions

| Decision | Why | Source |
|---|---|---|
| A real criterion and run (backlog AC03) and a real `state.md` at the top | A «catch up» capture is in Spanish and leaks local paths | [round 1](interview.md#round-1) · human, 2026-12-15 |
| A dated «real plan, 1.1.0» box with F01, figures and what they exclude | Numbers are a snapshot and must not oversell | [round 2](interview.md#round-2) · human, 2026-12-15 |
| Remove the coast and the icons; short mermaid | They repeated the flow and looked generic | [round 1](interview.md#round-1) · human, 2026-12-15 |
| Cost, What it touches and Safety before Install; uninstall table to a guide | A team cannot approve a trial without them | [round 2](interview.md#round-2) · human, 2026-12-15 |
| Images: direction L, the drawn «Chevron» wordmark and a plan-card social card | The banner crop read as the old banner | [round 4](interview.md#round-4) · human, 2026-12-15 |
| Evidence wording includes «a review of the text» for docs-only changes | Most of the kit's own criteria close on review of text | [round 2](interview.md#round-2) · human, 2026-12-15 |
| One review at the end | One docs-only stage | orchestrator, 2026-12-15 |

## Discarded

| What | Why | Source |
|---|---|---|
| A terminal GIF in this plan | Ages fastest and a real capture leaks private data; to the backlog (BL-03) | [round 2](interview.md#round-2) |
| A wordmark cropped from `banner.png` | Read as the same banner | [round 4](interview.md#round-4) |
| Directions A-K, the «lens with water» mark, «a» variants A and C | Not chosen; A read «d», C read «J» | [round 4](interview.md#round-4) |
| A GitHub Pages site | Would duplicate the README; to the backlog (BL-04) | [round 1](interview.md#round-1) |

## Contract changes

- **T02 Goal:** a banner crop became direction L (drawn wordmark at 1280×220 from `wordmark.html`; `wordmark.svg` dropped) — the human rejected the crop · human, 2026-12-15

## What changed in the model

None.

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| T02 cost 540k against 85-120k: 4 design rounds, 9 assignments | Open visual design is a discovery: `open (discovery) · budget <N>k`, show directions before finalizing | the process |
| Codex's sandbox cannot launch headless Edge | The orchestrator runs render scripts for Codex | a tool |
| Codex caught scope errors in a design (whole-plan figures under one stage, commits implied for the wrong criterion) | A second model checking facts in a visual pays off | the process |
| The review found a «quote» that dropped a link and a figure from another plan | Quoted evidence needs a side-by-side check against the pinned source | the process |

## Accepted limits

- The README figures are a snapshot of `v1.1.0`; nothing checks them against later plans.
- No CI checks README links and anchors; T03 checked them by hand.

## Left for other work

- [backlog](../../backlog.md) BL-03 (demo session or GIF), BL-04 (Pages site), BL-05 (`readme-example.md`, needs the human's yes), BL-06 (upload the social card in GitHub Settings).
- Submitting to the Anthropic directory and to awesome-claude-code (from 2026-12-28), by the human.

## How it went

- **Stages:** 1, 12 assignments (T02 alone took 9)
- **Interview:** 4 rounds, 13 questions
- **Review:** S01 round 1, 0 blockers, 3 suggestions
- **Tests:** link and anchor check, `gh api` on `v1.1.0` paths, `claude plugin validate --strict .`, the render command; no real sessions
- **Orchestrator:** Claude Code · opus
- **Count:** 799k = tasks 722k + review 77k · orchestrator not in it; Codex's own tokens outside the count
- **Estimate vs actual:**

  | Task | Estimate | Actual | Deviation | Locations |
  |---|---|---|---|---|
  | T01 uninstall guide | 50-65k | 49k | -2% | 0 outside, 0 wrong |
  | T02 images | 85-120k | 540k | +350% | 2 outside, 2 wrong |
  | T03 README pair | 90-130k | 76k | -16% | 0 outside, 0 wrong |
  | T04 manifests and records | 60-80k | 57k | -5% | 0 outside, 0 wrong |

  Docs tasks with a clear target landed at or below range; only the open design (T02) broke it, which is a discovery and not a factor to adjust. The researcher's locations held except where the design changed.
