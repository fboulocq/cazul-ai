# Changelog

Notable changes to the kit are documented here. It follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [SemVer](https://semver.org/spec/v2.0.0.html):

- MAJOR: a skill is renamed or deleted, or a shared format (plan, statuses, IDs) changes.
- MINOR: a new skill or a new rule.
- PATCH: adjustments that do not change how the kit is used.

## [Unreleased]

## [1.3.0] - 2026-12-16

### Added

- The Pages site has a favicon: the wordmark's «c» and its blue hyphen.
- `sync-setup` checks the kit's published version first: if the marketplace has a newer one than the installed, it stops and gives the update command and a new session before comparing templates.
- `technical-design-conventions` skill: domain glossary, Technical Design, architecture, data model, contracts and rules docs, moved out of `documentation-conventions`.
- `diagram-conventions` skill: chooses a diagram's format and view by where it is read and the question it answers, in the chat or a document.
- `design-solution` draws a draft ERD in the chat when presenting the data piece, with new or changed entities marked as a proposal.
- `audit-performance` lists what runs at the same time on the same data (process, trigger, frequency, reads, writes, what protects it), with a concurrency view in `diagram-conventions`.
- `interview-decisions` asks first what the human wants to reach when the goal is unclear; unattended mode stops there.
- `ground-rules`: remove the imports, variables and functions your change left unused; flag dead code that was already there.
- `sync-setup` proposes turning off project MCP servers used only now and then (`disabledMcpjsonServers`) and the claude.ai connectors when unused (`disableClaudeAiConnectors`), so subagents start with less context.

### Changed

- `documentation-conventions` is narrower: README, analysis, ADR, guides and backlog. The skills that named it for the Technical Design, glossary, architecture, data model, contracts, rules or diagrams now name `technical-design-conventions` or `diagram-conventions`.
- The keys-only ERD opens `docs/technical-design/data-model.md`; the Technical Design index links it.
- The Technical Design offer accepts «not now»: noted as `later`, with a backlog item when the project keeps one, and offered again. In an existing project it may start partial and grow with each change.
- `ground-rules` owns when to draw: if the human does not follow, or you explain the same thing twice, switch to a diagram or a worked example. The start hook's brevity line says so.

## [1.2.0] - 2026-12-15

### Added

- `sync-setup` «Plugins» step also offers denying `AskUserQuestion` in `.claude/settings.local.json` (on by default, the human can decline), so questions come in prose with options and a recommendation.
- Plans record each task's executor run time (harness `duration_ms`) in an optional `Time` field of `Implemented`; `summary.md` shows it per task and summed per stage and in total, and `check_plan.ps1` validates its format.
- Project site on GitHub Pages (`site/`, English and Spanish), deployed from `main` by `.github/workflows/pages.yml`; the plugin's `homepage` points to it.

### Changed

- The `PreCompact` hook also asks the compaction summary to keep the request in progress when there is no plan, the human's dated constraints and approvals from the chat, uncommitted changes and background work still running.
- Subagents (`implementer`, `reviewer`, `researcher`) no longer get tools they never use (artifacts, scheduling, worktrees, plan mode, asking the human, claude.ai connectors; `LSP` too for reviewer and researcher), cutting their first-turn context by about 14k tokens; project MCP tools and `Skill` stay.
- `close-task` suggests continuing in a new session after closing, since `state.md` is current and a long session rereads its whole context on every call.

### Fixed

- The progress band drops a subagent row when its agent ends without reporting (killed, failed or a refused report), instead of keeping it forever.
- The progress band no longer stays on a plan whose status is Closed or Discarded, even when `.cazul/state.md` still links its `plan.md`.
- `continuity` keeps `.cazul/state.md` from going stale: a closed plan is linked by its `summary.md`, `state.md` is also rewritten after publishing, and Resume rewrites it from Git when they disagree.

## [1.1.1] - 2026-12-15

### Added

- Uninstall guide (`docs/guides/uninstall.md`), linked from the README.
- Social preview card (`docs/assets/social-preview.png`) and drawn wordmark header (`docs/assets/wordmark.png`), rendered from HTML by `scripts/render-images.ps1`.

### Changed

- README, in English and Spanish: new header and opening, and a real criterion from the kit's own plan quoted with its evidence.
- README images: the coast image and the five highlight icons were removed; the wordmark replaces them.
- Plugin and marketplace metadata: description now matches the README opening, `homepage` added, and keywords are searchable.

## [1.1.0] - 2026-12-14

### Added

- Checks on every pull request and push to `main` (GitHub Actions job `checks`): kit validator, plan checker, hook and run-session tests, plugin validation and the progress band tests.
- `CODEOWNERS`: every change asks for the maintainer's review.
- Project backlog (`docs/backlog.md`): work left for later (out of scope, declined suggestions, accepted risks) is kept in one file with stable IDs instead of getting lost in closed plans; the kit asks once whether to create it, `close-task` adds and clears its items, and `scope-change` reads it.
- Unattended mode: the agent advances approved plans while you are away, never approving a plan itself. Two switches must agree: the plugin option `unattended` (`off`, `local`, `branch`; default `off`) and an `Unattended:` line in `.cazul/state.md` that only you set. It records adjustments inside the plan and provisional changes (a criterion, a scope piece) for you to confirm, and stops that step at model, data, contract or security changes, new dependencies, `main`, merge, tag, publish and deploy (full list in `workflow-conventions`, «Unattended mode»), while independent tasks go on. With `branch` it may also push the plan branch and open its PR, never `main`. Before you leave, `coordinator` checks permissions, keep-awake and the pending decisions, and at session start the hook warns if the option and the `state.md` line differ.

### Changed

- Shorter README, in English and Spanish, with five highlights and a diagram of how a session flows; options, agent roles, hooks and troubleshooting moved to guides in `docs/guides/`.
- README, in English and Spanish: a note that delegating and reviewing costs more than a single session, and a list of signs the kit is working.

### Fixed

- `design-solution`: skipping the design for one change no longer depends on the Spanish word «rápido»; any request to skip it works.
- `documentation-conventions`: the README template uses a placeholder for the banner path instead of a file the kit no longer ships.
- Plan checker: a plan in the pre-1.0 Spanish format gets a message saying the format is not supported and to rewrite it with the template, instead of only the generic first-section error.

## [1.0.0] - 2026-12-14

Initial public release.

### Added

- Claude Code plugin `cazul-ai`, installed from the `fboulocq/cazul-ai` marketplace.
- 41 stack-agnostic skills:
  - `flow/` (12): the work cycle, from `coordinator` and `scope-change` through `implement-task`, `review-changes` and `verify-running-app` to `close-task`, with project memory in `.cazul/` so work resumes between sessions.
  - `conventions/` (18): design, readability, domain modeling, tests, documentation, Git, changelog, dependencies, dates, logging, background jobs, resilience, archiving, plans and workflow, plus security and observability baselines.
  - `analysis/` (7): bug diagnosis, test coverage, benchmarks and audits of logging, performance, security and application maturity.
  - `communication/` (1): business slides that explain technical results.
  - `meta/` (3): retrospectives, `.cazul/` setup sync and writing skills.
- Implementer, reviewer and researcher agents, with the models of each role chosen per repo in `.cazul/agent-routing.json`.
- `SessionStart` and `PreCompact` hooks, a progress band above the prompt and the optional Mentor output style.
- Plugin options for review timing, adversarial review, test strategy (`tdd` or `after`), design stage, mutation testing, autocompact, parallel tasks and the progress band.
- README in English and Spanish.
