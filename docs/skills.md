# Kit skills

This page is the only one that lists every skill of `cazul-ai` and draws the flow meant for using them. The other pages link to it instead of repeating it.

Skills are grouped by plugin: the core `cazul-ai` and the domain plugins, each installed on its own (`/plugin install <plugin>@cazul-ai`). `scripts/check-skills.ps1` keeps it current: it fails if a skill has no row, if a row names a skill that does not exist or if an arrow of the diagram has no backing in the skills themselves.

## Index

- [The flow](#the-flow)
- [Core: cazul-ai](#core-cazul-ai)
- [Domain: cazul-ai-operations](#domain-cazul-ai-operations)
- [Domain: cazul-ai-data](#domain-cazul-ai-data)
- [Domain: cazul-ai-performance](#domain-cazul-ai-performance)
- [Domain: cazul-ai-security](#domain-cazul-ai-security)
- [Domain: cazul-ai-quality](#domain-cazul-ai-quality)
- [Domain: cazul-ai-automation](#domain-cazul-ai-automation)
- [Stack: cazul-ai-dotnet](#stack-cazul-ai-dotnet)
- [Unlisted](#unlisted)

## The flow

The work cycle goes from `coordinator` to `close-task`, with `review-changes` and `implement-task` repeating until no blockers are left. The other flow skills hang from that cycle. Convention skills are not drawn: almost all the others consult them. `diagnose-bug`, `verify-running-app`, `retrospective` and `write-skill` belong to domain plugins; the `coordinator` suggests the plugin when it is missing.

```mermaid
flowchart LR
    C[coordinator] --> SC[scope-change]
    C --> SP[start-project]
    C --> SY[sync-setup]
    C --> DW[delegate-work]
    DW --> RQ[research-question]
    SC --> DB[diagnose-bug]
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

## Core: cazul-ai

Installed with `/plugin install cazul-ai@cazul-ai`. The work cycle and the rules every app needs.

| Skill | What it is for | Called by |
|---|---|---|
| `close-task` | Closes a stage or a plan with current evidence and a review without blockers | both |
| `coordinator` | Entry point: recovers `.cazul/` and `state.md`, picks the next skill, runs the interviews and keeps the state current | both |
| `delegate-work` | Delegates a role (implement, review or research) to the configured executor and supervises the delivery | another skill |
| `design-solution` | Designs with the human, piece by piece and before the code, the glossary, data model, contracts and sensitive calculations of a change | another skill |
| `implement-task` | Implements an authorized scope with tests and a local commit | both |
| `research-question` | Investigates a read-only question and returns a conclusion with evidence | another skill |
| `review-changes` | Reviews the commits with a separate agent and separates blockers from suggestions | both |
| `scope-change` | Investigates and scopes a change in an existing app until it has verifiable scope and a risk level | both |
| `start-project` | Defines a new application, compares architectures and creates the minimal runnable base | both |
| `sync-setup` | Brings `.cazul/` up to date with the kit templates | both |
| `code-readability` | Readability and language criteria for code, tests, queries and configuration | another skill |
| `dependency-conventions` | Decides, records, updates and removes the project's external dependencies with the human's approval, in `docs/dependencies.md` | another skill |
| `design-principles` | Decides how much design is worth it and where each piece goes per the project structure | another skill |
| `documentation-conventions` | Chooses, writes and maintains documentation: README, analysis, ADR, guides and backlog | both |
| `domain-modeling-conventions` | Places business rules in the model that owns them and keeps model, validation and persistence consistent | another skill |
| `ground-rules` | Common quality, safety and Git floor (branch, commit, push, PR) for every kit agent, delegated ones included | another skill |
| `observability-baseline` | Minimum observability every app ships with to production: logs to stdout with correlation, errors reported to a person, health and readiness, watched jobs and dependencies, external check, each with its test | another skill |
| `security-baseline` | Minimum security every app ships with, by surface, with each control's exposure and the negative test that proves it | another skill |
| `technical-design-conventions` | Writes and maintains the domain glossary, Technical Design, architecture, data model, contracts, rules and diagrams | both |
| `testing-conventions` | Writes or reviews readable, isolated unit tests | another skill |
| `workflow-conventions` | Contract of the flow and the plan: change types, risk, mode, statuses, plan files and templates, adversarial review, glossary and plan checker | another skill |

## Domain: cazul-ai-operations

`/plugin install cazul-ai-operations@cazul-ai`. Backend operations.

| Skill | What it is for | Called by |
|---|---|---|
| `audit-logging` | Audits whether the logs of a flow let someone rebuild what happened and proposes improvements | both |
| `background-jobs-conventions` | Rules for background work: workers, scheduled jobs and in-memory queues, with orderly shutdown, one run at a time, failures and tests | another skill |
| `datetime-conventions` | Rules for code that reads the clock, converts zones, stores dates or schedules by clock time: injectable clock, explicit zone, what is stored and how it is tested | another skill |
| `logging-conventions` | Rules for the logs of the code you touch: messages that tell the path, structured fields, correlation, levels and how to test them | another skill |
| `resilience-recovery` | Designs or reviews how an operation with persistent effects recovers from interruptions, unknown results and repeats | another skill |

## Domain: cazul-ai-data

`/plugin install cazul-ai-data@cazul-ai`. Data lifecycle.

| Skill | What it is for | Called by |
|---|---|---|
| `archive-and-purge` | Designs archiving, purging and restoring of old data: entity map and cascades, delete method per tool, batches and tests; it never authorizes a delete | another skill |

## Domain: cazul-ai-performance

`/plugin install cazul-ai-performance@cazul-ai`. Slow flows and measurements.

| Skill | What it is for | Called by |
|---|---|---|
| `audit-performance` | Diagnoses slowness or high resource use in a flow and prepares measurable improvements | both |
| `benchmark-performance` | Designs and runs a repeatable performance measurement, or compares two versions, with baseline and variation | both |

## Domain: cazul-ai-security

`/plugin install cazul-ai-security@cazul-ai`. Security audit.

| Skill | What it is for | Called by |
|---|---|---|
| `audit-security` | Audits the security of a flow in any stack and builds a remediation plan | both |

## Domain: cazul-ai-quality

`/plugin install cazul-ai-quality@cazul-ai`. Maturity, coverage, bugs, verification and changelog.

| Skill | What it is for | Called by |
|---|---|---|
| `assess-application-maturity` | Assesses whether an app is ready for production and what it lacks, and hands off the gaps | both |
| `changelog-conventions` | Maintains `CHANGELOG.md` with the changes consumers see | both |
| `diagnose-bug` | Finds the cause of a bug, without fixing it, with a command that reproduces it | both |
| `improve-test-coverage` | Measures test coverage, raises it to a requested target or verifies a threshold in CI: what the number means, what to cover first by risk and how to deliver baseline and result | both |
| `verify-running-app` | Verifies in the running app what tests do not prove and records the evidence in the plan | both |

## Domain: cazul-ai-automation

`/plugin install cazul-ai-automation@cazul-ai`. Improving the kit and the environment.

| Skill | What it is for | Called by |
|---|---|---|
| `automate-process` | Interviews a person about a repetitive work process, marks risky steps, proposes the skill split and tries the result with them | the human |
| `retrospective` | Analyzes the latest sessions or closed plans and proposes improvements to the environment | the human |
| `write-skill` | Creates a new skill or simplifies an existing one so it is short and modular | the human |

## Stack: cazul-ai-dotnet

`/plugin install cazul-ai-dotnet@cazul-ai`. Optional .NET stack pack; each companion is used together with its base skill.

| Skill | What it is for | Called by |
|---|---|---|
| `dotnet-archive-and-purge` | .NET companion to `archive-and-purge` (EF Core, SQL Server) | both |
| `dotnet-audit-logging` | .NET companion to `audit-logging` (ILogger, Serilog) | both |
| `dotnet-audit-security` | .NET companion to `audit-security` (ASP.NET Core, EF Core, Secret Manager) | both |
| `dotnet-background-services` | .NET companion to `background-jobs-conventions` (BackgroundService, PeriodicTimer, Channel) | both |
| `dotnet-benchmark-performance` | .NET companion to `benchmark-performance` (BenchmarkDotNet or a BCL harness) | both |
| `dotnet-conventions` | The author's opinionated C#/.NET conventions (explicit types, vertical layout, sealed, versioning, EF Core) | both |
| `dotnet-datetime-conventions` | .NET companion to `datetime-conventions` (TimeProvider, DateTimeOffset, datetime2) | both |
| `dotnet-improve-test-coverage` | .NET companion to `improve-test-coverage` (coverlet, Cobertura) | both |
| `dotnet-logging-conventions` | .NET companion to `logging-conventions` (ILogger, Serilog) | both |
| `dotnet-testing-conventions` | .NET companion to `testing-conventions` for xUnit and Moq | both |

## Unlisted

Not registered in the marketplace; kept in `plugins/unlisted/`.

| Skill | What it is for | Called by |
|---|---|---|
| `create-business-slides` | Creates a short HTML presentation explaining to business the value of technical improvements | the human |

Last updated: 2026-12-17.
