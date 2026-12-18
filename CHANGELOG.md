# Changelog

Notable changes to the kit are documented here. It follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [SemVer](https://semver.org/spec/v2.0.0.html):

- MAJOR: a skill is renamed or deleted, or a shared format (plan, statuses, IDs) changes.
- MINOR: a new skill or a new rule.
- PATCH: adjustments that do not change how the kit is used.

## [Unreleased]

### Fixed

- The start hook failed on Linux, where `sh` is dash: the stack-plugin check used bash arrays and process substitution, so the hook stopped with a syntax error and printed nothing after it (setup notices, language, state after a compaction). It is POSIX sh again, and the hook tests check that both hooks parse under dash.

## [2.0.0] - 2026-12-17

### Breaking

- The kit is now a core plugin plus domain plugins from the same marketplace. Install the core with `/plugin install cazul-ai@cazul-ai`; a domain skill needs its plugin installed, otherwise `/cazul-ai:<skill>` no longer exists. The core is `plugins/core` (21 skills).
- Merged skills (use the new place):
  - `cazul-ai:continuity` and `cazul-ai:interview-decisions` → `cazul-ai:coordinator` («Continuity», «Interview»); the `state.md` template moved to `coordinator`, the interview template to `workflow-conventions`.
  - `cazul-ai:plan-conventions` → `cazul-ai:workflow-conventions` («Mode», «Plan files»), with every plan template in its `assets/`.
  - `cazul-ai:diagram-conventions` → `cazul-ai:technical-design-conventions` («Diagrams»).
  - `cazul-ai:git-conventions` → `cazul-ai:ground-rules` («Git»).
- Skills that moved to a domain plugin (same name, new plugin):
  - `cazul-ai-operations`: `audit-logging`, `logging-conventions`, `resilience-recovery`, `background-jobs-conventions`, `datetime-conventions`.
  - `cazul-ai-data`: `archive-and-purge`.
  - `cazul-ai-performance`: `audit-performance`, `benchmark-performance`.
  - `cazul-ai-security`: `audit-security`.
  - `cazul-ai-quality`: `assess-application-maturity`, `changelog-conventions`, `diagnose-bug`, `improve-test-coverage`, `verify-running-app`.
  - `cazul-ai-automation`: `retrospective`, `write-skill`.
- `create-business-slides` is no longer in the marketplace (kept in `plugins/unlisted/`).
- Finding IDs (`SEC-01`, `LOG-01`, `PERF-01`, `MAT-01`) do not change. Stack skills that name a merged skill must point to the new one.
- To update: run `claude plugin update cazul-ai@cazul-ai`, install the domains you use, then `sync-setup`.

### Added

- Stack plugin `cazul-ai-dotnet`: ten optional .NET skills, nine companions of a core or domain skill (each names its base skill and plugin) plus `dotnet-conventions`, the author's opinionated C#/.NET view, to adopt, adapt or leave out. A `Stack:` row in the domain map lists it; the start hook reads those rows and asks to offer an uninstalled stack plugin once when the project matches (a new stack is one more row, no core code). The validator checks each `Stack:` row and ignores throwaway `plugins/.eval-*` builds.
- Option «How the kit starts» (`start_mode`): `auto` (default, as before) or `manual`, where the start hook adds nothing and the human types `/coordinator` or any kit skill; after a compaction or resume both bring back the key sections of `state.md`, and in `manual` only in repos with `.cazul/` (the compaction hook is silent elsewhere). The README and site explain it with the three install scopes (`user`, `project`, `local`).
- `write-skill`: a stack skill goes in that stack's plugin (`plugins/<stack>/`); core and domain skills never depend on a stack.
- README and site rework: install and domains first, images for domains, flow and the with/without measurement (run 65), animated domain cards.
- Six domain plugins registered in `.claude-plugin/marketplace.json`: `cazul-ai-operations`, `cazul-ai-data`, `cazul-ai-performance`, `cazul-ai-security`, `cazul-ai-quality`, `cazul-ai-automation`. `cazul-ai-operations` is recommended for any backend app.
- `technical-design-conventions` is shorter (9.9k → 5.9k characters): what each document holds and the contract rules moved to files read when writing that document; the glossary and the Technical Design offer stay in the skill.
- Configuration guide: the orchestrating session needs effort `medium` or higher (measured on Opus: `low` skips scoping and the question shape).
- `automate-process` (`cazul-ai-automation`): turns a work process a person does by hand into skills. It interviews, marks risky steps (production read-only, confirm other writes, no credentials in skills), agrees a closing check and an output template, proposes the split, hands the writing to `write-skill` (default `~/.claude/skills/`) and tries the result with the person.
- Domain map in `coordinator` (`assets/domains.md`): which topic belongs to which plugin. When the plugin is missing, `coordinator` suggests `/plugin install cazul-ai-<domain>@cazul-ai` and never installs it.
- Real-session eval case `domain-suggest`: a slowness request with no domain plugin installed must end in the suggestion, not in the agent auditing it itself.
- Validator rules (`scripts/check-skills.ps1`) for the multi-plugin layout: a core file may not name a skill outside the core except in the domain map and the skills-by-touch table; each plugin's manifest lists exactly its skill folders; every marketplace source exists.

### Changed

- `design-solution` designs a new component or a changed boundary inside a change, recording it in `architecture.md`; `start-project` no longer has that path and keeps only the app with no architecture or with drift.
- `scope-change` triggers on any requested change (add, change or fix), not only when asked to scope or plan it, so type, risk and the open decisions are settled before code.
- `coordinator` classifies type and risk before implementing any change; only Low goes Direct, and a change that touches a contract, data or security, or leaves a decision open, goes through `scope-change` even if not asked to scope it. A security or data-loss issue is Critical, and a request to fix or change something does not approve its plan. An added optional parameter or error response counts as a contract change, and the plan file is written before asking for approval.
- The start hook tells the session to load `coordinator` before the first action on any request, no longer repeats the delegation rule, and groups its setup warnings (version, sizes, unattended mode, compaction settings) under one header: raised once in a work reply, never appended to an unrelated answer.
- `coordinator` is shorter (10.7k → 7.6k characters): the first-run memory setup, unattended mode, `project.md` maintenance, resuming from `state.md`, the findings and delivery shapes and project skills moved to files it opens only when needed, so every request reads less. The outcome question, asked with a round, counts within its 5 questions.
- `workflow-conventions` is shorter: its plan-vocabulary glossary moved to a file read only when writing or showing a plan, so classifying a change's risk reads half as much.
- `scope-change` lets the orchestrator estimate a one-task plan with no open decisions itself (same fields and history reads); larger drafts still go to the researcher.
- `continuity`: on resuming, work committed after the saved state goes to review (`review-changes`) before any more code.
- `start-project` opens its first reply with «first I prepare the proposal and the plan», and each ask is one decision with options; on the first turn the setup line counts as one ask, leaving 4 numbered questions, and nothing else is asked. The start hook's setup notices go at the end of the reply, after its content and questions.
- `start-project` asks at most 5 questions per round, the topics others depend on first, and the first-run setup questions (`coordinator`) go in one line instead of a numbered round.
- `close-task` checks that each criterion's evidence proves it: it reads the criterion against the code and its test, and a case the code breaks or no test asserts leaves it unmet, even if ticked.
- `coordinator` has literal shapes for what it shows the human: the classification line (type, risk, mode, reason), each question (title and problem, options with the recommended one first, a `Consequence:` line, a worked example for a calculation), findings of an audit or diagnosis, and the delivery when a job ends. `interview-decisions`, `scope-change` and the audits name them instead of describing them; `scope-change` no longer repeats the round shape.
- Rules now live in a skill loaded when they are needed: the skills to load by what a change touches moved from `implement-task` to `ground-rules` (the reviewer has it too), the estimate history reads from `scope-change` to `research-question`, and the `${user_config}` fallback is one `ground-rules` rule instead of six copies.
- Sections used only sometimes moved to files read when needed: implementation supervision, parallel implementers and the `agent-routing.json` format (`delegate-work`); plan checker detail and unattended mode (`workflow-conventions`); analysis and backlog rules (`documentation-conventions`); property-based tests and coverage and mutation (`testing-conventions`).
- `write-skill` covers adding or changing a rule (search where it already lives, keep it in its owner), merging skills that always load together, a literal block for replies with fixed parts, rules needed at a fixed step in a skill already loaded then, rerunning the skill's evals, and a cap of about 6,000 characters per `SKILL.md`.
- `audit` (phase 1-2 merge of the four audits) is split again into `audit-security`, `audit-logging`, `audit-performance` and `assess-application-maturity`, one per domain plugin.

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
