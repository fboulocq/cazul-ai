# Research — Second opinion (Codex)

- **Plan:** [plan.md](../plan.md)
- **Source:** Codex · 2026-12-15 (asked by the human; not in `agent-routing.json`)

## Question

Critique of the accepted direction ([interview](../interview.md#round-1)), other kinds of images, gaps in discoverability, and risks.

## Conclusion

Lead with the product in plain text and put the proof within one scroll; label the evidence precisely (which plan, which SHA, what kind of evidence); use only two images: a compact wordmark and a 1280×640 social card, both rendered from files in the repo. Skip the GIF (privacy, Spanish session, ages fast), the annotated screenshot, the loop SVG and the before/after.

Top 5:
1. Text H1 «cazul-ai (Costa Azul AI)», one plain sentence, a link row (Install · See a real plan · Español), then the criterion.
2. Pin the excerpts to `v1.1.0`; label the SHAs by role; use a release snapshot of `state.md`.
3. «A real plan, 1.1.0» after the excerpts: the review blocker first (conflicting `local`/`branch` could allow an unauthorized push), then 647k actual vs 892-1,089k estimated.
4. The same searchable wording in the GitHub description, README opening, `plugin.json` and `marketplace.json`; focused topics; `homepage` to the README; record search results before and after.
5. Two images only, reproducible, with documented render commands.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| AC03 cites implementation commit `34976f2`; the run records `a1ce75b`; both off `main` | Fact | `docs/plans/2026-12-14-project-backlog/plan.md:52`, `run.md:3` |
| The blocker and the token figures are from the unattended plan, which had no live run | Fact | `docs/plans/2026-12-14-unattended-mode/summary.md:47,55`, `review.md:18` |
| The README «test or app run» wording should also cover review of skill text | Suggested solution | rows above |
| The directory uses the README as the listing description; the checklist asks for Markdown image syntax | Fact | Anthropic pre-submission checklist |
| «Costa Azul AI» gives a better query when Google corrects «cazul» | Hypothesis | — |
| A GIF exposes paths and plugins and ages fastest | Suggested solution | [tensions](tensions.md) |

## Not verified

- The repo's Google indexing status.
