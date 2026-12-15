# Interview — README showcase and discoverability

- **Plan:** [plan.md](plan.md)

## Initial summary

- **Confirmed:** the README reads generic (banner, coast image, stock icons); Google does not find the repo; the human wants to see how it could look before deciding.
- **Assumption:** both READMEs change together; the work goes through a PR; nothing outside the repo (topics, preview, submissions) changes without the human's yes.
- **To decide:** what real artifacts to show, what to remove, the flow diagram, and which discoverability steps to take.
- **Human correction:** no changes

## Round 1

- **Date:** 2026-12-15
- **Assumptions:** both READMEs in one commit with a CHANGELOG `[Unreleased]` entry; the banner stays; links to the guides' anchors (`#install`, `#options`) keep working.
- **Assumptions answer:** accepted

1. **Which real artifact goes at the top of the README?**
   - **Tension:** a real «catch up» is in Spanish and shows your local path and other plugins; the unattended plan's evidence is skill text, not runs ([tensions](research/tensions.md))
   - **Recommendation:** a real excerpt of the backlog plan: one criterion proven by a real session, with its evidence and commit, plus a short real `.cazul/state.md` (English, already in the repo) — it is real, safe and English; no session spent
   - **Answer:** yes
2. **Do the numbers of a plan go in the README?**
   - **Tension:** they go stale with each plan
   - **Recommendation:** one dated box «A real plan, 1.1.0»: estimate vs actual and the blocker the review caught, linking its `summary.md` — it shows the method with proof, and the date makes clear it is a snapshot
   - **Answer:** yes
3. **What happens to the coast image, the five icons and the flow diagram?**
   - **Tension:** the coast repeats the mermaid; the mermaid repeats `docs/skills.md`
   - **Recommendation:** remove the coast and the icons; keep the highlights as text; keep a short mermaid (5-6 boxes) and link `docs/skills.md` for the full one — less decoration, nothing generic
   - **Answer:** yes
4. **Which discoverability steps?**
   - **Tension:** topics, preview and Pages are publishing; Pages would duplicate the README
   - **Recommendation:** in the plan: topics, `homepage` in `plugin.json` and a 1280×640 social preview image (you upload it). Outside the plan, by you: submit to the Anthropic directory now, and to awesome-claude-code from 2026-12-28 (14 days). Pages goes to the backlog — the biggest effect for the least upkeep
   - **Answer:** yes
5. **Does the README say «cazul = Costa Azul» higher up, so «casual» stops being the search?**
   - **Recommendation:** yes: the tagline and the repo description say «cazul-ai (Costa Azul AI)» — it is the one name people mistype
   - **Answer:** yes

- **Goes to the plan:** Q1-Q5 recommendations as decisions; the human also asked for a second opinion from Codex on the proposal and on other kinds of images ([second opinion](research/codex-second-opinion.md)).

## Round 2

- **Date:** 2026-12-15
- **Assumptions:** the opening goes plain-text first (product in one sentence, link row, then the proof), as all three critiques say ([visitor](research/critic-first-visitor.md), [Codex](research/codex-second-opinion.md), [tech lead](research/critic-tech-lead.md)); excerpts pinned to `v1.1.0`, SHAs labeled by role; images in Markdown syntax; the «real plan» box leads with the unattended blocker F01, with 647k vs 892-1,089k, and states what the figures exclude (orchestrator tokens) and that no real unattended run was made.
- **Assumptions answer:** accepted

1. **A recorded terminal GIF?**
   - **Tension:** visitor and tech lead want one (scripted, English, throwaway repo, ~50k); Codex says skip (privacy, ages fastest)
   - **Recommendation:** not in this plan: show the hook's real output and a «what lands in your repo» tree as text instead; the scripted demo session goes to the backlog — the same proof without a recording to maintain
   - **Answer:** yes
2. **Add «Cost», «What it touches» and «Safety» blocks?**
   - **Tension:** the tech lead cannot approve a trial without them; more text pushes Install down
   - **Recommendation:** yes, short, after the proof and before Install; the uninstall table moves to a guide and Install links it — it answers a team's real questions without growing the page
   - **Answer:** yes
3. **Which images?**
   - **Recommendation:** two, rendered from files in the repo with a documented command: a compact wordmark (crop of the current banner) and the 1280×640 social card; no GIF, screenshot, cost chart or loop SVG — nothing generic and nothing that goes stale
   - **Answer:** yes
4. **The evidence wording**
   - **Tension:** the README says each criterion closes with «a test or app run»; most of the kit's own criteria close on review of skill text
   - **Recommendation:** «a test, a run in the app, or for docs-only changes a review of the text — with the commit» — honest about what the shown plans prove
   - **Answer:** yes

- **Goes to the plan:** plain-text opening then proof; excerpts pinned to `v1.1.0`; real-plan box with F01, figures and exclusions; Cost, What it touches and Safety blocks; uninstall table to a guide; two reproducible images; broadened evidence wording; GIF and scripted demo session to the backlog.

## Round 3

- **Date:** 2026-12-15
- **Assumptions:** none

1. **Approve the [prototype](prototype/README.md) as the base of the new README?**
   - **Recommendation:** yes — every figure was checked against `v1.1.0`; the wordmark and the uninstall guide are still to be made
   - **Answer:** «apruebo, si necesitás rediseñar logo, imágenes pedile a codex»

- **Goes to the plan:** the prototype is the approved base; the images (compact wordmark, social card) are made by Codex at the human's request.

## Round 4

- **Date:** 2026-12-15
- **Assumptions:** none

1. **The first images (a crop of the old banner) read as the same banner: redesign?**
   - **Recommendation:** two designers in parallel (Codex and Claude opus), several directions each, all as vector sources in `prototype/images/`
   - **Answer:** «no son lo mismo? puede generar algo mejor codex? y si le pedis a otro modelo...»
2. **Which direction?** Directions A-K were shown; the human liked J (opus: plan card plus the loop) and the geometric «C» of K (Codex)
   - **Recommendation:** J with Codex's accuracy fixes (whole-plan figures labelled, commits labelled by role, whole-plan review) and a drawn wordmark built from that «C»
   - **Answer:** «el de opus + las correcciones pero con ajuste en el logo para darle más "personalidad"»
3. **Wordmark:** option 1 «Chevron» read «cozul-oi»
   - **Recommendation:** fix the «a»; variant B, two-storey
   - **Answer:** «dale, aprobada la B, seguí con T03»

- **Goes to the plan:** direction L (`prototype/images/claude/l-header.html`, `l-social.html`) replaces the banner-crop images; the drawn «Chevron» wordmark with the two-storey «a» is the mark.

