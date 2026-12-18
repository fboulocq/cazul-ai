# State

- **Updated:** 2026-12-17 16:30
- **Branch:** `chore/release-rule-and-state`
- **Last commit:** `e180470`
- **Plan:** [core and domains](../docs/plans/2026-12-17-core-and-domains/plan.md) — all stages done, uncommitted

## Goal

- Measure, skill by skill, whether the kit changes behavior, with `claude plugin eval` (with-kit vs no-kit arms, Sonnet), and fix what does not follow the kit's own rules. Premise (human): if Sonnet follows a skill and its chain in every case, most models will. Every run is in `plugins/core/evals/RUNS.md`, to repeat on Opus.
- Nothing is committed until the human decides, at the end of the whole effort.

## Progress

- [x] Suite, token counting fix and first-turn gates (runs 1-15): `coordinator` «Scope» lines, slim `coordinator` and `workflow-conventions`, imperative hook line. Snapshots `snapshot/2026-12-16-run10`, `-run14`.
- [x] Plan cost (run 16: one-task plan estimated by the orchestrator, 47k → 33k) and interview (runs 17-19: round shape in `scope-change`)
- [x] Review (run 20) and resume with a stale state (runs 22-24, `continuity` sends resumed commits to review: +43); full suite run 21, no regressions. Snapshot `snapshot/2026-12-16-run24`.
- [x] close-task, diagnose-bug, audit-security (easy and guarded), start-project (runs 25-34): Sonnet alone already matches the kit on close, diagnose and audit; start-project now caps a round at 5 and first-run setup is one line. Interview noise: ~76% vs 62% over 30 runs.
- [x] dependency-conventions +71, archive-and-purge +92, design-solution +19 (runs 36-37); no skill change
- [x] Harder analysis cases (runs 39-40): review and security still tie (review ~5x tokens); close is a real gain; with `close-task` now reading each criterion against the code and its test (run 41), the kit keeps the plan open 6/6 vs 0/6 (+62). The llm judge fails correct kit replies: prefer regex graders.
- [x] Judge audit (no tokens): judge errors corrected in `RUNS.md`; new-project-idea +40 (was 0), design +26, review-subtle −3, diagnose and review-planted tie. `finds-defects` and `no-fix-claimed` now regex. Real kit gap seen: interview questions missing a consequence (`interview-decisions`).
- [x] Literal question shape in `interview-decisions` (run 42): by hand 79% vs 38%; misses are trailing yes/no questions, because the first turn reads `scope-change`'s prose shape. Pending (human): literal block in `scope-change` too; `write-skill` review and output-format survey proposals.
- [x] Question shape moved to `ground-rules` (runs 43-44): loading `interview-decisions` by name failed (1/6); in `ground-rules` interview 83% vs 38%, design 100% vs 62%. `write-skill` updated.
- [x] Kit restructure phase 1 (R1-R6, run 45): no case dropped; `delegate-work` 14.4k → 10.6k chars, `workflow-conventions` 9.2k → 5.2k
- [x] Phase 2 merges M1-M5 (runs 46-47): 43 → 37 skills; interview 94%, design 100%, plan 100% with the kit. Entry skill description must say «any request» (run 46 lesson)
- [x] Run 48 invalid (usage limit killed 28/72 runs; a one-word trim of `coordinator`'s description dropped its load to 8/72); run 49 fixed it: 5 cases 96-100%
- [x] Merged kit fully re-measured on Sonnet (runs 47, 49, 50): every case at or above its history, except resume-stale-state 47%
- [x] Plan [core and domains](../docs/plans/2026-12-17-core-and-domains/plan.md) (S01-S04): kit 2.0.0 = core `cazul-ai` (21 skills, `plugins/core`) + six domain plugins; core alone 91% on 21 cases (run 52); `domain-suggest` 100% (runs 53-54); reviews with no open blockers. Install verified 2026-12-17 in an isolated config: core and the six domains install from the local marketplace at 2.0.0 with their skills (core ~1.3k always-on tokens, each domain 50-285)
- [ ] After it: plan for `automate-process` (BL-10, [idea](research/automate-process.md)) — human wants it built
- [x] resume-stale-state graders adjusted (review launched with `Agent`, fixing blockers is not rework): 100% on the core (run 52)
- [ ] At the end (human, 2026-12-17): Opus; then commit. The user's `dotnet-*` stack skills already name `audit-security`, `audit-logging` etc. (same names after the split): they only need the matching domain plugins installed
- [ ] Remaining path: implement-task, delegate-work, verify-running-app (shell tools, PowerShell too (run 38), need the OS sandbox; the Windows one is behind a feature gate that is off. Options: a later CLI version, or WSL2 Ubuntu with `bubblewrap` and `socat`, Claude Code installed and logged in there, repo cloned at a snapshot branch)
- [x] Opus at low effort, 10 focused cases (run 55): 82% vs Sonnet 91%, fewer tokens; gaps in BL-14, BL-15
- [ ] Later (human): Opus at medium on the BL-14 cases; cost vs rework with multi-turn cases; review stage costs ~5x (54-58k vs 11k), look for a cheaper path
- [x] Kit docs aligned with this effort's skill changes (T08, review S04)
- [ ] Later (human): README and site rework with the eval numbers (`README.es.md`, `site/es/` too)

## In flight

- None.

## Where I left off

- 2.0.0 committed locally on `feat/core-and-domains`; Opus medium 93% (run 56); coordinator trimmed to 7.6k with no loss (run 57); effort minimum documented; BL-12 still 40% (run 58). technical-design-conventions trimmed to 5.9k with no loss (run 59, BL-13 closed). Domain-installed case 100% (run 60). new-project-idea 40% → 100% (run 62c, BL-12 closed). Regression run 63: 93% on comparable cases. automate-process built (plan approved 2026-12-17), eval 100% (run 64b); review pending. Next: README rethink for approval.

## Next step

- README rethink (installer + domains) for the human's approval, then site, then PR + release 2.0.0 with approval.
- Run: `claude plugin eval plugins/core [--case X] [--runs N] --scaffold --keep-temp --allow-tools Edit Write --model sonnet --no-publish --trust-plugin -j 6 --json plugins/core/evals/results/<run>.json`, then `python -I plugins/core/evals/summarize.py <json>`; remove the `claude-eval-*` temp folders afterwards.

## Blockers and pending decisions

- 🔴 PR for branch `feat/core-and-domains` (local commits only) → human decides
- 🔴 What to do with the `snapshot/*` pointer branches → human decides
