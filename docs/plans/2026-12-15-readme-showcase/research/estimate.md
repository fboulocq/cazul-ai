# Research — Task estimate

- **Plan:** [plan.md](../plan.md)
- **Source:** Claude Code · haiku · 2026-12-15

## Question

Estimate the draft tasks (uninstall guide, images, README pair, manifests and records): locations, checks and worst-case tokens.

## Conclusion

Four tasks, 285-395k; one review at the end, 100-130k. T05 (CHANGELOG and backlog) folds into T04: alone it would cost at least the floor for a few lines. No split: the README pair must be one commit.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| Floor 46k (two closed summaries; no third) | Fact | `docs/plans/2026-12-14-unattended-mode/summary.md`, `docs/plans/2026-12-14-project-backlog/summary.md` |
| Uninstall content to move | Fact | `README.md:182-209` |
| Guides point to the README for install and uninstall | Fact | `docs/guides/configuration.md:3`, `docs/guides/troubleshooting.md:3` |
| Old images are referenced only by the two READMEs | Fact | `README.md:38-92`, `README.es.md:38-92` |
| `plugin.json` has no `homepage`; `repository` at :128 | Fact | `.claude-plugin/plugin.json` |
| `claude plugin validate --strict .` passes today | Fact | command run by the researcher |
| Headless Edge/Chrome can render the images without a repo dependency | Hypothesis | — |

## Estimate

| Task | Estimate | Locations | Checks |
|---|---|---|---|
| T01 Uninstall guide | 50-65k | new `docs/guides/uninstall.md` from `README.md:182-209`; `docs/guides/configuration.md:3`, `troubleshooting.md:3` link it | `check-skills.ps1`; link check |
| T02 Images (Codex) | 85-120k | new `docs/assets/wordmark.png`, `social-preview.png`, their HTML sources, `scripts/render-images.ps1` | script run; view both; 1280×640, < 1 MB |
| T03 README pair | 90-130k | `README.md`, `README.es.md` whole; delete `coast.png`, `hl-*.png` | `check-skills.ps1`; link and anchor check; `git ls-files --eol`; no refs to old images outside `docs/plans/` |
| T04 Manifests and records | 60-80k | `.claude-plugin/plugin.json:4,9-12` (+`homepage`), `.claude-plugin/marketplace.json:12`, `CHANGELOG.md` `[Unreleased]`, `docs/backlog.md` | `claude plugin validate --strict .`; `git diff -- CHANGELOG.md` only `[Unreleased]` |

## Not verified

- Codex's token count is outside the harness.
- Remote `v1.1.0` links not fetched.
