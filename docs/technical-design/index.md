# cazul-ai Technical Design

> **Status:** implemented; describes the kit's flow as its skills have it on 2026-12-14. Approval: not applicable, it describes what exists.

## Index

- [Processes](#processes)
- [State files](#state-files)
- [Context and scope](#context-and-scope)
- [Architecture](#architecture)
- [Sources and decisions](#sources-and-decisions)

## Processes

Each process is done by a skill. Trigger, steps and failures of each one: [Processes](processes.md).

The flow drawn and every skill: [Kit skills](../skills.md).

The `coordinator` picks the skill of the next step; `implement-task` and `review-changes` go through `delegate-work` when an executor is configured.

| Process | Triggered by | If it fails |
|---|---|---|
| [Start or resume a session](processes.md#start-or-resume-a-session-coordinator) | Opening, resuming or compacting a session | Suggests `sync-setup` without blocking |
| [Scope a change](processes.md#scope-a-change-scope-change) | A request to analyze or plan | Nothing is implemented without human approval |
| [Implement a task](processes.md#implement-a-task-implement-task) | Low risk or an approved plan | Moves to the next executor; criterion `Pending` |
| [Review the changes](processes.md#review-the-changes-review-changes) | Risk requires it or there are corrections | At most 3 rounds; then a human decision |
| [Close a stage or a plan](processes.md#close-a-stage-or-a-plan-close-task) | A review without blockers | Leaves the `Status` and notes what is missing |
| [Verify in the running app](processes.md#verify-in-the-running-app-verify-running-app) | A criterion tests do not prove | Does not run without permission; stays pending |
| [Define a new project](processes.md#define-a-new-project-start-project) | No project or no architecture | No code is created without approval |
| [Diagnose a bug](processes.md#diagnose-a-bug-diagnose-bug) | A BUG with unknown cause | Without a red reproduction, stops and asks for access |
| [Announce the kit version](processes.md#announce-the-kit-version-at-session-start-sessionstart-hook) | `SessionStart` hook | The session goes on without the notice |

## State files

The kit has no database: its artifacts are Markdown and JSON files, so there is no ERD. Inside the plan, identifiers are sequential (`AC01`, `S01`, `T01`); the review uses `F01` and the adversarial review, `A01`.

| State file | What it stores | Who writes it and when |
|---|---|---|
| `.cazul/project.md` | Commands, structure, applicable skills, conventions and kit version | `coordinator` when it recognizes the project and when it finds something stable; `sync-setup` when reconciling |
| `.cazul/state.md` | Where the work stands, progress and next step | `coordinator` («Continuity»), on every progress, blocker or pause |
| `.cazul/agent-routing.json` | Which executor fills each role, with its model and effort | `coordinator` or `sync-setup` from the [template](../../plugins/core/skills/delegate-work/assets/agent-routing-template.json); afterwards, the human by hand |
| `<plan>/plan.md` | Scope, decisions, stages with their criteria and evidence, and one index line per task (actual against estimate) | `scope-change` creates it; `implement-task` marks criteria and tasks; `close-task` marks stages and closes |
| `<plan>/tasks/T01-<slug>.md` | One task: `Goal`, `Where` (locations), `Done when`, `Estimate` (the range), `Implemented` (`Executor`, `Commit`, `Tokens`, `Locations`, optional `Time`), notes and `Lesson:` | `scope-change` creates it with the goal, the locations and the `Estimate`; the orchestrator fills `Implemented`, the notes and `Lesson:` after supervising the delivery |
| `<plan>/review.md` | One section per review round and the adversarial review | The orchestrator, when recording each review |
| `<plan>/log.md` | Surprises, decisions with options, measurements and red runs | The orchestrator or the implementer, when something does not fit in one line of the plan |
| `<plan>/interview.md` | Question rounds, recommendations and answers | `coordinator` («Interview»), after each round |
| `<plan>/run.md` | Runs in the app | `verify-running-app` |
| `<plan>/research/<topic>.md` | Each researcher's report, with its template | The orchestrator, as soon as the delivery arrives |
| `<plan>/<area>-analysis.md` | The analysis of an area the plan asks for | The orchestrator, with the analysis template of `documentation-conventions` |
| `<plan>/prototype/` | Static, throwaway prototype of the proposal, without touching the app's code | The implementer, on assignment; the human approves it |
| `docs/backlog.md` | Work left for later, one line per item with a stable `BL-NN` ID and a `Next ID` counter | `close-task` adds the pending items and deletes the resolved ones; `coordinator` offers the file once and records the answer in `project.md`; `scope-change` reads it |
| `<plan>/summary.md` | What was done, what was decided and what it taught | `close-task`, when closing the whole plan, reading the task files |

These paths are where the kit writes in each project that uses it; `<plan>` is the plan folder, `<date>-<topic>` inside the project's plans folder (skill `workflow-conventions`). Templates and fields: skill [workflow-conventions](../../plugins/core/skills/workflow-conventions/SKILL.md) (plan, task, review, log, summary, interview) and [coordinator](../../plugins/core/skills/coordinator/SKILL.md) (`state.md`, `project.md`).

## Context and scope

The kit gives a coding agent a working method (scope, implement, review, close) that survives across sessions. It is solved without a server: Markdown skills the agent reads, scripts that validate them and memory in files of each project.

| Includes | Left out |
|---|---|
| Skills for Claude Code | Running or hosting agents |
| Delegating roles to Claude Code executors (`plugins/core/agents/`) | Choosing models outside `agent-routing.json` |
| `SessionStart` and `PreCompact` hooks and the progress band | Other agent tools |

Installation, use and contents: [README](../../README.md). Options, roles and hooks: [configuration guide](../guides/configuration.md); problems: [troubleshooting guide](../guides/troubleshooting.md). Repo rules: [AGENTS.md](../../AGENTS.md). Tests in a real session: [run-session guide](../guides/run-session.md).

## Architecture

| Component | Responsibility | Depends on |
|---|---|---|
| `plugins/core/skills/` | The flow (coordinate, scope, implement, review, close, delegate) and the rules the other skills consult (workflow, Git, documentation, tests, readability, security, observability) | `workflow-conventions` for the plan contract |
| `plugins/operations/`, `data/`, `performance/`, `security/`, `quality/`, `automation/` | The six domain plugins, installed on demand next to the core (logging, resilience, archiving, benchmarks, audits, process automation, kit maintenance); `plugins/unlisted/` holds skills no plugin registers | `plugins/core/skills/` |
| `plugins/dotnet/` | The optional .NET stack plugin: companions of core and domain skills, plus the author's own C# conventions | The core and domain skills it complements |
| `plugins/core/agents/` | The Claude Code executors `implementer`, `reviewer` and `researcher`, with their permissions | The flow skills |
| `plugins/core/hooks/` | Start the session, keep the state when compacting and draw the progress band | `sh`; the band, Claude Code's plugin module (`plugins/core/hooks/plan-progress.tsx`) |
| `scripts/` | Validate the skills and run scenarios in a real session | PowerShell 7 (`pwsh`) |

Reasoning: a rule lives in a single skill and the others name it, so changing it means touching a single place; the orchestrator delegates implementation and review to separate executors so that whoever fixes is not whoever approves.

## Sources and decisions

- The core skills in `plugins/core/skills/`, `plugins/quality/skills/diagnose-bug`, `plugins/core/hooks/hooks.json`, `plugins/core/hooks/session-start.sh` and `plugins/core/hooks/pre-compact.sh`, read on 2026-12-17.
- There is no ADR of the kit in the repo; the reasons that are not in the skills stay pending.

---

Last updated: 2026-12-14. Last verified: 2026-12-14, against the repo's skills and hooks on `main`.
