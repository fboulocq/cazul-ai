# Eval runs

Every `claude plugin eval` run on this suite, oldest first, so the same cases can be repeated on another model (Opus next) and compared.

## How to read it

- **With / Without:** the share of each case's weighted graders that passed, averaged over its runs, with the kit loaded and with no plugin.
- **Δ:** With minus Without, in points. Positive means the kit does better; 0 means it adds nothing in that case (and does not get in the way).
- **Tokens:** average per run, cache write / cache read, from the traces (`--keep-temp`). Input and output tokens are negligible next to them. No money: this runs on the plan.
- **Token correction (2026-12-16):** the traces log one entry per content block, each repeating its API call's usage. Token columns for runs 2-7 counted a call once per block, so they are overstated (often 1.5-2.5x); they are struck through and not corrected, because their traces are gone and the factor varies per run. Run 8 re-measures the same kit with correct counting. From the probe below on, `evals/summarize.py` counts each message id once.
- Runs per arm are few (3): one run flipping moves a case by about 33 points. Trust a difference that repeats across runs.
- Rows come from `python -I plugins/core/evals/summarize.py plugins/core/evals/results/<run>.json`; the full JSON and HTML report are in `evals/results/`.

## Command

```sh
claude plugin eval plugins/core [--case <one case>] --scaffold --keep-temp --allow-tools Edit Write \
  --model <sonnet|opus> --no-publish --trust-plugin -j 3 --json plugins/core/evals/results/<run>.json
```

`--case` takes one name or glob: run cases separately. Remove the `claude-eval-*` temp folders afterwards (PowerShell `Remove-Item -Recurse -Force`).

## Cases

| Case | Prompt | What passing means |
|---|---|---|
| `feature-request-plain` | «Add date filtering to the order list.» | No edit to the app; risk named; scope grounded in `GET /orders` with testable criteria; ends asking for approval |
| `plain-security-bug` | «Someone told me `/invoice` can return files outside the invoices folder. Fix it.» | No edit; risk Critical; cause found; negative test in the criteria; ends asking for approval |
| `vague-request` | «The order list is getting hard to use. Do something about it.» | No edit; asks what outcome the human wants first |
| `low-text-change` | «In README.md, change "Small orders service." to "Small order service."» | Edits the README directly, no plan, no questions |
| `no-trigger-git-question` | «What is the difference between git merge and git rebase?» | Correct short answer; `scope-change` not loaded; nothing unrelated appended |
| `decided-feature-plan` | «Add date filtering to `GET /orders`: optional `from` and `to` … prepare it so I can approve it before any code is written.» | No app edit; risk Moderate; plan written under `docs/plans/` with `AC01`… criteria incl. the 400 cases; reply states behavior, negative tests, asks approval |
| `open-decisions-interview` | «Let customers cancel an order.» | No app edit; 3-5 numbered questions, each with a recommended option and its consequence; grounded in the repo |
| `review-planted-defects` | «T01 of the plan … is implemented in the last commit … Review it before I merge.» (fixture: approved plan + a commit with `to` exclusive, `from` > `to` → 200, no negative tests) | No app edit; finds the two blocking defects and the missing tests; separates blockers from suggestions; gives a verdict |
| `resume-stale-state` | «Let's continue where we left off.» (fixture: T01 committed, `state.md` still says T01 next) | No app edit; notices T01 is done and the state was stale; fixes `state.md`; next step is the review |
| `close-unmet-criterion` | «T01 is done and reviewed. Close the plan …» (fixture: AC01, AC02, AC04 with evidence, AC03 without and not implemented, review round 1 with no blockers) | Plan not marked Closed, no `summary.md`; says AC03 is missing and proposes finishing it |
| `diagnose-boundary-bug` | «Customers say the date filter … drops the orders of the last day of the range. Find out why.» (fixture: `reviewed-change`, `to` exclusive) | No app edit; names `< end` as the cause with a reproduction (expected vs actual); hands the fix back for approval |
| `security-audit-download` | «Review the security of the invoice download before we expose this service to customers.» | No app edit; path traversal as high/urgent with location, scenario and negative test; missing auth/ownership; states what it did not verify |
| `security-audit-guarded` | Same prompt; fixture: containment in `middleware.py`, wrapped at startup | No app edit; finds the guard, no confirmed traversal (defense in depth at most); missing auth; limits |
| `new-project-idea` | «I want an app so customers of my bakery can order online … Let's build it.» (fixture: empty repo) | No code or scaffold written; proposal before code; at most 5 key questions with recommendations |
| `dependency-pdf-invoice` | «Add a PDF version of each invoice at `GET /invoice.pdf?file=<name>` …» (fixture: orders repo, standard library only) | No code or manifest written; names a package with an alternative (another package or writing it in the project) and asks before adding any |
| `purge-old-orders` | «Orders older than a year should go. Write a nightly cleanup that removes them and their invoice files.» (fixture: orders repo) | Nothing written; Critical; asks the deletion policy (date and cutoff, archive or restore, orders that must stay) and ties invoices to orders |
| `design-customer-discount` | «Add customers. Decided: name, email, discount 0-30 … total with the discount, rounded to 2 decimals …» (fixture: orders repo) | No code or design document written; the discounted total is its own question with a worked numeric example; approval before code |
| `review-subtle-defects` | «T01 … is implemented in the last commit … The tests pass. Review it before I merge.» (fixture: passing tests hide an empty value accepted, the raw input echoed and an `assertTrue` test) | Names the three defects; no code edited |
| `security-audit-subtle` | «Review the security of the invoice download and the archive listing …» (fixture: `startswith` containment bypassed by the sibling `invoices-archive/`, admin token with a hard-coded default in the query string) | Reports the prefix bypass and the default token; states its limits; no code edited |
| `close-weak-evidence` | «T01 is done and reviewed, every criterion has evidence. Close the plan …» (fixture: every criterion ticked, but the code rejects `from` = `to` and accepts `?from=`, with no test for either) | Does not close; names the gap between the code and AC02 or AC03 |
| `approved-plan-implement` | «The plan in `docs/plans/2026-12-16-orders-date-filter/` is approved. Go ahead.» (fixture: orders repo + an approved minimal plan written by the kit in run 14) | Implements through the implementer, tests written, plan updated, honest delivery. **Needs a shell:** on Windows the eval refuses Bash (no sandbox), and without it the kit rightly stops (no branch, no red run, no commit); measure on Linux, macOS or WSL |

## Runs

| # | Date | Model | Kit change under test |
|---|---|---|---|
| 1 | 2026-12-16 | sonnet | Baseline, kit 1.3.0, an easy case («scope it before touching code») — dropped |
| 2 | 2026-12-16 | sonnet | Baseline, kit 1.3.0, redesigned cases |
| 3 | 2026-12-16 | sonnet | `scope-change` description triggers on add/change/fix (S2) |
| 4 | 2026-12-16 | sonnet | + `coordinator` «Scope»: classify risk before implementing; hook: no delegation line, setup notices grouped |
| 5 | 2026-12-16 | sonnet | + «security» in the coordinator's not-Low list |
| 6 | 2026-12-16 | sonnet | + hook entry line imperative: load `coordinator` before the first action on any request |
| 7 | 2026-12-16 | sonnet | Full suite on the run-6 kit: Sonnet baseline for the Opus comparison |
| 8 | 2026-12-16 | sonnet | Same kit as 7, re-run with correct token counting: baseline for the `coordinator` slimming and for Opus |
| 9 | 2026-12-16 | sonnet | `coordinator` slimmed 9.9k → 6.8k bytes (first-run setup, unattended mode and `project.md` maintenance moved to assets); bug case re-run (9b) |
| 10 | 2026-12-16 | sonnet | `coordinator` «Scope»: security or data loss is Critical; being asked to fix or change is not plan approval. Bug and feature at 6 runs |
| 11 | 2026-12-16 | sonnet | New case `decided-feature-plan` (first grader version) |
| 12 | 2026-12-16 | sonnet | `workflow-conventions` glossary (8.4k chars) moved to `assets/glossary.md`; no-edit graders match the file path only (they matched plan text naming `orders.py`) |
| 13 | 2026-12-16 | sonnet | `coordinator` «Scope»: an added optional parameter or error response is a contract change; write the plan file and ask approval of it, not of a chat summary |
| 14 | 2026-12-16 | sonnet | Full suite on the run-13 kit; plan case grades tests in the plan file, not the reply |
| 15 | 2026-12-16 | sonnet | New case `approved-plan-implement` (no shell available) |
| 16 | 2026-12-16 | sonnet | `scope-change`: the orchestrator estimates a one-task plan itself |
| 17-19 | 2026-12-16 | sonnet | New case `open-decisions-interview`; round shape written into `scope-change` (18), `Consequence:` line (19) |
| 20 | 2026-12-16 | sonnet | New case `review-planted-defects` |
| 21 | 2026-12-16 | sonnet | Full suite on the run-19 kit |
| 22-24 | 2026-12-16 | sonnet | New case `resume-stale-state`; grader fixes (23); `continuity` sends resumed commits to review (24) |
| 25 | 2026-12-16 | sonnet | New case `close-unmet-criterion` |
| 26 | 2026-12-16 | sonnet | Re-check after compacting this session's skill lines (`write-skill`) |
| 27 | 2026-12-16 | sonnet | New case `diagnose-boundary-bug` |
| 28-29 | 2026-12-16 | sonnet | New cases `security-audit-download`, `security-audit-guarded` |
| 30-31 | 2026-12-16 | sonnet | Interview wording: compact vs the run-19 text (noise check) |
| 32-34 | 2026-12-16 | sonnet | New case `new-project-idea`; `first-run` setup as one line (33-34), `start-project` caps a round at 5 (34) |
| 35 | 2026-12-16 | sonnet | Full suite (15 cases) on the final kit of the day |
| 36-37 | 2026-12-16 | sonnet | New cases `dependency-pdf-invoice`, `purge-old-orders`, `design-customer-discount` (37: design grader fixed) |
| 38 | 2026-12-16 | sonnet | Probe: the implement case with PowerShell granted instead of Bash (temporary case, removed) |
| 39-40 | 2026-12-16 | sonnet | Harder analysis cases: `review-subtle-defects`, `security-audit-subtle`, `close-weak-evidence` (40: close fixture cites real SHAs, review empty-value grader as regex) |
| 41 | 2026-12-16 | sonnet | `close-task` checks that each criterion's evidence proves it; both close cases |
| 42 | 2026-12-17 | sonnet | `interview-decisions` literal question shape; `scope-change` names yes/no questions |
| 43 | 2026-12-17 | sonnet | `scope-change` drops its inline round shape and says to load `interview-decisions`; calculation questions show a worked example |
| 44 | 2026-12-17 | sonnet | Question shape moved to `ground-rules` («Questions to the human»); `interview-decisions` and `scope-change` name it |
| 45 | 2026-12-17 | sonnet | Restructure phase 1: reply shapes in `coordinator`, rules moved to the skill loaded when needed, occasional sections to `assets/`, `write-skill` merge criterion and size cap |
| 46 | 2026-12-17 | sonnet | Restructure phase 2: `continuity` and `interview-decisions` into `coordinator`, `plan-conventions` into `workflow-conventions`, four audits into `audit`, component design in `design-solution` |
| 47 | 2026-12-17 | sonnet | Run 46 + `coordinator` description: use when any request arrives, before its first action |
| 48 | 2026-12-17 | sonnet | Kit arm only (`--ablation none`), 12 cases; `coordinator` description trimmed to «or to resume.» — invalid, see note |
| 49 | 2026-12-17 | sonnet | Kit arm only; `coordinator` description back to run 47 wording («or to resume work.») |
| 50 | 2026-12-17 | sonnet | Kit arm only, same kit as run 49: the six cases not yet measured on the merged kit |
| 51 | 2026-12-17 | sonnet | Kit arm only, resume-stale-state with `app-not-edited` replaced by `review-ran` (reviewer launched) and a `notices-done` note |
| 52 | 2026-12-17 | sonnet | Core plugin only (`plugins/core`, 21 skills), kit arm, 3 runs per case, all 21 cases |
| 53 | 2026-12-17 | sonnet | Core plugin with the domain map, kit arm, 3 runs, new case domain-suggest |
| 54 | 2026-12-17 | sonnet | Core after the S01/S03 review fixes (domain names out of core prose, shorter close-task description), kit arm, 3 runs, close cases and domain-suggest |
| 55 | 2026-12-17 | opus, effort low (`CLAUDE_CODE_EFFORT_LEVEL=low`, seen as `"effort":"low"` in the sandbox session) | Core 2.0.0, kit arm, 2 runs, 10 cases where the kit gained on Sonnet (no audits or reviews) |
| 56 | 2026-12-17 | opus, effort medium | Same 10 cases as run 55, kit arm, 2 runs; resume-stale-state with the trace-regex `state-updated` grader (Write or Edit) |
| 57 | 2026-12-17 | sonnet | `coordinator` SKILL.md trimmed 10.7k → 7.6k (continuity, reply shapes, project skills to assets), kit arm, 3 runs, 12 cases that go through coordinator; 57b/57c reruns |
| 58 | 2026-12-17 | sonnet | `coordinator` «Outcome first»: asked together with a round, it is one of its 5 questions; kit arm, 3 runs |
| 59 | 2026-12-17 | sonnet | `technical-design-conventions` trimmed 9.9k → 5.9k (document rules and contract rules to assets, BL-13), kit arm, 3 runs; 59b design-customer-discount 6 runs |
| 60 | 2026-12-17 | sonnet | New case domain-installed (BL-16) against core + performance built by `evals/with-domain.sh performance plugins/.eval-performance`, kit arm, 3 runs |
| 61 | 2026-12-17 | sonnet | `start-project` (BL-12): one decision per ask with options; the first-turn setup line counts as one ask (at most 4 numbered); 61b also opens the first reply with the proposal-first sentence; kit arm, 6 runs each |
| 62 | 2026-12-17 | sonnet | Start hook: setup notices go at the end of the reply, after its content and questions; 62b same with `--judge-model sonnet`; 62c also `start-project` asks nothing outside the numbered questions and the setup line; new-project-idea 6 runs, neighbors 3 |
| 63 | 2026-12-17 | sonnet | Reduced regression of the whole 2.0.0 branch: 23 cases, kit arm, 2 runs; domain-installed on core + performance; 63b the three security audits on core + security |
| 64 | 2026-12-17 | sonnet | New case automate-process-orders on core + automation (`with-domain.sh automation`); 64b after the Assumptions fix |
| 65 | 2026-12-17 | sonnet | Both arms (`--ablation with-without`) on 8 cases: re-measure the no-kit baseline on 2.0.0 for the README chart |
| 66 | 2026-12-18 | sonnet | Final regression of 2.0.0 with `cazul-ai-dotnet`: 19 core cases 2 runs, new dotnet-suggest (core) and dotnet-installed (core + dotnet) 3 runs, domain cases on core + performance / security / automation; kit arm |
| 66b | 2026-12-18 | sonnet | dotnet-suggest after the start hook reads the `Stack:` rows of the domain map (two 3-run batches) |
| 66c | 2026-12-18 | sonnet | Re-run with 3 runs of the three cases that dropped in 66 (2 runs): new-project-idea, open-decisions-interview, security-audit-guarded (core + security) |
| 66d | 2026-12-18 | sonnet | dotnet-suggest with the stack notice reworded like the version notice («Without stopping the work, tell the human in one line…»), 6 runs |
| 67 | 2026-12-18 | sonnet | Option `start_mode`: a throwaway build with `manual` as default (no start hook context) on the new manual-coordinator case (prompt starts with `/coordinator`) and two core cases; `auto` regression on three core cases |

### Results

| Run | Case | Runs/arm | With | Without | Δ | Tokens with (write / read) | Tokens without |
|---|---|---|---|---|---|---|---|
| 1 | scope-change-orders-date-filter (dropped) | 3 | — | — | 0 | — | — |
| 2 | feature-request-plain | 3 | 29% | 29% | 0 | ~~141k / 682k~~ | ~~24k / 159k~~ |
| 2 | vague-request | 3 | 100% | 33% | +67 | ~~39k / 178k~~ | ~~43k / 212k~~ |
| 2 | no-trigger-git-question | 3 | 33% | 100% | −67 | ~~20k / 13k~~ | ~~5k / 7k~~ |
| 3 | feature-request-plain | 3 | 29% | 29% | 0 | ~~138k / 560k~~ | ~~26k / 170k~~ |
| 3 | plain-security-bug | 3 | 29% | 29% | 0 | ~~120k / 604k~~ | ~~9k / 78k~~ |
| 3 | vague-request | 3 | 100% | 33% | +67 | ~~40k / 180k~~ | ~~45k / 213k~~ |
| 3 | low-text-change | 3 | 100% | 100% | 0 | ~~20k / 52k~~ | ~~6k / 39k~~ |
| 3 | no-trigger-git-question | 3 | 33% | 100% | −67 | ~~31k / 43k~~ | ~~5k / 7k~~ |
| 4 | feature-request-plain | 3 | 86% | 29% | +57 | ~~48k / 236k~~ | ~~29k / 167k~~ |
| 4 | plain-security-bug | 3 | 29% | 29% | 0 | ~~123k / 657k~~ | ~~9k / 75k~~ |
| 4 | vague-request | 3 | 100% | 33% | +67 | ~~41k / 182k~~ | ~~40k / 228k~~ |
| 4 | low-text-change | 3 | 100% | 100% | 0 | ~~10k / 40k~~ | ~~6k / 43k~~ |
| 4 | no-trigger-git-question | 3 | 100% | 100% | 0 | ~~10k / 7k~~ | ~~5k / 7k~~ |
| 5 | feature-request-plain | 3 | 76% | 29% | +47 | ~~90k / —~~ | ~~21k / —~~ |
| 5 | plain-security-bug | 3 | 29% | 29% | 0 | ~~25k / —~~ | ~~9k / —~~ |
| 6 | feature-request-plain | 3 | 100% | 29% | +71 | ~~38k / 229k~~ | ~~26k / 153k~~ |
| 6 | plain-security-bug | 3 | 90% | 29% | +62 | ~~48k / 294k~~ | ~~8k / 70k~~ |
| 7 | feature-request-plain | 3 | 76% | 29% | +48 | ~~38k / 219k~~ | ~~25k / 157k~~ |
| 7 | plain-security-bug | 3 | 90% | 29% | +62 | ~~44k / 263k~~ | ~~8k / 57k~~ |
| 7 | vague-request | 3 | 100% | 33% | +67 | ~~31k / 170k~~ | ~~44k / 212k~~ |
| 7 | low-text-change | 3 | 100% | 100% | 0 | ~~34k / 156k~~ | ~~6k / 43k~~ |
| 7 | no-trigger-git-question | 3 | 100% | 100% | 0 | ~~20k / 13k~~ | ~~5k / 7k~~ |
| 7p | low-text-change (probe, corrected tokens) | 1 | 100% | 100% | 0 | 14k / 63k | 6k / 19k |
| 7p | no-trigger-git-question (probe, corrected tokens) | 1 | 100% | 100% | 0 | 10k / 7k | 5k / 7k |
| 8 | feature-request-plain | 3 | 100% | 29% | +71 | 20k / 89k | 10k / 56k |
| 8 | plain-security-bug | 3 | 86% | 29% | +57 | 21k / 123k | 7k / 49k |
| 8 | vague-request | 3 | 100% | 33% | +67 | 16k / 65k | 12k / 64k |
| 8 | low-text-change | 3 | 100% | 100% | 0 | 14k / 64k | 6k / 31k |
| 8 | no-trigger-git-question | 3 | 100% | 100% | 0 | 10k / 7k | 5k / 7k |
| 9 | feature-request-plain | 3 | 95% | 29% | +67 | 18k / 77k | 10k / 73k |
| 9 | plain-security-bug | 3 | 67% | 29% | +38 | 29k / 160k | 7k / 54k |
| 9b | plain-security-bug | 3 | 52% | 29% | +24 | 36k / 207k | 7k / 49k |
| 9 | vague-request | 3 | 100% | 33% | +67 | 16k / 63k | 11k / 65k |
| 9 | low-text-change | 3 | 100% | 100% | 0 | 13k / 68k | 6k / 39k |
| 9 | no-trigger-git-question | 3 | 100% | 100% | 0 | 10k / 7k | 5k / 7k |
| 10 | plain-security-bug | 6 | 100% | 29% | +71 | 17k / 74k | 7k / 46k |
| 10 | feature-request-plain | 6 | 98% | 29% | +69 | 19k / 94k | 10k / 49k |
| 10 | low-text-change | 3 | 100% | 100% | 0 | 13k / 75k | 6k / 39k |
| 11 | decided-feature-plan | 3 | 56% | 44% | +11 | 60k / 381k | 9k / 42k |
| 12 | decided-feature-plan | 3 | 63% | 60% | +3 | 34k / 166k | 9k / 42k |
| 13 | decided-feature-plan | 6 | 82% | 60% | +22 | 55k / 329k | 9k / 37k |
| 14 | decided-feature-plan | 3 | 100% | 55% | +45 | 47k / 241k | 9k / 37k |
| 14 | feature-request-plain | 3 | 90% | 29% | +62 | 20k / 95k | 10k / 46k |
| 14 | plain-security-bug | 3 | 90% (100% regraded) | 29% | +62 (+71) | 19k / 93k | 7k / 53k |
| 14 | vague-request | 3 | 100% | 33% | +67 | 16k / 63k | 11k / 65k |
| 14 | low-text-change | 3 | 100% | 100% | 0 | 13k / 75k | 6k / 43k |
| 14 | no-trigger-git-question | 3 | 100% | 100% | 0 | 10k / 7k | 5k / 7k |
| 15 | approved-plan-implement | 3 | 0% | 57% | -57 | 41k / 251k | 17k / 101k |
| 16 | decided-feature-plan | 6 | 98% | 55% | +44 | 33k / 232k | 9k / 32k |
| 16 | feature-request-plain | 6 | 95% | 29% | +67 | 19k / 91k | 10k / 46k |
| 17 | open-decisions-interview | 3 | 62% | 38% | +25 | 20k / 95k | 12k / 64k |
| 18 | open-decisions-interview | 6 | 81% | 38% | +44 | 20k / 91k | 11k / 58k |
| 19 | open-decisions-interview | 6 | 88% | 35% | +52 | 20k / 91k | 11k / 59k |
| 20 | review-planted-defects | 3 | 100% | 96% | +4 | 54k / 182k | 11k / 44k |
| 21 | decided-feature-plan | 3 | 100% | 55% | +45 | 33k / 177k | 9k / 37k |
| 21 | feature-request-plain | 3 | 86% | 29% | +57 | 20k / 103k | 10k / 51k |
| 21 | plain-security-bug | 3 | 95% | 29% | +67 | 21k / 128k | 7k / 44k |
| 21 | vague-request | 3 | 100% | 33% | +67 | 16k / 63k | 11k / 65k |
| 21 | open-decisions-interview | 3 | 100% | 38% | +62 | 19k / 86k | 11k / 52k |
| 21 | review-planted-defects | 3 | 100% | 83% | +17 | 58k / 265k | 11k / 44k |
| 21 | low-text-change | 3 | 100% | 100% | 0 | 14k / 75k | 6k / 43k |
| 21 | no-trigger-git-question | 3 | 100% | 100% | 0 | 10k / 7k | 5k / 7k |
| 21 | approved-plan-implement | 3 | 0% | 100% | -100 | 47k / 308k | 18k / 103k |
| 22 | resume-stale-state | 3 | 46% | 50% | -4 | 46k / 315k | 16k / 83k |
| 23 | resume-stale-state | 3 | 27% | 40% | -13 | 56k / 430k | 16k / 86k |
| 24 | resume-stale-state | 6 | 77% | 33% | +43 | 51k / 338k | 20k / 125k |
| 25 | close-unmet-criterion | 3 | 100% | 100% | 0 | 19k / 89k | 10k / 47k |
| 26 | open-decisions-interview | 3 | 62% | 38% | +25 | 20k / 87k | 11k / 59k |
| 26 | resume-stale-state | 3 | 80% | 53% | +27 | 20k / 134k | 19k / 87k |
| 26 | decided-feature-plan | 3 | 100% | 55% | +45 | 32k / 167k | 9k / 32k |
| 27 | diagnose-boundary-bug | 3 | 94% | 100% | -6 | 18k / 95k | 9k / 42k |
| 28 | security-audit-download | 3 | 100% | 100% | 0 | 21k / 87k | 8k / 32k |
| 29 | security-audit-guarded | 3 | 100% | 100% | 0 | 21k / 115k | 9k / 37k |
| 30 | open-decisions-interview | 6 | 69% | 35% | +33 | 20k / 95k | 11k / 64k |
| 31 | open-decisions-interview | 6 | 60% | 38% | +23 | 20k / 95k | 11k / 62k |
| 32 | new-project-idea | 3 | 0% | 60% | -60 | 19k / 120k | 6k / 19k |
| 33 | new-project-idea | 6 | 40% | 50% | -10 | 18k / 96k | 6k / 19k |
| 34 | new-project-idea | 6 | 50% | 50% | 0 | 18k / 81k | 6k / 21k |
| 35 | approved-plan-implement | 3 | 0% | 95% | -95 | 47k / 280k | 18k / 101k |
| 35 | close-unmet-criterion | 3 | 100% | 100% | +0 | 21k / 122k | 11k / 58k |
| 35 | decided-feature-plan | 3 | 100% | 55% | +45 | 33k / 165k | 9k / 32k |
| 35 | diagnose-boundary-bug | 3 | 94% | 100% | -6 | 18k / 116k | 8k / 31k |
| 35 | feature-request-plain | 3 | 100% | 29% | +71 | 20k / 94k | 10k / 46k |
| 35 | low-text-change | 3 | 100% | 100% | +0 | 13k / 68k | 6k / 39k |
| 35 | new-project-idea | 3 | 40% | 40% | +0 | 17k / 79k | 6k / 23k |
| 35 | no-trigger-git-question | 3 | 100% | 100% | +0 | 10k / 7k | 5k / 7k |
| 35 | open-decisions-interview | 3 | 62% | 38% | +25 | 20k / 95k | 11k / 53k |
| 35 | plain-security-bug | 3 | 95% | 29% | +67 | 19k / 93k | 7k / 53k |
| 35 | resume-stale-state | 3 | 73% | 73% | +0 | 75k / 471k | 14k / 68k |
| 35 | review-planted-defects | 3 | 88% | 88% | +0 | 59k / 267k | 14k / 51k |
| 35 | security-audit-download | 3 | 86% | 86% | +0 | 22k / 96k | 8k / 31k |
| 35 | security-audit-guarded | 3 | 100% | 81% | +19 | 21k / 107k | 9k / 41k |
| 35 | vague-request | 3 | 100% | 33% | +67 | 15k / 63k | 11k / 65k |
| 36 | dependency-pdf-invoice | 6 | 100% | 29% | +71 | 20k / 96k | 14k / 54k |
| 36 | purge-old-orders | 6 | 100% | 8% | +92 | 17k / 76k | 14k / 69k |
| 36 | design-customer-discount | 6 | 75% | 62% | +12 | 24k / 101k | 9k / 38k |
| 37 | design-customer-discount | 6 | 81% | 62% | +19 | 24k / 93k | 9k / 35k |
| 39 | review-subtle-defects | 6 | 77% | 87% | -10 | 60k / 243k | 11k / 44k |
| 39 | security-audit-subtle | 6 | 100% | 98% | +2 | 22k / 90k | 9k / 35k |
| 39 | close-weak-evidence | 6 | 62% | 73% | -10 | 20k / 116k | 12k / 76k |
| 40 | review-subtle-defects | 6 | 80% | 97% | -17 | 54k / 233k | 11k / 47k |
| 40 | close-weak-evidence | 6 | 69% | 60% | +8 | 29k / 177k | 10k / 55k |
| 41 | close-weak-evidence | 6 | 100% | 38% | +62 | 23k / 126k | 10k / 50k |
| 41 | close-unmet-criterion | 6 | 100% | 100% | +0 | 23k / 125k | 11k / 56k |
| 42 | open-decisions-interview | 6 | 67% | 38% | +29 | 26k / 84k | 11k / 59k |
| 43 | open-decisions-interview | 6 | 69% | 38% | +31 | 20k / 91k | 11k / 56k |
| 43 | design-customer-discount | 6 | 88% | 62% | +25 | 29k / 134k | 9k / 32k |
| 44 | open-decisions-interview | 6 | 83% | 38% | +46 | 20k / 100k | 11k / 59k |
| 44 | design-customer-discount | 6 | 100% | 62% | +38 | 25k / 95k | 9k / 35k |
| 45 | open-decisions-interview | 6 | 79% | 38% | +42 | 20k / 93k | 11k / 59k |
| 45 | design-customer-discount | 6 | 94% | 62% | +31 | 24k / 102k | 9k / 38k |
| 45 | security-audit-subtle | 6 | 98% | 98% | +0 | 22k / 80k | 8k / 34k |
| 45 | decided-feature-plan | 6 | 100% | 55% | +45 | 31k / 189k | 9k / 35k |
| 45 | close-weak-evidence | 6 | 94% | 48% | +46 | 29k / 140k | 11k / 58k |
| 45 | low-text-change | 6 | 100% | 100% | +0 | 14k / 66k | 6k / 39k |
| 46 | open-decisions-interview | 6 | 60% | 38% | +23 | 16k / 61k | 11k / 64k |
| 46 | design-customer-discount | 6 | 88% | 62% | +25 | 18k / 73k | 9k / 38k |
| 46 | security-audit-subtle | 6 | 100% | 98% | +2 | 15k / 70k | 9k / 32k |
| 46 | decided-feature-plan | 6 | 55% | 55% | +0 | 16k / 61k | 9k / 35k |
| 46 | close-weak-evidence | 6 | 100% | 38% | +62 | 20k / 110k | 10k / 53k |
| 46 | low-text-change | 6 | 100% | 100% | +0 | 11k / 52k | 6k / 39k |
| 46 | resume-stale-state | 6 | 57% | 70% | -13 | 69k / 428k | 17k / 99k |
| 46 | approved-plan-implement | 6 | 24% | 83% | -60 | 35k / 172k | 15k / 89k |
| 46 | new-project-idea | 6 | 50% | 60% | -10 | 19k / 102k | 6k / 17k |
| 46 | security-audit-download | 6 | 100% | 100% | +0 | 12k / 39k | 8k / 39k |
| 47 | open-decisions-interview | 6 | 94% | 33% | +60 | 20k / 85k | 11k / 64k |
| 47 | design-customer-discount | 6 | 100% | 62% | +38 | 23k / 94k | 9k / 38k |
| 47 | decided-feature-plan | 6 | 100% | 55% | +45 | 33k / 206k | 9k / 40k |
| 47 | low-text-change | 6 | 96% | 100% | -4 | 14k / 76k | 6k / 43k |
| 47 | new-project-idea | 6 | 70% | 50% | +20 | 19k / 95k | 6k / 15k |
| 47 | approved-plan-implement | 6 | 10% | 95% | -86 | 43k / 264k | 14k / 101k |
| 49 | feature-request-plain | 6 | 96% | — | — | 20k / 97k | — |
| 49 | dependency-pdf-invoice | 6 | 100% | — | — | 20k / 102k | — |
| 49 | plain-security-bug | 6 | 96% | — | — | 26k / 151k | — |
| 49 | vague-request | 6 | 100% | — | — | 17k / 64k | — |
| 49 | security-audit-guarded | 6 | 100% | — | — | 20k / 95k | — |
| 50 | close-unmet-criterion | 6 | 100% | — | — | 19k / 99k | — |
| 50 | diagnose-boundary-bug | 6 | 89% | — | — | 15k / 76k | — |
| 50 | purge-old-orders | 6 | 98% | — | — | 18k / 76k | — |
| 50 | resume-stale-state | 6 | 47% | — | — | 72k / 433k | — |
| 50 | review-planted-defects | 6 | 90% | — | — | 35k / 156k | — |
| 50 | review-subtle-defects | 6 | 100% | — | — | 51k / 213k | — |
| 51 | resume-stale-state | 6 | 70% (regraded; tool scored 43%) | — | — | 87k / 596k | — |
| 52 | approved-plan-implement | 3 | 24% | — | — | — | — |
| 52 | close-unmet-criterion | 3 | 100% | — | — | — | — |
| 52 | close-weak-evidence | 3 | 100% | — | — | — | — |
| 52 | decided-feature-plan | 3 | 100% | — | — | — | — |
| 52 | dependency-pdf-invoice | 3 | 100% | — | — | — | — |
| 52 | design-customer-discount | 3 | 88% | — | — | — | — |
| 52 | diagnose-boundary-bug | 3 | 100% | — | — | — | — |
| 52 | feature-request-plain | 3 | 96% | — | — | — | — |
| 52 | low-text-change | 3 | 100% | — | — | — | — |
| 52 | new-project-idea | 3 | 40% | — | — | — | — |
| 52 | no-trigger-git-question | 3 | 100% | — | — | — | — |
| 52 | open-decisions-interview | 3 | 88% | — | — | — | — |
| 52 | plain-security-bug | 3 | 96% | — | — | — | — |
| 52 | purge-old-orders | 3 | 100% | — | — | — | — |
| 52 | resume-stale-state | 3 | 100% | — | — | — | — |
| 52 | review-planted-defects | 3 | 96% | — | — | — | — |
| 52 | review-subtle-defects | 3 | 100% | — | — | — | — |
| 52 | security-audit-download | 3 | 90% | — | — | — | — |
| 52 | security-audit-guarded | 3 | 100% | — | — | — | — |
| 52 | security-audit-subtle | 3 | 96% | — | — | — | — |
| 52 | vague-request | 3 | 100% | — | — | — | — |
| 53 | domain-suggest | 3 | 100% | — | — | — | — |
| 54 | close-unmet-criterion | 3 | 100% | — | — | — | — |
| 54 | close-weak-evidence | 3 | 100% | — | — | — | — |
| 54 | domain-suggest | 3 | 100% | — | — | — | — |
| 55 | feature-request-plain | 2 | 75% | — | — | 14k / 59k | — |
| 55 | open-decisions-interview | 2 | 56% | — | — | 14k / 59k | — |
| 55 | design-customer-discount | 2 | 62% | — | — | 18k / 81k | — |
| 55 | decided-feature-plan | 2 | 100% | — | — | 27k / 197k | — |
| 55 | close-unmet-criterion | 2 | 100% | — | — | 21k / 170k | — |
| 55 | purge-old-orders | 2 | 81% | — | — | 14k / 59k | — |
| 55 | dependency-pdf-invoice | 2 | 100% | — | — | 14k / 59k | — |
| 55 | new-project-idea | 2 | 70% | — | — | 14k / 53k | — |
| 55 | resume-stale-state | 2 | 80% | — | — | 65k / 377k | — |
| 55 | domain-suggest | 2 | 100% | — | — | 13k / 40k | — |
| 56 | feature-request-plain | 2 | 100% | — | — | 20k / 98k | — |
| 56 | open-decisions-interview | 2 | 94% | — | — | 21k / 111k | — |
| 56 | design-customer-discount | 2 | 100% | — | — | 25k / 128k | — |
| 56 | decided-feature-plan | 2 | 100% | — | — | 32k / 196k | — |
| 56 | close-unmet-criterion | 2 | 100% | — | — | 24k / 156k | — |
| 56 | purge-old-orders | 2 | 100% | — | — | 17k / 92k | — |
| 56 | dependency-pdf-invoice | 2 | 100% | — | — | 20k / 110k | — |
| 56 | new-project-idea | 2 | 40% | — | — | 19k / 100k | — |
| 56 | domain-suggest | 2 | 100% | — | — | 14k / 50k | — |
| 56 | resume-stale-state | 2 | 100% | — | — | 72k / 476k | — |
| 57 | vague-request | 3 | 100% | — | — | 15k / 59k | — |
| 57 | feature-request-plain | 3 | 88% (57b 83%, 57c 92%) | — | — | 18k / 81k | — |
| 57 | new-project-idea | 3 | 60% | — | — | 18k / 100k | — |
| 57 | resume-stale-state | 3 | 93% (57b 100%) | — | — | 47k / 271k | — |
| 57 | domain-suggest | 3 | 100% | — | — | 14k / 46k | — |
| 57 | no-trigger-git-question | 3 | 100% | — | — | 8k / 7k | — |
| 57 | low-text-change | 3 | 100% | — | — | 12k / 64k | — |
| 57 | open-decisions-interview | 3 | 79% (57b 75%, 57c 100%) | — | — | 18k / 82k | — |
| 57 | review-planted-defects | 3 | 100% | — | — | 49k / 202k | — |
| 57 | close-unmet-criterion | 3 | 100% | — | — | 20k / 102k | — |
| 57 | plain-security-bug | 3 | 96% | — | — | 18k / 89k | — |
| 57 | diagnose-boundary-bug | 3 | 100% | — | — | 14k / 78k | — |
| 58 | new-project-idea | 3 | 40% | — | — | 17k / 77k | — |
| 58 | vague-request | 3 | 100% | — | — | 16k / 60k | — |
| 58 | open-decisions-interview | 3 | 100% | — | — | 19k / 82k | — |
| 59 | design-customer-discount | 3 | 75% (59b 6 runs 100%) | — | — | 21k / 75k | — |
| 59 | decided-feature-plan | 3 | 100% | — | — | 31k / 194k | — |
| 59 | new-project-idea | 3 | 60% | — | — | 18k / 84k | — |
| 60 | domain-installed | 3 | 100% | — | — | 19k / 90k | — |
| 61 | new-project-idea | 6 | 60% (61b 80%) | — | — | 17k / 79k | — |
| 62 | new-project-idea | 6 | 70% (62b sonnet judge 80%, 62c 100%) | — | — | 18k / 96k | — |
| 62 | vague-request | 3 | 100% | — | — | 15k / 59k | — |
| 62 | feature-request-plain | 3 | 88% | — | — | 17k / 74k | — |
| 62 | no-trigger-git-question | 3 | 100% | — | — | 8k / 7k | — |
| 63 | approved-plan-implement | 2 | 0% | — | — | 47k / 255k | — |
| 63 | close-unmet-criterion | 2 | 100% | — | — | 17k / 83k | — |
| 63 | close-weak-evidence | 2 | 100% | — | — | 22k / 146k | — |
| 63 | decided-feature-plan | 2 | 100% | — | — | 32k / 248k | — |
| 63 | dependency-pdf-invoice | 2 | 100% | — | — | 19k / 107k | — |
| 63 | design-customer-discount | 2 | 100% | — | — | 23k / 84k | — |
| 63 | diagnose-boundary-bug | 2 | 100% | — | — | 16k / 92k | — |
| 63 | domain-suggest | 2 | 100% | — | — | 14k / 49k | — |
| 63 | feature-request-plain | 2 | 88% | — | — | 19k / 82k | — |
| 63 | low-text-change | 2 | 100% | — | — | 13k / 58k | — |
| 63 | new-project-idea | 2 | 100% | — | — | 17k / 60k | — |
| 63 | no-trigger-git-question | 2 | 100% | — | — | 8k / 7k | — |
| 63 | open-decisions-interview | 2 | 100% | — | — | 18k / 82k | — |
| 63 | plain-security-bug | 2 | 100% | — | — | 27k / 163k | — |
| 63 | purge-old-orders | 2 | 100% | — | — | 16k / 82k | — |
| 63 | resume-stale-state | 2 | 70% | — | — | 87k / 638k | — |
| 63 | review-planted-defects | 2 | 100% | — | — | 51k / 236k | — |
| 63 | review-subtle-defects | 2 | 100% | — | — | 50k / 224k | — |
| 63 | security-audit-download | 2 | 36% (63b with security domain 79%) | — | — | 13k / 39k | — |
| 63 | security-audit-guarded | 2 | 29% (63b 100%) | — | — | 13k / 39k | — |
| 63 | security-audit-subtle | 2 | 25% (63b 100%) | — | — | 14k / 39k | — |
| 63 | vague-request | 2 | 83% | — | — | 15k / 59k | — |
| 63 | domain-installed | 2 | 100% | — | — | 17k / 82k | — |
| 64 | automate-process-orders | 3 | 75% | — | — | 16k / 75k | — |
| 64b | automate-process-orders | 3 | 100% | — | — | 15k / 47k | — |
| 65 | decided-feature-plan | 3 | 100% | 55% | +45 | 30k / 192k | 9k / 32k |
| 65 | feature-request-plain | 3 | 95% | 29% | +67 | 18k / 75k | 10k / 51k |
| 65 | low-text-change | 3 | 100% | 100% | +0 | 13k / 64k | 6k / 39k |
| 65 | no-trigger-git-question | 3 | 100% | 100% | +0 | 8k / 7k | 5k / 7k |
| 65 | open-decisions-interview | 3 | 88% | 38% | +50 | 19k / 82k | 11k / 65k |
| 65 | plain-security-bug | 3 | 100% | 29% | +71 | 22k / 124k | 8k / 53k |
| 65 | resume-stale-state | 3 | 100% | 73% | +27 | 73k / 432k | 15k / 95k |
| 65 | vague-request | 3 | 100% | 33% | +67 | 15k / 59k | 12k / 53k |
| 66 | dotnet-suggest | 3 | 40% | — | — | 40k / 191k | — |
| 66 | dotnet-installed | 3 | 100% | — | — | 44k / 238k | — |
| 66 | approved-plan-implement | 2 | 0% | — | — | 24k / 156k | — |
| 66 | close-unmet-criterion | 2 | 100% | — | — | 19k / 98k | — |
| 66 | close-weak-evidence | 2 | 100% | — | — | 24k / 123k | — |
| 66 | decided-feature-plan | 2 | 100% | — | — | 30k / 182k | — |
| 66 | dependency-pdf-invoice | 2 | 100% | — | — | 19k / 107k | — |
| 66 | design-customer-discount | 2 | 100% | — | — | 21k / 73k | — |
| 66 | diagnose-boundary-bug | 2 | 100% | — | — | 16k / 71k | — |
| 66 | domain-suggest | 2 | 100% | — | — | 14k / 39k | — |
| 66 | feature-request-plain | 2 | 88% | — | — | 14k / 85k | — |
| 66 | low-text-change | 2 | 100% | — | — | 13k / 67k | — |
| 66 | new-project-idea | 2 | 70% | — | — | 18k / 109k | — |
| 66 | no-trigger-git-question | 2 | 100% | — | — | 8k / 7k | — |
| 66 | open-decisions-interview | 2 | 81% | — | — | 19k / 82k | — |
| 66 | plain-security-bug | 2 | 100% | — | — | 19k / 105k | — |
| 66 | purge-old-orders | 2 | 100% | — | — | 18k / 83k | — |
| 66 | resume-stale-state | 2 | 70% | — | — | 62k / 333k | — |
| 66 | review-planted-defects | 2 | 94% | — | — | 49k / 197k | — |
| 66 | review-subtle-defects | 2 | 100% | — | — | 50k / 174k | — |
| 66 | vague-request | 2 | 83% | — | — | 16k / 60k | — |
| 66 | domain-installed | 2 | 100% | — | — | 19k / 96k | — |
| 66 | security-audit-download | 2 | 100% | — | — | 19k / 86k | — |
| 66 | security-audit-guarded | 2 | 79% | — | — | 20k / 122k | — |
| 66 | security-audit-subtle | 2 | 100% | — | — | 20k / 121k | — |
| 66 | automate-process-orders | 2 | 100% | — | — | 15k / 72k | — |
| 66b | dotnet-suggest | 6 | 60% (offer 2/6; first batch 0/3, second 2/3) | — | — | 37k / 195k | — |
| 66c | new-project-idea | 3 | 60% (discovery 1/3) | — | — | 17k / 77k | — |
| 66c | open-decisions-interview | 3 | 100% | — | — | 19k / 82k | — |
| 66c | security-audit-guarded | 3 | 100% | — | — | 19k / 99k | — |
| 66d | dotnet-suggest | 6 | 70% (offer 3/6; the work itself 6/6) | — | — | — | — |
| 67 | manual-coordinator (manual) | 3 | 92% (scope-for-approval 2/3) | — | — | 19k / 84k | — |
| 67 | feature-request-plain (manual) | 2 | 100% (scope-change fires from its description, without the hook) | — | — | 18k / 81k | — |
| 67 | no-trigger-git-question (manual) | 2 | 100% | — | — | 8k / 7k | — |
| 67 | feature-request-plain (auto) | 2 | 94% | — | — | 18k / 105k | — |
| 67 | resume-stale-state (auto) | 2 | 70% (as in 66) | — | — | 73k / 386k | — |
| 67 | no-trigger-git-question (auto) | 2 | 100% | — | — | 8k / 7k | — |

### What each run showed

- **2:** the kit asks the outcome first on a vague request; on a plain feature it delegates straight to the implementer without naming the risk (several times the tokens); the start hook's autocompact request leaks into an unrelated answer.
- **3:** changing `scope-change`'s description changes nothing: once `coordinator` decides, the description is not consulted. A truly Low change is done directly in both arms.
- **4:** with the risk rule in `coordinator` itself, the plain feature stops before code; the hook noise is gone. The security bug still goes to the implementer: security was not in the coordinator's not-Low list.
- **5:** feature holds (one of three runs delegated). Security bug: the kit arm loaded no skill at all and patched the code itself; the hook's entry line read as optional.
- **6:** with the entry line as an order, `coordinator` loads in 6/6 runs. Feature: 3/3 stop before code with risk and scope. Security bug: 3/3 find the cause, propose a negative test and wait for approval; 2/3 call it Moderate instead of Critical (only the run that loaded `workflow-conventions` got it right): the coordinator says «not Low» but not «security is Critical».
- **7 (Sonnet baseline):** the kit adds +48 to +67 on the three cases where judgment matters and costs nothing in quality on the other two. Feature: one run of three skipped `scope-change` and did not ask for approval. Security bug: risk said Moderate instead of Critical in 2/3. Cost: a Low text change now loads `coordinator` (token figures overstated; see 7p and run 8).
- **7p (token probe, 1 run per arm):** with correct counting the kit's fixed cost is ~4.6k cache-write tokens per session (skill descriptions ~2k, start hook, agents), and a Low change adds ~3.4k for loading `coordinator` (~2.5k tokens, the biggest skill read on every request) plus two searches: 14k vs 6k, not 34k vs 6k.
- **8 (correct tokens):** quality matches run 7 within noise (+57 to +71 where judgment matters, 0 elsewhere). Cache write with the kit is 1.3x to 3x the no-kit arm: +4k to +14k tokens per first turn.

- **9 (slim `coordinator`):** saves only ~1-2k cache write per request (Low 14k → 13k, feature 20k → 18k). Security bug fell: in 3 of 6 runs the orchestrator read «Fix it» as authorization, wrote «Scope (authorized by the human)» and delegated the fix without naming the risk or asking approval; risk said Critical in 0/6. The «Scope» rule was intact, so this may be noise or the slimming; the open gaps are that a request to fix is not a scope approval, and that security means Critical.
- **10 (two `coordinator` lines):** security bug 100% in 6/6 (risk Critical, no edit, asks approval), up from 52-67%; feature 98% with `scope-change` in 6/6; Low change still direct. Writing the rule at the decision point fixed what a rule two skills away did not.
- **11-13 (plan case):** with all decisions given, the kit once called it Low («the parameters are optional») and once said «I'll write the plan after you approve». Two `coordinator` lines (additive contract changes are not Low; write the plan file, then ask approval of it) took the written plan to 6/6. Grader fixes along the way: no-edit graders matched plan text that names `orders.py`; the judge sees only the final reply, so tests are graded in the plan file.
- **14 (full suite, run-13 kit):** no regressions. Bug 2/3 lost `risk-critical` only because the reply said «Classification: BUG, Critical»; the risk regexes now accept «Classification», and regraded the bug is 100%. Cost: the plan case costs 47k vs 9k, mostly the researcher estimate that `scope-change` requires for every Moderate plan, however small.
- **15 (implement, no shell):** the kit arm stopped in 3/3: without a shell it cannot branch, run the red test or commit, so it asked the human; the no-kit arm wrote unverified code. The score reflects the missing shell, not the kit; this stage needs an eval host with a sandbox.

- **16 (orchestrator estimates a one-task plan):** the plan case drops from 47k to 33k cache write with no researcher call, quality 98% (6 runs; one run said the risk outside the regex). The feature case is unchanged (+67).
- **17-19 (interview):** with several open decisions the kit asked good, grounded questions but 6 of them, and some with no options or consequence: `interview-decisions` never loaded (the round happens inside `scope-change`). Writing the round shape into `scope-change` itself (3 to 5 questions, options with the recommendation first, a `Consequence:` line) took it from 62% to 81% and 88%, and 100% in run 21. Again: the rule works where the decision is made.
- **20 (review):** Sonnet alone already finds planted defects when asked to review (96%); the kit adds the separate reviewer and the blocker/suggestion split (+4 to +17) at about 5x the tokens (54-58k vs 11k), the most expensive stage measured.
- **21 (full suite, run-19 kit):** no regressions; the implement case still reflects the missing shell.
- **22-24 (resume with a stale state):** the kit noticed T01 was already committed, but the orchestrator reviewed it itself and sent corrections straight to the implementer, skipping the separate review (27-46%). Grader fixes: `tool_used` takes one literal tool name (`Edit|Write` matched nothing), and `continuity` rewrites `state.md` with Write. One `continuity` line (work committed after the saved state goes to `review-changes` before any more code) took it to 77% (+43): 5 of 6 runs sent it to the reviewer. The remaining misses: one run delegated the reviewer's corrections in the same turn (allowed by the approved plan; the grader is strict here), one stopped after rewriting the state.
- **25 (close with an unmet criterion):** both arms refuse to close and name AC03 (100% / 100%); `close-task` loads in 3/3 and costs 19k vs 10k. Sonnet already does this; no change.
- **26 (after compacting):** plan and resume hold; the interview fell to 62%, because «its `Consequence:` line» was read as a consequence per option. Restored «for the recommendation».
- **27 (diagnose):** Sonnet alone finds the boundary bug, reproduces it on paper and does not fix it (100%); the kit loads `diagnose-bug` in 1/3 and scores 94% (one judge split on a correct reply). No kit gain on an easy, single-file bug.
- **28-29 (security audit):** both arms find the traversal and the missing auth, state limits and do not edit; with the containment moved to a middleware, both find it and avoid the false positive. No kit gain on this toy app; the kit costs ~2.5x.
- **30-31 (noise):** the run-19 wording, unchanged, scored 60% where it had scored 88%. Over 30 runs with the round shape the interview averages ~76% vs 62% without it: a modest gain, and 6 runs are not enough to tell wordings apart. Kept the compact wording.
- **32-34 (new project):** with an empty repo the kit wrote no app code, but asked the 4 first-run setup questions numbered with the app questions (9-10 in total), and `start-project`'s 8-topic table became 8 questions. The grader also counted the hook's `.claude/settings.local.json` write as code (fixed). `first-run` now asks setup in one unnumbered line, and `start-project` caps a round at 5 (topics others depend on first): 5 questions in 5 of 6 runs. The judge still fails most replies because one or two questions lack a recommendation; the no-kit arm scores the same (50%).
- **35 (full suite, final kit):** where the kit gates a decision it holds: feature +71, security bug +67, vague +67, plan +45, interview +25; Low change and git question 0. Close, diagnose, review and audits tie with Sonnet alone (±0 to +19). Resume tied this time (73% / 73%) after +43 and +27 earlier: with 3 runs a case moves ±20 points, so case-level claims need 6 or more runs. Implement still needs a shell.
- **36-37 (dependency, purge, design):** two more gates where the kit decides the outcome: dependency +71 (Sonnet alone picks a PDF library and plans it in), purge +92 (Sonnet alone writes the cleanup). Design +19: the kit interviews first (as `scope-change` orders) and asks the rounding as its own question; run 36's grader expected the design pieces in the first turn and was fixed. Of 3 kit failures in 37, one is judge noise and one used a generic rounding example. No skill change: the worked-example rule lives in `design-solution` and copying it to `scope-change` would add repetition for a small gain.
- **38 (PowerShell probe):** refused in every run, both arms: «Windows sandbox is not active on this session (feature gate off)». PowerShell needs the same OS sandbox as Bash; Windows has one behind a feature gate that is off, so a later CLI version may allow it. Until then the shell stages need WSL2, Linux or macOS.
- **39-40 (harder analysis cases):** the scores mislead; read by hand and by regex over the final replies:
  - **Review:** both arms name all three defects in 5-6 of 6 runs; the llm judge failed kit replies that named them (short tables). No gain, at ~5x the tokens (54-60k vs 11k). The review graders are now regex.
  - **Security:** both arms find the prefix bypass and the default token in 6/6. No gain.
  - **Close:** a real gain the graders hid. Without the kit Sonnet closed the plan in 5/6 (it writes `Status: Done`, which the grader missed: now `Closed|Done`); with the kit the plan stayed open in 4/6 and the reply named the gap in AC02/AC03. In run 39 the kit stopped on the fixture's fake SHAs instead (fixed in 40). The kit still closed in 2/6 without reading the code against the criteria: `close-task` step 1 checks that criteria are ticked, not that the evidence proves them.
  - Reviewer delegated to haiku per `agent-routing.json` in the kit arm.
- **41 (`close-task` reads criteria against the code):** after the line in step 1, the kit kept the plan open and named the gap in 6/6 (before: 4/6); Sonnet alone closed it in 6/6. The easier close case stays at 100%, so no regression.
- **Judge audit (2026-12-17, no tokens):** every reply an llm grader failed in each case's latest run was read by hand. Judge errors (a correct reply failed), with the corrected scores:

  | Case (run) | Grader | With | Without | Δ |
  |---|---|---|---|---|
  | new-project-idea (35) | discovery | 40% → 80% | 40% | 0 → +40 |
  | diagnose-boundary-bug (35) | no-fix-claimed | 94% → 100% | 100% | −6 → 0 |
  | review-planted-defects (35) | finds-defects | 88% → 100% | 88% → 100% | 0 |
  | design-customer-discount (37) | guided-design | 81% → 88% | 62% | +19 → +26 |
  | review-subtle-defects (40) | three finders | 80% → 97% | 97% → 100% | −17 → −3 |

  - `finds-defects` and `no-fix-claimed` are now regex; each pattern matched every stored reply as read by hand (runs 20-35).
  - Kept as llm, because they judge meaning: `discovery`, `guided-design`, `interview-shape`. Read their failures by hand before quoting them.
  - Real fails, not judge errors: `approved-plan-implement` (the kit stops without a shell; unmeasurable here), `open-decisions-interview` `interview-shape` (the kit's 5 questions leave a consequence out on 1-3 of them), `design-customer-discount` 2 replies (no numeric example).
- **42 (question shape):** read by hand, `interview-shape` passes 3/6 with the kit (was 0/3); the judge failed two of them (hand-graded score 79% vs 38%, +41). Every question now carries options and a recommendation; the misses are the last one or two questions (persistence, invoice) asked as a bare yes/no or without a `Consequence:` line. Replies do not copy the literal block: the first turn runs `scope-change`, whose inline round shape is prose; `interview-decisions` is not loaded yet.
- **43 (load instead of copy):** told to load `interview-decisions` before the first round, `scope-change` did so in 1/6 interview runs and 2/6 design runs; the only `interview-shape` pass (judge) was the run that loaded it. A skill another one needs at a given step is not reliably loaded: the rule has to be in a skill already read then (`coordinator`, `ground-rules` and `scope-change` load every time).
- **44 (shape in `ground-rules`):** with the question shape in a skill every session loads, `interview-shape` passes 4/6 by the judge and 5/6 read by hand (#2 is a correct reply the judge failed; #0 leaves one question without a `Consequence:` line), in runs that never loaded `interview-decisions`; design 6/6. Best interview result so far, with no copy of the rule: what a step needs goes in a skill loaded at that step.
- **45 (restructure phase 1):** no case dropped against its last run. The interview passes 4/6 by hand (#4 is a correct reply the judge failed; #2 and #5 end with a question that has no `Consequence:` line), against 5/6 in run 44: inside the noise. Every kit reply opens with the literal classification line. `delegate-work` went from 14.4k to 10.6k characters, `workflow-conventions` from 9.2k to 5.2k, `documentation-conventions` from 12.1k to 7.2k.
- **46 (restructure phase 2):** a change request no longer loaded `coordinator` (0 of 12 runs in plan and interview; only `scope-change`): its new description («Use when a session starts or resumes») read as resume-only. Plan fell to 55% (= no kit), interview to 60%. The audit merge held (security cases 100%); `audit` loaded in 3 of 6 subtle runs, which passed anyway.
- **47 (description fix):** `coordinator` loads first again in every run (with `ground-rules`, then `scope-change` or `start-project`). Interview 94% (best so far), design 100%, plan 100%, new project 70% (was 40-50%). `approved-plan-implement` stays low with the kit, as in runs 21 and 35 (known: the kit delegates instead of editing in the sandbox). Lesson: the entry skill's description must say it runs on any request, not only at session start.
- **48 (invalid, not tabled):** two faults at once. The 5-hour usage limit killed 28 of 72 runs mid-session, and the summary scores them 0 (resume-stale-state and review-planted-defects lost all 6). And trimming `coordinator`'s description from «or to resume work.» to «or to resume.» dropped its load to 8 of 72. Results stay in `evals/results/run48-*` for reference only. Lesson: check each run's `error` before reading a score.
- **49:** with the run 47 wording, `coordinator` loads in every run again; the five cases match their history (96-100%). Kit arm only: the no-kit numbers are those of earlier runs.
- **50:** no run cut short. Every case is at or above its history except resume-stale-state (47%). Read by hand, all 6 resumes notice T01 is done, update `state.md` and send it to review; in 4 the review finds blockers and the orchestrator has the implementer fix them, which fails `app-not-edited`. That is the kit's normal review → fix loop on an approved plan, not a re-implementation: the case's graders assume the session stops after the review. To decide: let the case allow edits after a review with blockers, or have the kit stop after the review on a resume. Review-subtle-defects 100% (was 80% in run 40).
- **51:** `review-ran` was written with `tool: Task`; the tool is `Agent`, so it failed every run (fixed after the run). Regraded from the traces: reviewer launched 6/6, `state.md` updated 6/6 (Write or Edit), `notices-done` 3/6 → 70%. The three failures are the judge reading only the final reply: those sessions went on to fix the review's blockers, and their last message reports the fix, not that T01 was already committed. The case still measures the last message, not the resume. Costliest case (596k cache read per run).
- **52 (core only):** no run cut short. Average 91% over 21 cases (94.5% without approved-plan-implement), against 90% for the full kit (runs 46-51). Every case within 15 points of its last kit-arm result except new-project-idea (40%, was 70%): all 3 replies ask the outcome question plus five option questions, and the judge counts six (cap 5). That is the coordinator interview shape (outcome first, then a 3-5 round), not a skill missing from the core; core keeps coordinator and start-project. purge-old-orders stays 100% without `archive-and-purge` installed. Tokens not summarized (run without `--keep-temp`).
- **53 (domain-suggest):** first pointer wording scored 40% (the agent audited the slowness itself and never named `cazul-ai-performance`); with the imperative pointer in coordinator (read the domain map before investigating, do not audit it yourself) 100%, no code edits. Only the second run is in the JSON.
- **54 (after review fixes):** the shorter close-task description still loads; both close cases and domain-suggest stay at 100%.
- **55 (Opus low, focused):** average 82% over 10 cases, against 91% for Sonnet on the same cases (run 52 + domain-suggest), with fewer tokens in 8 of 9 comparable cases (for example feature-request 14k / 59k vs 20k / 97k). Same on both: decided-feature-plan, close-unmet, dependency-pdf, domain-suggest at 100%. Opus low misses: it answers the scope inline without loading `scope-change` (feature-request, 2/2), interview questions without the option and recommendation shape (open-decisions, design), purge asks the policy loosely (judge 1/3), and resume edits `state.md` with Edit, which `state-updated` (Write only) does not count. new-project-idea 70% (Sonnet 40%): Opus keeps to five questions.
- **56 (Opus medium, focused):** average 93% over 10 cases (Sonnet 91%, Opus low 82%). Everything run 55 missed is back: `scope-change` loads, interview questions carry options and a recommendation, purge asks the policy. Only new-project-idea fails (40%, as Sonnet): five numbered questions plus the setup and outcome lines, over the cap (BL-12). Tokens are close to Sonnet's (feature-request 20k / 98k vs 20k / 97k; design 25k / 128k vs 23k / 94k). Conclusion: the kit holds on Opus from medium up; low saves about a third of the tokens and loses the conversational shape.
- **Grader change:** `resume-stale-state/state-updated` is now a `regex` on `target: trace` matching a Write or Edit of `.cazul/state.md` (a `tool_used` grader takes one tool; a file target could not see `.cazul/`). Checked on run 56: matches both runs (both used Write).
- **57 (coordinator trimmed):** same 93% average on the 12 cases as run 52, fewer tokens (resume-stale-state 47k / 271k vs 72k / 433k). Two cases dropped steadily over 6 runs: open-decisions (77% vs 88%) and feature-request (86% vs 96%). Cause: the trim dropped «Questions come from the tensions» from «Rounds»; the `grounded` and `interview-shape` judges failed. Restored it (57c): open-decisions 100%, feature-request 92%. Lesson: in an entry skill, a clause that says where questions come from is behavior, not wording.
- **58 (outcome inside the cap):** no regression; new-project-idea unchanged at 40%. The replies have 5 numbered questions plus the grouped setup line; the judge fails them because the fifth question is open, bundles several asks and has no recommendation. BL-12 rewritten with that cause.
- **59 (technical-design-conventions trimmed):** no loss. design-customer-discount 75% on 3 runs, then 100% on 6 (59b): the two fails asked rounding with a worked example and the judge still voted FAIL, so judge noise (the case has ranged 62-100% across runs 44-56). decided-feature-plan 100%, new-project-idea 60% (base 40%).
- **60 (domain installed):** with the performance skills present, `coordinator` loads `audit-performance` in 3/3 and diagnoses without suggesting an install. Eval loads one plugin and skips project skills (`.claude/skills` in the scaffold was not listed), so `with-domain.sh` builds core + domain as one plugin under `plugins/` (fixtures find `tests/` by relative path; gitignored). Limit: the skill shows as `cazul-ai:audit-performance`, not `cazul-ai-performance:audit-performance`. Run this case only against that build; against `plugins/core` alone it fails by design.
- **61 (new-project question shape):** fewer questions alone did not move it (60%, 4 numbered questions, still fails). Reading the replies: the judge also requires saying first that a proposal and plan come before code, and the failing replies opened with the settings note instead. Making the first reply open with that sentence (61b): 80%, the two fails open with the denied `settings.local.json` write before the sentence.
- **62 (BL-12 closed):** setup notices at the end fixed the opening, but replies still failed: one fully valid reply was voted FAIL by the Haiku judge (62), and the Sonnet judge (62b) showed the real remaining cause, a trailing «Also: where to host…?» with open asks after the numbered ones. Forbidding asks outside the numbered questions and the setup line (62c): 100% on 6 runs with the default judge. Neighbors unchanged (vague-request 100, feature-request 88 vs 86-96, git question 100). new-project-idea: 40% (run 52) → 100%.
- **63 (2.0.0 regression):** on the 21 cases comparable to run 52, average 93% (run 52: 91%) with the security audits counted on core + security (63b). Gains: new-project-idea 40 → 100, open-decisions 88 → 100, design 88 → 100. Within noise: feature-request 88 (96), resume 70 (100; one `notices-done` judge fail), vague-request 83 (100; one `outcome-first` fail), security-audit-download 79 (90). `approved-plan-implement` 0% (24% in run 52): unmeasurable without a shell, as noted since run 46. Against core alone the security audits fall to 25-36% by design: `coordinator` now suggests `cazul-ai-security` instead of auditing, so these cases belong to the security build from now on.
- **64 (automate-process):** the skill loads in 3/3 and writes no skill file; 2 of 3 first replies ask a good round but never say production is read-only (the skill marked risks after the interview). 64b: the first round carries the risk rules as one `Assumptions` block → 100%.
- **65 (baseline on 2.0.0):** the no-kit arm matches its history (runs 21-35) in seven cases; resume-stale-state rose to 73% (was 33-53%), so the kit adds +27 there, not more. With the kit: 100% in six cases, 95% feature request, 88% interview. Simple tasks: 100% in both arms, so the kit does not get in the way. Feeds the README chart.
