# State

- **Updated:** 2026-12-18
- **Branch:** `feat/core-and-domains` (local commits only, nothing pushed)
- **Last commit:** see git log
- **Plan:** [core and domains](../docs/plans/2026-12-17-core-and-domains/plan.md) — all stages done; [automate-process](../docs/plans/2026-12-17-automate-process/plan.md) — built, review round 1 done, AC02 and summary open

## Goal

- Ship kit 2.0.0: core + six domain plugins + the optional stack plugin `cazul-ai-dotnet`, measured with `claude plugin eval` on Sonnet (every run in `plugins/core/evals/RUNS.md`; tokens, never dollars).

## Progress

- [x] Core and domains split, re-measured (runs 52-64); with/without baseline on 8 cases (run 65)
- [x] README and site rework (approved 2026-12-18), animated domain cards
- [x] `cazul-ai-dotnet`: 10 skills translated from the human's personal skills (originals untouched); `write-skill` stack rule; `coordinator` offers a stack plugin once; eval cases `dotnet-suggest`, `dotnet-installed`
- [x] Run 66 (+b-d): in line with run 63; dotnet-installed 100%, dotnet-suggest offer 3/6 (BL-18)
- [x] Option `start_mode` (auto/manual) and install scopes in README; run 67: manual 92-100%, auto in line with 66
- [ ] PR to main + tag `v2.0.0` + GitHub Release, each with the human's approval

## In flight

- None (run 66 runs as a local background script).

## Next step

- Record run 66, commit, then ask the human for push + PR, tag and release.
- Run: `claude plugin eval plugins/core [--case X] [--runs N] --ablation none --scaffold --keep-temp --allow-tools Edit Write --model sonnet --no-publish --trust-plugin -j 6 --json plugins/core/evals/results/<run>.json`, then `python -I plugins/core/evals/summarize.py <json>`; domain cases on a build from `plugins/core/evals/with-domain.sh <domain> plugins/.eval-<domain>`; remove `claude-eval-*` temp folders afterwards.

## Blockers and pending decisions

- 🔴 PR for branch `feat/core-and-domains`, tag and release 2.0.0 → human decides
- 🔴 What to do with the `snapshot/*` pointer branches → human decides

## Where I left off

- 2.0.0 with `cazul-ai-dotnet` committed locally; validator 49 skills OK; run 66 in progress. Backlog open: BL-07, 08, 09, 11, 16, 17.
