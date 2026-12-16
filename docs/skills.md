# Kit skills

This page is the only one that lists every skill of `cazul-ai` and draws the flow meant for using them. The other pages link to it instead of repeating it.

`scripts/check-skills.ps1` keeps it current: it fails if a skill has no row, if a row names a skill that does not exist or if an arrow of the diagram has no backing in the skills themselves.

## Index

- [The flow](#the-flow)
- [Folder flow](#folder-flow)
- [Folder conventions](#folder-conventions)
- [Folder analysis](#folder-analysis)
- [Folder communication](#folder-communication)
- [Folder meta](#folder-meta)

## The flow

The work cycle goes from `coordinator` to `close-task`, with `review-changes` and `implement-task` repeating until no blockers are left. The other flow skills hang from that cycle. Convention skills are not drawn: almost all the others consult them.

```mermaid
flowchart LR
    C[coordinator] --> SC[scope-change]
    C --> SP[start-project]
    C --> CO[continuity]
    C --> SY[sync-setup]
    C --> DW[delegate-work]
    DW --> RQ[research-question]
    SC --> DB[diagnose-bug]
    SC --> ID[interview-decisions]
    SC --> DS[design-solution]
    SP --> DS
    SC --> IT[implement-task]
    IT --> RC[review-changes]
    RC -->|blockers| IT
    IT --> VR[verify-running-app]
    RC --> CT[close-task]
    CT --> RE[retrospective]
    RE --> WS[write-skill]
```

The diagram shows when one skill leads to another, not who triggers it: that is in the `Called by` column of the tables.

## Folder flow

The work cycle, from coordinating to closing.

| Skill | What it is for | Called by |
|---|---|---|
| `close-task` | Closes a stage or a plan with current evidence and a review without blockers | both |
| `continuity` | Keeps `.cazul/state.md` current to resume between sessions | both |
| `coordinator` | Entry point: recognizes the context, recovers `.cazul/` and picks the next skill | both |
| `delegate-work` | Delegates a role (implement, review or research) to the configured executor and supervises the delivery | another skill |
| `design-solution` | Designs with the human, piece by piece and before the code, the glossary, data model, contracts and sensitive calculations of a change | another skill |
| `implement-task` | Implements an authorized scope with tests and a local commit | both |
| `interview-decisions` | Agrees on decisions with a recoverable interview proportionate to risk | another skill |
| `research-question` | Investigates a read-only question and returns a conclusion with evidence | another skill |
| `review-changes` | Reviews the commits with a separate agent and separates blockers from suggestions | both |
| `scope-change` | Investigates and scopes a change in an existing app until it has verifiable scope and a risk level | both |
| `start-project` | Defines a new application, compares architectures and creates the minimal runnable base | both |
| `verify-running-app` | Verifies in the running app what tests do not prove and records the evidence in the plan | both |

## Folder conventions

Rules the other skills consult.

| Skill | What it is for | Called by |
|---|---|---|
| `archive-and-purge` | Designs archiving, purging and restoring of old data: entity map and cascades, delete method per tool, batches and tests; it never authorizes a delete | another skill |
| `background-jobs-conventions` | Rules for background work: workers, scheduled jobs and in-memory queues, with orderly shutdown, one run at a time, failures and tests | another skill |
| `changelog-conventions` | Maintains `CHANGELOG.md` with the changes consumers see | both |
| `code-readability` | Readability and language criteria for code, tests, queries and configuration | another skill |
| `datetime-conventions` | Rules for code that reads the clock, converts zones, stores dates or schedules by clock time: injectable clock, explicit zone, what is stored and how it is tested | another skill |
| `dependency-conventions` | Decides, records, updates and removes the project's external dependencies with the human's approval, in `docs/dependencies.md` | another skill |
| `design-principles` | Decides how much design is worth it and where each piece goes per the project structure | another skill |
| `diagram-conventions` | Chooses the format and view of a diagram by where it is read and the question it answers | another skill |
| `documentation-conventions` | Chooses, writes and maintains documentation: README, analysis, ADR, Technical Design, guides and diagrams | both |
| `domain-modeling-conventions` | Places business rules in the model that owns them and keeps model, validation and persistence consistent | another skill |
| `git-conventions` | The kit's Git rules: branches, commits, staging, push and PRs | another skill |
| `ground-rules` | Common quality and safety floor for every kit agent, delegated ones included | another skill |
| `logging-conventions` | Rules for the logs of the code you touch: messages that tell the path, structured fields, correlation, levels and how to test them | another skill |
| `observability-baseline` | Minimum observability every app ships with to production: logs to stdout with correlation, errors reported to a person, health and readiness, watched jobs and dependencies, external check, each with its test | another skill |
| `plan-conventions` | Contract of the plan and its files: mode, tasks, estimates, log, review, summary and templates | another skill |
| `resilience-recovery` | Designs or reviews how an operation with persistent effects recovers from interruptions, unknown results and repeats | another skill |
| `security-baseline` | Minimum security every app ships with, by surface, with each control's exposure and the negative test that proves it | another skill |
| `technical-design-conventions` | Writes and maintains the domain glossary, Technical Design, architecture, data model, contracts and rules | another skill |
| `testing-conventions` | Writes or reviews readable, isolated unit tests | another skill |
| `workflow-conventions` | Contract of the flow: change types, risk, statuses, adversarial review, glossary and plan checker | another skill |

## Folder analysis

Bug diagnosis and audits.

| Skill | What it is for | Called by |
|---|---|---|
| `assess-application-maturity` | Assesses whether an app is ready for production and what it lacks | both |
| `audit-logging` | Audits whether an app's logs let someone rebuild its flows and proposes improvements | both |
| `audit-performance` | Diagnoses slowness or high resource use in a flow and prepares measurable improvements | both |
| `audit-security` | Audits the security of a flow and builds a remediation plan | both |
| `benchmark-performance` | Designs and runs a repeatable performance measurement, or compares two versions, with baseline and variation | both |
| `diagnose-bug` | Finds the cause of a bug, without fixing it, with a command that reproduces it | both |
| `improve-test-coverage` | Measures test coverage, raises it to a requested target or verifies a threshold in CI: what the number means, what to cover first by risk and how to deliver baseline and result | both |

## Folder communication

Deliverables for business.

| Skill | What it is for | Called by |
|---|---|---|
| `create-business-slides` | Creates a short HTML presentation explaining to business the value of technical improvements | the human |

## Folder meta

Improving the kit and the environment.

| Skill | What it is for | Called by |
|---|---|---|
| `retrospective` | Analyzes the latest sessions or closed plans and proposes improvements to the environment | the human |
| `sync-setup` | Brings `.cazul/` up to date with the kit templates | both |
| `write-skill` | Creates a new skill or simplifies an existing one so it is short and modular | the human |

Last updated: 2026-12-14.
