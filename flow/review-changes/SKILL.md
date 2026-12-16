---
name: review-changes
description: Review a work's commits with a separate agent against scope and conventions, separating blockers from suggestions. Use when risk requires a review, the human asks for one or there are corrections.
---

# Review changes

A review answers a single question: **is there anything, provable with facts, that prevents moving on?** It is not an audit or a list of improvements.

## 1. Launch (main agent)

1. **Read the kit options.** They apply as stated; only if `${user_config.…}` is still visible (the tool did not substitute it), use timing `stage`, adversarial `false` and mutations `critical`.
   - Review timing: `${user_config.review_timing}`.

     | Value | The review is launched | Base SHA |
     |---|---|---|
     | `task` | After each task commit | The one before the task |
     | `stage` | At the end of each stage | The one before the stage |
     | `final` | Once, after the whole plan is implemented | The one of the approved plan |

     Merges of parallel tasks (skill `git-conventions`) do not change the base; with `task`, the head is that task's merge commit.

   - Adversarial review: `${user_config.adversarial_review}`. On (`true`), it runs at the end of the plan with [this procedure](assets/adversarial.md). Off, if the change is Critical or touches persisted data or security, suggest it in one line when launching the review (`Suggestion: touches <what>; adversarial review is off, turn it on in /config`) and do not run it.
   - Mutation testing: `${user_config.mutation_testing}`. Decides whether the assignment asks the reviewer for mutations (step 2.3), according to the plan's risk (skill `workflow-conventions`):

     | Value | Asks for mutations with risk |
     |---|---|
     | `critical` | Critical; Moderate only if the criterion's `Tested in` names mutation testing |
     | `always` | Moderate and Critical |
     | `off` | Never |

     With Low risk never (there is no mandatory review).
2. Launch the reviewer with the skill `delegate-work` or another session: whoever implemented does not review themselves. If that is not possible, warn that it is a self-check, not a review.
3. Give it a self-contained assignment:
   - Plan or request: criteria and out of scope.
   - Branch, base SHA and SHA to review.
   - The expected locations, if the tasks have them: the `Where` locations of each task's file (old format: those in its `Estimate`; skill `plan-conventions`), to compare with the diff.
   - Round (1, 2 or 3) and, from round 2, the open findings.
   - The red runs the implementer reported (with `tdd`; with `after`, the bug's red run).
   - If applicable (table above), that it runs mutations (step 2.3). If its tool cannot create the temporary copy, that it designs them (file, change and the test that should catch it): you run them in a temporary copy outside the repo and resume the reviewer with the result (an exception in skill `delegate-work`, step 4); if that is not possible, classify the survivors yourself with the rule of step 2.3.
   - That it loads this skill.

## 2. Review (reviewer agent)

1. **Delimit the range** without touching Git and **load the conventions**:
   - Round 1: `git log --oneline <base>..<head>` and `git diff --stat <base> <head>` (its own command, before the full diff, to know the size of the change first); then `git diff <base> <head>`. All the commits of the work, not just the last. If the range has merge commits, `git log --first-parent --oneline <base>..<head>` lists the integration line (one merge per task); the diff is still the full change.
   - Rounds 2 and 3: `git diff --stat <reviewed-sha> <new-sha>`, then `git diff <reviewed-sha> <new-sha>`.
   - `git status --short`: if files in scope are uncommitted, the range is incomplete; say so and do not give approval.
   - With the touched files (from the `--stat`) and before reading the diff, load with the Skill tool the convention skills for what the commits touched: those in the table of `implement-task`, step 3, and those in `## Skills` of `.cazul/project.md` that cover the changed files. Without loading them, do not give approval.
2. **Compare** the change against each source:

   | Source | Question |
   |---|---|
   | Plan or request | Does each criterion have code and a test? Are there changes out of scope? |
   | Expected locations (if any) | Are there changes outside them? Say where and why. |
   | Neighboring code | Does it follow how the repo already does things? Read the whole method and its callers. |
   | Project structure | Is each new or moved file where `## Structure` in `.cazul/project.md` says (or where its operation is), and in `docs/technical-design/architecture.md` if it exists, not loose in the domain root? If not, it is a blocker; modules not yet moved follow «Gradual migration» (skill `design-principles`). |
   | Convention skills | Does it comply with those you loaded in step 1? |
   | Official documentation | Does it use the API or library correctly for the real version? |
   | Design | Does it add complexity or generality the scope does not ask for? (skill `design-principles`) |
   | Dependencies (if the manifest or lock file changed) | Is each dependency added, updated or removed approved in the plan or by the human, with its row in `docs/dependencies.md`? One without approval is a Blocker (skill `dependency-conventions`). |
   | Cross-cutting risks | Security: if the change touches a surface of `security-baseline`, does each control that applies exist, with its negative test? A missing one is a Blocker. Concurrency and privacy, if the change touches them: are they handled? |
   | Documentation of the change | Do the README, guides or `CHANGELOG.md` reflect what changed? If `docs/technical-design/` exists and the change touches a process or an entity, is the Technical Design updated? A change that creates a component or changes a boundary: are `architecture.md` and `## Structure` updated in the same commit? (skills `documentation-conventions`, `technical-design-conventions` and `changelog-conventions`) |
   | Tests | Would they fail without the change? In a bug, was the red run recorded? With `tdd`, is there one per criterion? A missing one, or a `no red` reason that does not fit `testing-conventions`, is a Suggestion (not the missing negative test of a `security-baseline` control: that is a Blocker, see the cross-cutting row). Are they at the interface of the criterion's `Tested in`, without going into internals? Is there integration where a mock is not enough? Is their data possible and does it follow the conventions (skills `testing-conventions` and `code-readability`)? Read them as code. Run the affected ones if they have no external effects; if the assignment already brings its run on the same SHA, do not repeat it. |
   | Analysis or ADR (if any) | Does `decision → criterion → change → test` hold? In an analysis, open every citation (`path:line`) and `Verified source` of the Urgent and High findings, and a sample of the rest: does each say what the finding claims? One that does not is a Blocker. |
   | Rules (if `docs/technical-design/rules.md` exists) | Does each sensitive calculation the change touches follow its formula and rounding, at the `file:line` the delivery lists, with a test per approved example? A calculation that differs from the approved rule or example is a Blocker (skill `technical-design-conventions`). |
   | Glossary (if any) | Do the new domain names use the glossary's `In code` name and not one under `Avoid`? It is a suggestion, except in a public contract (skill `technical-design-conventions`). |

3. **Mutations** (only if the assignment asks for them): follow [this procedure](assets/mutations.md): a temporary copy outside the repo, one small mutation per critical rule, the copy deleted at the end. How a survivor is classified is in item 4 there.
4. **Record a finding only with evidence:** location `file:line`, the fact, the source that requires it and the consequence. Without a source or without a consequence, it is not a finding.
5. **Classify** each finding:
   - **Blocker:** breaks a criterion or a mandatory rule (skill, official documentation, `AGENTS.md`), or breaks something, with a provable consequence. Always a blocker, never polish: accessibility that keeps the screen from being used, security, data loss.
   - **Suggestion:** everything else, including a change outside the expected locations unless it breaks a criterion or a mandatory rule. It is reported once, does not open another round and goes to the polish task (see «How it ends»).

   Order the blockers by impact: data or security → regression → broken criterion → rule.
6. **Return** to the main agent: range reviewed, the exact list of skills you loaded, what you reviewed and why it complies (with an analysis, the citations and sources you opened), the changes outside the expected locations (if there were locations), the findings table and the tests (run, reused or only reported), with the result of each mutation and the path of the deleted copy, if there were any.

## 3. Record and deliver (main agent)

1. Check what is decisive in each blocker (the line and the source) before accepting it. If the review ran mutations, also check that `git status --short` is the same as before the review and that the copy is no longer at the reported path.
2. With a plan:
   - `Review` line of the stage, in the format of the plan template (skill `plan-conventions`): `round 1 · 2 blockers → [review](review.md#…)` or `round 2 · no blockers → [review](review.md#…)`; the reviewer, the `<sha>` and the detail go in the entry of `review.md`. An old-format plan keeps its line: `round 1 · <sha> · 2 blockers → [review](review.md#…) · <reviewer>`. With `task`, the stage line carries the last review of its tasks, and each one has its entry in `review.md`. With `final`, earlier stages keep `Review: at the end` and the real line goes in the last one.
   - Entry in `review.md` (review template, skill `plan-conventions`; newest on top), not in `log.md`. If the plan already has its reviews in `log.md`, keep going there: they are not migrated. The entry carries the table:

     | ID | Type | Location | Fact and source | Consequence | Closes when | State |
     |---|---|---|---|---|---|---|
     | F01 | Blocker | `src/orders/export.py:42` | Loads everything into memory; the official docs call for streaming on large volumes | Timeout with more than 10,000 rows | A test with 50,000 rows passes in streaming | Open |

   - Plan `Status`: `Changes requested` if there are blockers; otherwise `Pending verification` or `Verified` (skill `workflow-conventions`).
3. With no plan: everything in the chat.
4. With blockers, pass only those IDs to `implement-task`, with location and closing condition. If closing one requires choosing between ways out (the condition depends on the human, or the obvious fix has an effect the scope did not settle), ask for the decision first (skill `interview-decisions`) and add it to the closing condition.

## How it ends

- **Maximum 3 rounds** per review: of the task, the stage or the plan, according to the timing (or per work, with no plan). Round 1 reviews everything; rounds 2 and 3, only the open findings and what the correction broke.
- Each open finding ends as `Resolved`, `Persists` or `Not verifiable`, with evidence. IDs do not change.
- From round 2, a new finding enters only if it is a blocker and the correction caused it. Anything else is noted for other work: `close-task` records it in the backlog (skill `documentation-conventions`, «Backlog»).
- With no blockers, it ends. A review with no findings is a valid result.
- **Suggestions** do not get a correction round per task. Collect them and propose one polish task at the end of the stage (or of the plan, with `final`), resolved together by a new implementer (skill `implement-task`). It is an ordinary task, added to that stage (to the last one, if it is the plan's); with no criterion to serve, in the new plan format its `Plan` line ends in `polish` instead of `ACNN`. The human may ask for something else. If they decline it, the Suggestions stay in `review.md` and `close-task` records them in the backlog (skill `documentation-conventions`, «Backlog»).
- **Unattended** (skill `workflow-conventions`, «Unattended mode»): do not wait for the human. Add the polish task as a provisional change (`⏳`); Suggestions left out of it stay in `review.md` as they are: they are not declined, so they do not go to the backlog. A stage with a provisional `⏳` is reviewed only after the human answers it.
- Round 3 with blockers: ask for a human decision (skill `interview-decisions`); do not continue. This also stops unattended, as does a blocker that needs a human choice (step 3.4).

## Tools

- **Official documentation MCP** of the stack (e.g. the framework's docs site); if there is none, the author's official website.
- **Playwright MCP** only if UI is affected and it is authorized. Reuse the evidence that already exists.

## Constraints

- The reviewer does not modify code, tests, configuration, plan or Git (`checkout`, `switch`, `stash`, `commit`…). Only exception: the temporary copy outside the repo for mutations, which it deletes when done.
- Do not block over preferences or reopen accepted decisions without new evidence.
- What counts as verified or run: rule «Verified» in skill `ground-rules`.
- Do not start services or write data without permission.
