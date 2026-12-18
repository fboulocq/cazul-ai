# cazul-ai processes

> **Status:** implemented; summary and table in the [Technical Design](index.md#processes).

For each process: what triggers it, its steps and what happens if it fails. The fine detail is in the `SKILL.md` linked in each title.

## Index

- [Start or resume a session (coordinator)](#start-or-resume-a-session-coordinator)
- [Scope a change (scope-change)](#scope-a-change-scope-change)
- [Implement a task (implement-task)](#implement-a-task-implement-task)
- [Review the changes (review-changes)](#review-the-changes-review-changes)
- [Close a stage or a plan (close-task)](#close-a-stage-or-a-plan-close-task)
- [Verify in the running app (verify-running-app)](#verify-in-the-running-app-verify-running-app)
- [Define a new project (start-project)](#define-a-new-project-start-project)
- [Diagnose a bug (diagnose-bug)](#diagnose-a-bug-diagnose-bug)
- [Announce the kit version at session start (`SessionStart` hook)](#announce-the-kit-version-at-session-start-sessionstart-hook)

## Start or resume a session ([coordinator](../../plugins/core/skills/coordinator/SKILL.md))

- **Trigger:** the agent opens, resumes, clears or compacts a session in a project with the kit; or the human does not know what comes next.
- **Steps:**
  1. The `SessionStart` hook names `coordinator` as the entry point and warns if the kit version recorded in `.cazul/project.md` differs from the installed one. With option «How the kit starts» `manual` it adds nothing and the human types `/coordinator`.
  2. `coordinator` loads `ground-rules` and identifies the goal, folder and stack of each component with minimal evidence.
  3. If `.cazul/` exists, it reads `project.md` and resumes with `coordinator`'s «Continuity» (`state.md`, checked against `git log` and `git status`).
  4. If it does not exist, it asks once whether the memory is versioned or outside Git and, in the same question, the two languages (`Language`, which it proposes from the human's message, and `Docs language`, which it neither infers nor proposes), and creates `project.md`, `state.md` and `agent-routing.json`.
  5. It compares the session's skills with `## Skills` of `project.md` and picks the skill of the next step.
  6. If the work needs a domain skill whose plugin is not installed (its map is in `coordinator`'s assets), it suggests `/plugin install cazul-ai-<domain>@cazul-ai` and never installs it.
- **Unattended run:** when the human leaves, `coordinator` first checks permissions, keep-awake, the `Needs from human` of the stages ahead and the first-run questions; the human then sets `Unattended:` in `state.md`. The mode is on only when that line and the plugin option `unattended` (`local` or `branch`) agree; the hook warns when they differ. The orchestrator then works the frontier of approved plans ([workflow-conventions](../../plugins/core/skills/workflow-conventions/SKILL.md), «Unattended mode»): an adjustment is recorded with `🤖`, a change to the promise with `⏳`, committed apart for the human to confirm. At a stop (model, data, contracts or security, new dependencies, `main`, merge, tag, deploy, real sessions, deleting data; full list in [workflow-conventions](../../plugins/core/skills/workflow-conventions/SKILL.md), «Unattended mode») the task becomes `Blocked`, the stage gets `Needs from human`, `state.md` gets a `🔴` line and independent tasks continue. With `branch` it may push the plan branch and open its PR, never `main` ([ground-rules](../../plugins/core/skills/ground-rules/SKILL.md)).
- **If it fails:** if the hook does not run, the session goes on without the notice and the human can invoke `coordinator` by name. If the version differs, or `agent-routing.json` is missing or outdated, it suggests `sync-setup` in one line without blocking the work. `coordinator` does not implement or create code.

## Scope a change ([scope-change](../../plugins/core/skills/scope-change/SKILL.md))

- **Trigger:** the human asks to analyze, scope or plan a change in an existing app, or `coordinator` picks it.
- **Steps:**
  1. If the goal is unclear, it first asks what the human wants to reach (`coordinator`, «Interview», «Outcome first»). It investigates flow, consumers and tests, separating facts from hypotheses (if it is broad, it delegates it to the researcher).
  2. It identifies the type; a BUG with unknown cause goes through `diagnose-bug` first.
  3. Before the first round, the researcher lists the tensions: premises the reference code contradicts, kit rules and controls it clashes with, new public surfaces and how they are abused, and risks that would be deferred. It interviews from that list with `coordinator` («Interview»): if the change touches an exposed surface (public, with account or internal), it also asks about the exposure ([security-baseline](../../plugins/core/skills/security-baseline/SKILL.md)); rounds of 3 to 5 questions with a recommendation; it saves each round in `interview.md` when asking it (with the answers empty), fills in the answers when it gets them, and leaves the round reached in `state.md`.
  4. If the data, the contracts or a sensitive rule change, it designs the solution with `design-solution`; if the change creates a component or changes a boundary, that part goes to `start-project`.
  5. If the look or use of a screen changes, the implementer builds a static, throwaway prototype (in the plan folder) and the human approves it before estimating.
  6. It classifies the risk (low, moderate, critical) and, with moderate or critical risk, writes the vertical tasks and estimates them with the researcher, who first reads «Estimate vs actual» and the lessons of the last 3 summaries and «Learnings» of `project.md` to set the floor (the actual minimum; with no history it says so). Per task it gives a token range, `file:line` and what changes there; discovery goes as `open (discovery) · budget <N>k`. With that it picks the mode (minimal plan, all at once, by stages).
  7. It writes criteria, and the controls of `security-baseline` and `observability-baseline` that apply to the exposure become criteria; it builds the plan with the template: one file per task (the range in `Estimate` and the locations in `Where`) and one index line in the plan's stage.
  8. If it applies, it proposes an ADR and offers the Technical Design (yes, not now or never; «not now» is noted as `later`, with a backlog item when the project keeps one).
  9. It runs the plan checker and asks for the human's approval, together with the ADR proposal and the Technical Design offer; an «Approved» written by the agent is not an authorization.
- **If it fails:** during discovery no code or Git is touched. If the answers raise the risk, it is reclassified. If a decision stays open, it stays ⏳ in `Decisions` and the plan does not go past `Ready for approval`. If the checker fails, the plan is fixed before asking for approval.

## Implement a task ([implement-task](../../plugins/core/skills/implement-task/SKILL.md))

- **Trigger:** a low-risk request, or an `Approved` plan with a human source.
- **Steps:**
  1. The orchestrator reads `.cazul/agent-routing.json` ([delegate-work](../../plugins/core/skills/delegate-work/SKILL.md)), picks the executor of the `Implement` role by priority and prepares the branch. With `parallel_implementers` above 1, it assigns at once up to that number of tasks with no pending `Blocked by` and with locations that do not overlap, each in its own worktree and branch, and integrates them into the plan branch with a local merge, without push ([ground-rules](../../plugins/core/skills/ground-rules/SKILL.md), «Parallel tasks»).
  2. It delegates one self-contained assignment per task, to a new executor, with the skill `implement-task`. The assignment is the task file: it passes its path, and of the plan the executor opens only that file and its index line (an old-format plan with the task inline copies criteria and decisions). It also passes the model files, the skills that apply and the `Where` locations as a starting point.
  3. The implementer loads the assignment's skills, verifies each listed location before editing, implements the minimum change and tests according to the strategy (`tdd` or `after`). If it touches a surface of `security-baseline` (for example authentication, permissions, forms, public endpoints or files), it also loads [security-baseline](../../plugins/core/skills/security-baseline/SKILL.md) and writes the negative test of each control that applies.
  4. It returns criteria with their evidence (with `tdd`, the red run per criterion; with `after`, a bug's red run), loaded skills, decisions, pending items and the locations it touched outside the list or found wrong; it does not commit or edit the plan.
  5. The orchestrator supervises (diff, tests run by itself, loaded skills, locations the implementer touched outside the list or found wrong), commits, marks the plan (the criterion with its evidence, the task with actual against estimate), fills `Implemented` with the executor, the SHA, the actual tokens and the locations, and updates `state.md` (in parallel, the plan marks go on the plan branch after each merge). In the «In flight» section of `state.md` it notes who has each assignment and how to resume it, researchers included: it adds the line before delegating and removes or changes it on each delivery. It saves a researcher's report as soon as it arrives, with its template, in `research/<topic>.md` of the plan, or in `.cazul/research/` with no plan. If the actual cost exceeds the upper end of the `Estimate` by more than 30 %, or a discovery task runs out of its budget, it writes at once a `Lesson:` line in the task's notes and, if it is useful beyond the plan, also in «Learnings» of `.cazul/project.md`.
- **If it fails:** if the executor fails or ends without a checkable result, its work is cancelled, the tree is checked to be as it was and the next candidate takes over (never two executors on the same tree). Without `agent-routing.json` or without rows for the role, it stops and asks. A criterion that does not pass stays `Pending`; a new material risk stops that part and is noted in `log.md` or scoped again.

## Review the changes ([review-changes](../../plugins/core/skills/review-changes/SKILL.md))

- **Trigger:** risk requires a review, the human asks for one or there are corrections; the moment (task, stage or final) comes from the `review_timing` option.
- **Steps:**
  1. The orchestrator launches a new reviewer, which is not the agent that implemented (it may be the same model), and passes it the range (merges of parallel tasks do not change the base; with `task`, the end is that task's merge; `git log --first-parent` lists one merge per task), the expected locations (those in `Where` of each task file), the round, the open findings, the tests it ran itself and the reported red runs.
  2. The reviewer, read-only, loads the conventions of what the diff touched, checks it against the plan and the sources (if the change touches a surface of `security-baseline`, a control that applies and lacks its negative test is a blocker), and returns the findings as blockers or suggestions.
  3. The orchestrator checks each blocker, records the round in `review.md` and the stage's `Review` line, and sets the plan's `Status`.
  4. With blockers, `implement-task` fixes only those IDs with a new commit and the next round follows.
- **If it fails:** if the reviewer does not answer, the next candidate takes over; if no other agent can be launched, it warns that this is a self-check and not a review. At most 3 rounds: with blockers in the third, a human decision is asked for. If the review requires a decision to fix, it is asked first with `coordinator` («Interview»).

## Close a stage or a plan ([close-task](../../plugins/core/skills/close-task/SKILL.md))

- **Trigger:** the review ended without blockers or the human asks to close.
- **Steps:**
  1. It checks criteria `[x]` with evidence, a review without blockers, decisions without ⏳ and the agreed human tests.
  2. It compares the tested and reviewed SHA with `HEAD` to know whether the evidence is still current.
  3. It updates documentation, `CHANGELOG.md` (`Unreleased`) and, if the change touches a process or an entity, the project's Technical Design.
  4. When closing the whole plan, it writes `summary.md` reading the whole plan folder; what concerns the tasks it takes from their files (`Implemented`, notes, `Lesson:` and `Estimate` against `Tokens`). With the summary checked, it suggests the human run `/retrospective plans 1`.
  5. It keeps the project backlog current: it adds the work the plan left for later (linked from the summary's «Left for other work») and deletes the items the plan resolved; with `no backlog` in `project.md`, it lists the pending items in the chat instead.
  6. It marks the plan, runs the checker, makes the local commit and leaves `state.md` as closed.
- **If it fails:** if a criterion, a review or a decision is missing, it leaves the matching `Status`, notes what is missing and warns. If code changed since the tested SHA, it goes back to `implement-task` and `review-changes`. Closing does not publish: push, PR and release need separate permission.

## Verify in the running app ([verify-running-app](../../plugins/quality/skills/verify-running-app/SKILL.md))

- **Trigger:** a criterion stayed pending because tests do not prove it.
- **Steps:**
  1. It picks 1 to 3 scenarios per criterion and ties what runs to a SHA.
  2. It picks the smallest instrument that is enough (harness, HTTP client, isolated database, Playwright MCP).
  3. It asks permission for the effects (starting the app, writing data, messages) before running.
  4. It records the run in `run.md` and the evidence in the plan.
- **If it fails:** without permission or without an isolated environment it does not run; the criterion stays pending and the plan does not go past `Pending verification`.

## Define a new project ([start-project](../../plugins/core/skills/start-project/SKILL.md))

- **Trigger:** the project does not exist or its architecture is missing.
- **Steps:**
  1. Phase 1, no code: interview (with a topic on exposure and security), official documentation of the stack (if there are several components or versions to check, the lookup is delegated to the researcher and the orchestrator verifies what it returns), comparison of 2 or 3 alternatives, and a proposal with plan, ADR and the Technical Design offer. The architecture is proposed in three parts (back end, front end if there is an interface, and layout), each with 2 or 3 alternatives and the official source or `pending`; once approved, `docs/technical-design/architecture.md` is written and `## Structure` summarizes it. Before the plan, the design stage (`design-solution`) agrees glossary, data model and contracts of the first delivery and, if there is an interface, a prototype the human approves. The plan and the base stage include the controls of `security-baseline` and `observability-baseline` that apply: it is the exception to «nothing just in case».
  2. With the base stage approved, phase 2: the orchestrator delegates to the implementer (`implement-task` through `delegate-work`) the minimum runnable base, with the stack's official commands and with tests.
  3. The orchestrator checks restore, build, tests and startup, and makes the local commit on a task branch.
  4. It marks the plan and records the checked commands in `.cazul/project.md`.
- **If it fails:** without approval no code is created and Git is not initialized. If there is an existing app, `scope-change` is used; if it lacks an architecture, is disorganized, or a change creates a component or changes a boundary, `start-project` runs its existing-app path only for that part. A data point without an answer is noted `Pending estimate`.

## Diagnose a bug ([diagnose-bug](../../plugins/quality/skills/diagnose-bug/SKILL.md))

- **Trigger:** `scope-change` classifies a BUG with unknown cause, or a diagnosis is requested.
- **Steps:**
  1. It builds a command that reproduces the exact symptom and runs it red.
  2. If the code to read spans several components, it delegates that reading to the researcher. It states 3 to 5 hypotheses with their prediction and tests them with marked temporary probes.
  3. It closes with the confirmed cause, the red command and the interface for the regression test; it cleans up the probes.
- **If it fails:** without red there are no hypotheses: it stops, says what it tried and asks for access, a captured artifact or permission to instrument. It never fixes the bug; the fix goes through `implement-task`.

## Announce the kit version at session start (`SessionStart` hook)

- **Trigger:** starting, resuming, clearing, compacting or forking a session in Claude Code (`plugins/core/hooks/hooks.json`).
- **Steps:**
  1. `plugins/core/hooks/session-start.sh` reads the project directory from the input JSON and the installed version from `plugins/core/.claude-plugin/plugin.json`. With option «How the kit starts» `manual` it only does the compact-or-resume step below, where `.cazul/state.md` exists, and stops.
  2. It prints that the entry point is `coordinator`, except in a delegated task, which follows its assignment, and that the orchestrating session delegates code and tests (`implement-task`) to the implementer; a trivial change goes to the trivial `Implement` row or, without one, the orchestrator makes it (skill `delegate-work`). It also prints the language of the dialogue and of the documents (or that the reply follows the human's language if the project declares none) and a brevity line. Since it also runs on compaction, the rule survives even if no skill stays loaded.
  3. If `.cazul/project.md` records another version, it prints the notice to use `sync-setup`.
  4. If `.cazul/state.md` is over 6 KB or `project.md` over 10 KB, it prints one line per file asking to rewrite or trim it (skill `coordinator`).
  5. On compaction or resume (`compact`, `resume`), it prints the sections «In flight», «Next step», «Blockers» and «Where I left off» of `.cazul/state.md` (those that exist, in that order, capped at 700 characters per section) and asks to read it before going on, plus one line for the delegated executor: reread its assignment (its task file). The hook does not tell the main session from a subagent (the input has no `agent_id`), so the text is the same for both.
  6. It checks the autocompact option against the chosen settings file and, if it does not match, asks the agent to edit it.
- **If it fails:** the hook has a 5-second timeout; if it does not run, the session goes on without the notice. It never writes files: it only prints instructions for the agent. The `PreCompact` hook (`plugins/core/hooks/pre-compact.sh`) is separate and asks the summary to keep the active plan (with no plan, the request in progress and its pending steps), the stage and who has the work, plus what `state.md` does not have yet: its path, the pending decisions, who holds each assignment (agent IDs), the path of the task file in progress, the human's standing constraints and approvals with their date, uncommitted changes and background work still running with what to do with its result.

---

Last updated: 2026-12-14.
