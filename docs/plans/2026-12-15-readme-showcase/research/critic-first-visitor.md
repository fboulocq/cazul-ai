# Research — Critique: first-time visitor

- **Plan:** [plan.md](../plan.md)
- **Source:** Claude Code · sonnet · 2026-12-15

## Question

As a skeptical developer who gives the repo 30 seconds: what the README says on the first screen, what makes one leave, which words are jargon, what proof one needs, and whether the accepted direction ([interview](../interview.md#round-1)) convinces.

## Conclusion

The visitor would close the tab: in 40 lines there is no output, no plan, no number; «evidence» is claimed and never shown, and the images are decoration. The accepted direction fixes the main gap (proof) but leaves the first 40 lines as they are and keeps everything static.

Top 5, in order:
1. Proof on the first screen: the backlog plan's AC03 (real session) with its `run.md` row and the task lines `57k / 76-92k`, right under a plain-words tagline.
2. A short English terminal GIF from a scripted session on a throwaway repo (spend ~50k once).
3. Cost in one number (estimate vs actual, and the review overhead); a real blocker only if `review.md` has one; never the ~1M total without context.
4. Remove the coast and the icons; a 5-6 box mermaid in plain words or none; move the Costa Azul and language paragraphs below Install; define six words once (stage, criterion, evidence, roles, risk, memory).
5. Install and «What to tell the agent» right after the proof; the uninstall table into a guide; link PR #2 or files instead of squashed SHAs (404); one «who it is for / not for» line; promote «no network calls or telemetry».

## Evidence

| Claim | Kind | Source |
|---|---|---|
| The pitch («half understands the request…») sits below the banner and badges | Fact | `README.md:5-25` |
| The Costa Azul and language paragraphs are in the first screen | Fact | `README.md:27-29` |
| Install starts on screen 4 | Fact | `README.md:149` |
| «What to tell the agent», the most concrete part, is on screen 4 | Fact | `README.md:138-147` |
| «No network calls or telemetry» is buried in Install | Fact | `README.md:169` |
| Mermaid has 15 nodes with skill names | Fact | `README.md:98-117` |
| The one criterion proven by a real run, with its run row (41 s, 36,425 tokens) | Fact | `docs/plans/2026-12-14-project-backlog/plan.md:52-54`, `run.md:10-12` |
| Task lines show actual / estimate | Fact | `docs/plans/2026-12-14-project-backlog/plan.md:56-58` |
| The backlog plan's total (968-1236k) reads as expensive for a markdown feature | Hypothesis | `docs/plans/2026-12-14-project-backlog/plan.md:96-106` |
| Task SHAs are not on `main`; a click gives 404 | Fact | [tensions](tensions.md) |
| `state.md` «In flight» shows this review's own meta | Fact | `.cazul/state.md` |
| A scripted English session is worth its ~50k cost | Suggested solution | the rows above |

## Not verified

- Only `banner.png`, `coast.png` and `hl-1` were viewed.
- The backlog `review.md` was not opened: whether the review caught a real blocker is unchecked.
- Nothing rendered on GitHub.
