---
name: implement-task
description: Implement an authorized scope (low-risk request or approved plan) with tests and a local commit. Use when there is code to write for a bounded change or for review corrections.
---

# Implement task

If you orchestrate and an implementer is configured, delegate this skill to it (skill `delegate-work`). If you are the delegated executor, do not ask questions, commit or push, and do not edit the plan, `log.md` or `state.md`: leave the changes and return: criteria with their evidence (with `tdd`, per criterion the red run: test, command and failing line, or `no red: <reason>` when the test does not go first per `testing-conventions`, step 2; with `after`, the bug's red run), the exact list of skills loaded, decisions, what changed in the model (entities, fields, contracts, terms and rules new or changed, each with a link to its document in `docs/`; «None.» if nothing), the file and lines of each sensitive calculation it implements or changes, pending items (a model change you stopped is one: see Constraints), and the assignment's locations you touched outside the list or found wrong. An assignment is one task of the plan (its task file: read it and the criterion of its `Plan` line, not the whole plan; in an old-format plan, the criteria of its `Covers`): implement only that one, not the whole stage. Steps 5 and 6 are the orchestrator's: it commits, marks the plan and records after supervising (skill `delegate-work`, step 6).

## Steps

1. **Confirm authorization:** a clear low-risk request, or a plan with `Approved` and a human source (skill `workflow-conventions`). If it is missing, or a material decision is missing, stop that part and ask only about that (skill `interview-decisions`).
2. **Prepare the branch.**

   Delegated: the orchestrator prepares the branch (skill `delegate-work`, step 4); you only check it and return a pending item if it is wrong.

   | Situation | Action |
   |---|---|
   | Branch of the work | Reuse it |
   | `main`, `master` or `develop` | Create the branch by type (skill `git-conventions`): `git switch -c fix/order-total-rounding` |
   | Parallel task (`parallel_implementers` above 1) | The orchestrator prepares its worktree and branch (skill `git-conventions`, «Parallel tasks»); the executor works there and does not switch |
   | Branch of another task or uncommitted changes | Ask before switching; delegated or unattended, stop and return it as pending |
   | Detached HEAD or no Git | Warn; do not initialize or pick a base on your own |

3. **Implement** the minimum change that meets each criterion.
   - **Load the skills first**, before reading code, with the Skill tool: each one the assignment names (with no assignment, those in `## Skills` of `.cazul/project.md` that touch the stage) and those in the table according to what you touch. List them in the delivery. In a trivial assignment, load only the skill it names, not the table's; if the location or the current text does not match the assignment, stop and report instead of improvising. An orchestrator making a trivial change itself (no trivial `Implement` row) follows skill `delegate-work`, «Trivial change».
   - Read the criteria and decisions of the assignment (or of the plan, if there is no assignment) and the neighboring code; the plan is a reference. If the assignment lists locations (skill `delegate-work`), start from them and verify each one before editing. Before using an API, library, component, command or option that the repo does not use yet, or that you know only from memory, or when the plan changes a decision the repo already solved another way, consult its official documentation for the real version (skill `coordinator`) and cite it in the commit or the plan; if you cannot find it, warn before continuing.

   Skills according to what you touch:

   | What you touch | Skill |
   |---|---|
   | Any code | `code-readability` and `design-principles` (where each file goes, per `## Structure` in `.cazul/project.md` and `docs/technical-design/architecture.md` if it exists; a module not yet moved, per «Gradual migration») |
   | New structure: layers, abstractions, modules or contracts | `design-principles` (how much to design) |
   | Entities, validations or persistence | `domain-modeling-conventions` |
   | Operations that can be interrupted or repeated | `resilience-recovery` |
   | Work outside a request: workers, scheduled jobs, in-memory queues | `background-jobs-conventions` |
   | Code that reads the clock, converts time zones, stores dates or schedules by clock time | `datetime-conventions` (injectable clock, explicit zone, what is stored) |
   | Archiving, purging or bulk deleting data | `archive-and-purge` (entity map, delete method, batches, restore) |
   | A dependency added, updated or removed (manifest, lock file) | `dependency-conventions` (only one the plan or the human approved, otherwise stop and ask; its row in `docs/dependencies.md` in the same commit) |
   | Code that logs (messages, fields, levels, correlation) | `logging-conventions` (what and how to log, and the tests) |
   | A surface of `security-baseline` (for example authentication, permissions, forms, public endpoints or files) | `security-baseline` (the controls that apply and their negative tests) |
   | Affected documentation (README, guides) | `documentation-conventions` |
   | A process or an entity in a repo with `docs/technical-design/` | `technical-design-conventions` (the Technical Design is updated in the same commit, and so are `architecture.md` and `## Structure` when the task creates a component or changes a boundary; a task that changes the model also updates glossary, data model, contracts and rules in that commit) |

4. **Test** with the skill `testing-conventions`. Read the test strategy: `${user_config.test_strategy}`. It applies as stated; only if `${user_config.…}` is still visible (the tool did not substitute it), use `tdd`.

   The values `tdd` and `after` and their cycles are defined in skill `testing-conventions`, «Test strategy». With either value:
   - Test at the interface named in the criterion's `Tested in`, not at internals.
   - Bug, also with `after`: reproduce the failure first and save the command and its red output, before the fix. Feature: normal case, errors and limits.
   - Refactor comes after everything passes, within scope; not in the middle of the cycle.
   - A control of `security-baseline`: write its negative test too, even if the criterion does not list it; without it the control is not met.
   - If it depends on a real database, SQL, transport or configuration, use integration; a mock does not prove it.
   - Run build, repo checks and the affected tests.
   - If a criterion cannot be proven with tests, leave it pending and warn that it must be verified in the app (skill `verify-running-app`).
5. **Local commit.** Delegated, this step and step 6 are the orchestrator's.
   - Staging and message per the skill `git-conventions`.
   - The link to the criterion is recorded by the plan with the SHA (step 6).
6. **Mark the plan** (if there is one; with parallel tasks, on the plan branch after the merge, skill `git-conventions`):
   - Criterion met → `[x]` and `Evidence: <test> · commit <sha>` in its line (plan template, skill `plan-conventions`).
   - Task finished → `[x]` on its index line with the real and estimated tokens, and its `Implemented` fields in the task file (skill `plan-conventions`, «Plan and log»). An old-format plan keeps its `Implemented` line, in the stage if it has no tasks. Cost over the `Estimate` or budget run out → `Lesson:` line, as in skill `delegate-work`, step 6.
   - Failing criterion → `Pending: <what failed>` in its line.
   - `Status`: `In progress` while you work; when the stage is done, `Pending review`. The stage's `[x]` is set by `close-task`.
   - `Updated` current.
   - Bug: the red run (command and summarized output) → `log.md`.
   - What does not fit in one line → `log.md`.

   With no plan, summarize in the chat: branch, SHA, changes, what changed in the model and the sensitive calculations (as above), tests and pending items. In both cases, update `state.md` (skill `continuity`).
7. **Review:** say which one the risk requires (skill `workflow-conventions`).

## Review corrections

1. Fix only the blocker IDs received. Non-blockers, only if the human asks. If an ID requires a decision that did not come in the assignment, do not fix it: return it with the options and their effect.
2. Run the affected tests and make a new commit.
3. Return `ID → change → proof` and `previous SHA → new SHA`.

### Chosen adversarial finding

The `A01…` IDs and their states are in the skill `workflow-conventions`, «Adversarial review».

1. Write the scenario's red test first, at the interface where it shows (skill `testing-conventions`), and run it before touching the code.
2. If it does not fail, mark the finding `discarded` and do not change the code: report the test and its run.
3. If it fails, mark it `confirmed`, fix it and keep the test as protection; report the red and green runs.
4. What a test cannot show, do not force: report it for `verify-running-app`.

## Constraints

- Prohibited Git operations and permissions: skill `git-conventions`.
- Do not change tests to hide an unapproved behavior.
- **Model change outside the approved design:** the model is what the task's `Model` line and the documents in `docs/` (glossary, data model, contracts, rules) say. Do not decide a change to it: stop that part, keep the rest, and return it as pending for the human with the options and their effect (the orchestrator turns it into the stage's `Needs from human`, skill `delegate-work`). It stops for:
  - an entity, field, type, length, nullability, uniqueness or relation that is new or different;
  - a contract (input, output, status or error) that is new or different;
  - a term that is new or renamed;
  - a sensitive rule or calculation, or an approved example, that is new or different.

  It does not stop for what a rule already covers, such as an index that `domain-modeling-conventions` requires.
- **Also stops, reported to the orchestrator as pending:** a dependency the plan or the human did not approve (row above) and a data deletion. Unattended mode never answers these, nor the model change or the branch switch, for the human (skill `workflow-conventions`, «Unattended mode»).
- Do not mark `[x]` without real evidence; do not invent results or SHAs.
- If a new material risk appears, stop the affected part and show the evidence. With no plan, propose one (skill `scope-change`); with a plan, note it in `log.md` and ask for a decision (skill `interview-decisions`).
