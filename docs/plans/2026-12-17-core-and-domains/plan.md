# Split the kit into a core plugin and domain plugins

## Status

- **Status:** Closed
- **Type · Risk · Mode:** CHANGE · Moderate · Staged
- **Created · Approved · Closed · Updated:** 2026-12-17 · 2026-12-17 — chat · 2026-12-18 · 2026-12-18
- **Origin:** [kit rethink](../../../.cazul/research/kit-rethink.md)
- **Summary:** [summary.md](summary.md)

## Problem

The kit ships 37 skills as one plugin, in folders by kind (`flow/`, `conventions/`, `analysis/`, `meta/`, `communication/`) that are hard to browse. Its measured value sits in a small path (scope, interview, design, plan, delegated tasks, close, memory), while audits, benchmarks and authoring skills are rarely or never loaded in the human's projects. Popular kits show 5-7 visible steps; cazul-ai shows everything at once.

**Found while investigating:**

- Evals (Sonnet, 21 cases): 90% with kit vs 66% without; the gain is in routing, interview, design, plan and close; audits, reviews and diagnosis gain nothing (`evals/RUNS.md`, runs 46-51).
- Real use in 6 projects (29 sessions): ~2,000 by-touch loads in implementers (code-readability 463, testing 459, security-baseline 324), ~100 flow loads, ~20 loads of audits, changelog, write-skill, verify-running-app and archive-and-purge; benchmark, coverage, slides, retrospective and diagram-conventions never loaded (`.cazul/research/kit-rethink.md`).
- `.claude-plugin/marketplace.json` already exists and can list several plugins.
- Hypothesis: a core-only plugin keeps the suite near 90%; S02 measures it before the domains are built.

## Solution

- One repo, one marketplace, several plugins under `plugins/`: `core` (published as `cazul-ai`) and one per domain (`cazul-ai-operations`, `-data`, `-performance`, `-security`, `-quality`, `-automation`).
- Core: flow `coordinator`, `start-project`, `scope-change`, `design-solution`, `implement-task`, `review-changes`, `close-task`; internal `delegate-work`, `research-question`, `dependency-conventions`, `sync-setup`; contracts and quality `workflow-conventions`, `technical-design-conventions` (absorbs `diagram-conventions`), `ground-rules` (absorbs `git-conventions`), `testing-conventions`, `code-readability`, `design-principles`, `domain-modeling-conventions`, `security-baseline`, `observability-baseline`, `documentation-conventions`; plus agents, hooks and output style.
- Domains: operations (`logging-conventions`, `resilience-recovery`, `datetime-conventions`, `background-jobs-conventions`, logging audit), data (`archive-and-purge`), performance (performance audit, `benchmark-performance`), security (security audit), quality (`improve-test-coverage`, `diagnose-bug`, `verify-running-app`, maturity assessment, `changelog-conventions`), automation (`write-skill`, `retrospective`; later `automate-process`); `create-business-slides` stays a loose skill in its own folder, unregistered until a domain fits it.
- `audit` is split again into one audit skill per domain.
- `coordinator` keeps a short map from request topics to domains and, when the domain plugin is missing, names it with its install command; the human installs it.

## Decisions

- ✅ Core plus installable domains instead of one «extras» plugin — because each domain answers a different need and the agent can suggest it — human, 2026-12-17
- ✅ Order: restructure and build the core, measure it, then build the domains — because the core must prove it holds the value before anything else moves — human, 2026-12-17
- ✅ `security-baseline` and `observability-baseline` stay in core — because every app, front or back, needs them — human, 2026-12-17
- ✅ `audit` is split again, one per domain — because each audit lives in its domain plugin — human, 2026-12-17
- ✅ Core skill list as in Solution — because it covers what the evals and the projects show as value, and keeps by-touch quality rules — human, 2026-12-17
- ✅ Operations is a domain, suggested first for any backend — because its conventions are used a lot in backend apps but not in every app — orchestrator, accepted by the human, 2026-12-17
- ✅ The authoring domain becomes automation, reserved for `automate-process` (BL-10), built in its own plan — because it needs its own interview, design and eval — human, 2026-12-17
- ✅ No commits until the human decides; the restructure goes on top of the uncommitted phase 1-2 work — because the human asked to commit only at the end — human, 2026-12-17
- ✅ The agent never installs a plugin — because installing changes the human's setup — orchestrator, 2026-12-17

## Stages

### S01 — The core plugin lives in its own folder and validates alone ✓

- **Review:** round 1 · no blockers left → [review](review.md#s01--round-1)

- [x] **AC01 — Core validates alone**
  When the kit validator and `claude plugin validate` run on `plugins/core` → The system must pass → And no core skill names a skill outside core except through the domain map.
  Tested in `scripts/check-skills.ps1` and `claude plugin validate plugins/core` · Evidence: «✔ 35 skills without problems», «✔ Validation passed», planted-reference scenario in `scripts/test-check-skills.ps1` · commit `uncommitted`

- [x] **AC02 — Hooks and plan checker unchanged**
  When a session starts in a project with the core installed → The system must print the same hook context as before → And the plan checker keeps its scenarios green.
  Tested in `hooks/test-hooks.ps1` and `test_check_plan.ps1` · Evidence: `test-hooks.ps1` exit 0, `test-run-session.ps1` 67 OK, «OK: 385 scenarios» · commit `uncommitted`

- [x] [T01 — Move the core into plugins/core](tasks/T01-move-the-core-into-plugins-core.md) · 109k / 90-130k
- [x] [T02 — Fold diagram and git conventions into core skills](tasks/T02-fold-diagram-and-git-conventions.md) · 46k / 60-90k
- [x] [T03 — Validator and tests for the multi-plugin layout](tasks/T03-validator-and-tests-for-the-multi-plugin-layout.md) · 46k / 70-100k

### S02 — The core alone keeps the measured value ✓

- **Review:** at the end

- [x] **AC03 — Core holds the suite**
  When the 21-case suite runs kit-only with the core plugin on Sonnet → The system must average at least 88% → And no case drops more than 15 points from its last kit-arm result unless `evals/RUNS.md` explains it.
  Tested in `evals/RUNS.md` · Evidence: run 52 in [RUNS.md](../../../plugins/core/evals/RUNS.md), 91% average, new-project-idea drop explained · commit `uncommitted`

- [x] [T04 — Measure the core on the suite](tasks/T04-measure-the-core-on-the-suite.md) · 30k / 40-60k

### S03 — Domain plugins install on demand ✓

- **Review:** round 1 · 2 blockers fixed → [review](review.md#s03--round-1)

- [x] **AC04 — Coordinator suggests a missing domain**
  When a request touches a domain whose plugin is not installed → The system must name the plugin and its install command and wait for the human → And it must not install it.
  Tested in a new eval case `domain-suggest` · Evidence: run 53 domain-suggest 100% (3/3) · commit `uncommitted`

- [x] **AC05 — Installed domains load by touch**
  When a domain plugin is installed next to the core → The system must validate it and load its skills by touch as today.
  Tested in `scripts/check-skills.ps1` and `claude plugin validate plugins/<domain>` · Evidence: `claude plugin validate` passed for the six domains, «✔ 38 skills without problems»; install-and-list not run (agent never installs) · commit `uncommitted`

- [x] [T05 — Split audit into one skill per domain](tasks/T05-split-audit-into-one-skill-per-domain.md) · 67k / 80-120k
- [x] [T06 — Domain plugin manifests and marketplace](tasks/T06-domain-plugin-manifests-and-marketplace.md) · 30k / 60-90k
- [x] [T07 — Coordinator domain map and suggest case](tasks/T07-coordinator-domain-map-and-suggest-case.md) · 31k / 60-90k

### S04 — Readers see the core path and the domains ✓

- **Review:** round 1 · no blockers → [review](review.md#s04--round-1)

- [x] **AC06 — Docs show core and domains**
  When a reader opens the README, `README.es.md`, the site or `docs/skills.md` → The system must show the core path and each domain with its install command → And `CHANGELOG.md` records 2.0.0 as Breaking.
  Tested in `scripts/check-skills.ps1` (`docs/skills.md` rows) and reading the pages · Evidence: README/README.es domain table, CHANGELOG 2.0.0 Breaking, review S04 no blockers · commit `uncommitted`

- [x] [T08 — Docs, CHANGELOG and version](tasks/T08-docs-changelog-and-version.md) · 82k / 80-120k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 540-800k |
| Reviews | 150-250k |
| Orchestrator and runs | 100-150k |
| Reserve | 100-150k |
| Total | 890-1350k |

Eval runs are apart: S02 reads about 8-16M cache tokens (3 or 6 runs per case) and the `domain-suggest` case about 1M. The reserve covers broken links after the moves and a second review round, since the stages change validators and many skills.

## Risks

- **Installed users break:** the plugin keeps the name `cazul-ai` and moves its source; 2.0.0 is Breaking and the CHANGELOG says how to update and which domains to add.
- **Core skills point to moved skills:** T03 makes the validator fail on any core reference outside core.
- **The core loses value:** S02 measures it before the domains are built; a drop sends a skill back to core.
- **Eval spend:** S02 first runs 3 runs per case and reports tokens before the full 6.

## Out of scope

- Opus measurement — the human left it for the very end.
- Shrinking the by-touch loads in implementers (the real token cost) — its own change after this one; goes to the backlog.
- The `automate-process` skill (BL-10, [idea](../../../.cazul/research/automate-process.md)) — its own plan after this one, in the automation domain.
- Pointing the human's `dotnet-*` user skills to the new audits — they live outside this repo; done right after T05.
