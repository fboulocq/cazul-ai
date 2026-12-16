# Diagrams, a smaller documentation skill and leaner subagents

## Status

- **Status:** Closed
- **Type · Risk · Mode:** CHANGE · Moderate · One pass
- **Created · Approved · Closed · Updated:** 2026-12-16 · 2026-12-16 — chat · 2026-12-16 · 2026-12-16
- **Origin:** direct request
- **Summary:** [summary.md](summary.md)

## Problem

The human approved the design of a whole data model without ever seeing a diagram: the ERD lives only in a Technical Design that a new user is never likely to accept, and no skill draws while the model is being agreed. `documentation-conventions` (221 lines, 11 sections, 21 assets) carries three jobs, so a chat that only needs the diagram rules loads all of it. Performance audits do not ask what else runs at the same time, the diagram trigger contradicts itself across three skills, an unclear goal goes straight to scoping, and a subagent in a project with a large MCP server starts at ~45k tokens before its first tool.

**Found while investigating** ([research](research/scope.md)):

- `conventions/documentation-conventions/SKILL.md:119`: the ERD is mandatory only inside the Technical Design; PuntoExtremo has no `docs/technical-design/index.md`, so its approved data model never had one.
- Diagram trigger with three owners: `documentation-conventions/SKILL.md:183` («without waiting to be asked»), `ground-rules/SKILL.md:34` («only when the human asks»), `coordinator/SKILL.md:36`.
- `analysis/audit-performance/SKILL.md:22,29`: concurrency is one surface row, with no inventory of the processes that share data.
- No kit rule on code a change leaves unused (grep for unused, dead, leftover: empty).
- Turnearte implementer T45 transcript: first context 44.7k before any tool; the deferred tool list is 57 KB, mostly `mcp__dokploy__*` (a project `.mcp.json` server) and claude.ai connectors named `mcp__<uuid>__*`, which the agents' `mcp__claude_ai_*` exclusion does not match. It never read `plan.md` whole.

## Solution

- Split `documentation-conventions` into three skills, keeping its name: `technical-design-conventions` (glossary, Technical Design, architecture, data model and contracts, rules) and `diagram-conventions` (formats, views, examples); every caller names the new owner.
- The keys-only ERD moves to the top of `data-model.md`; `design-solution` draws it as a draft in the chat while the model is agreed, also for a change in an existing project.
- The Technical Design offer gains «not now» (a backlog item) beside «never», and grows section by section in an existing project.
- `audit-performance` lists what runs at the same time on the same data, with a concurrency view in `diagram-conventions`.
- `ground-rules` owns the diagram trigger and the rule on code a change leaves unused; the start hook's brevity line carries the trigger to every session.
- `interview-decisions` asks for the intended outcome first when the goal is unclear.
- `sync-setup` offers to turn off rarely used project MCP servers and unused claude.ai connectors.

## Decisions

- ✅ Split keeping the name `documentation-conventions`, so no skill is renamed (MINOR) — because renaming breaks its users — human, 2026-12-16
- ✅ The ERD lives at the top of `docs/technical-design/data-model.md` (keys and relationships only) and the Technical Design links it; `design-solution` draws a draft in the chat when presenting the data piece: touched entities and their direct neighbors, new or changed ones marked as a proposal — because the human must see the model before approving it, with or without a Technical Design — human, 2026-12-16
- ✅ `audit-performance` gets a «What runs at the same time» table (process, trigger, frequency, reads, writes, what protects it; «load pending» without data) and the view row lives in `diagram-conventions` — because one rule lives in one skill — human, 2026-12-16
- ✅ The diagram trigger lives in `ground-rules`, «Brevity», and the start hook's brevity line names it; `coordinator` and `diagram-conventions` point to it — because the hook line is the only text every session carries — human, 2026-12-16
- ✅ `ground-rules`, «Scope»: remove what your change left unused (imports, variables, functions); dead code that was already there is flagged, not removed; no stack example — human, 2026-12-16
- ✅ Context trimming in `sync-setup` and the implementer's preload — because a large project MCP server costs every subagent ~10k — human, 2026-12-16
- ✅ The split goes expand–contract: create the two skills, trim the old one, then move the callers — because it is a wide refactor (skill `plan-conventions`) — orchestrator, 2026-12-16
- ✅ One review for S01 with a second round, and one review at the end for S02-S06 — because S01 touches ~25 files and the rest is skill text — orchestrator, 2026-12-16
- ✅ «Not now» for the Technical Design is a new value `later (BL-NN, YYYY-MM-DD)` in the `project.md` template beside `declined`, and the offer adds a backlog item when the project keeps one — because a user who does not know the Technical Design would lose it for good — human, 2026-12-16
- ✅ The outcome question of `interview-decisions` is an open question (no options or recommendation), an explicit exception, asked once before step 1; in unattended mode the work stops there — because options would presume the goal — human, 2026-12-16
- ✅ Branch `feat/sync-setup-published-version` is committed and merged into this one before S06 — because S06 edits the same `meta/sync-setup/SKILL.md` — human, 2026-12-16
- ✅ The implementer's lighter preload is dropped to the backlog — because it saves ~1-1.5k per implementer at a cost of 60-80k plus review — human, 2026-12-16

## Stages

### S01 — Documentation rules split into three skills

- **Review:** round 1 · no blockers → [review](review.md#s01--round-1)

- [x] **AC01 — Two new skills hold the moved rules**
  When an agent needs the Technical Design, data model, contracts, rules or glossary → The system must find them in `technical-design-conventions` → And the diagram formats, views and examples in `diagram-conventions`, each with its assets.
  Tested in `scripts/check-skills.ps1` and reading both skills · Evidence: check-skills, test-check-skills and plugin validate OK; [review](review.md#s01--round-1) · commit `2610b78`

- [x] **AC02 — documentation-conventions keeps only general writing**
  When an agent loads `documentation-conventions` → The system must hold Markdown, facts and proposals, Analysis, ADR, Backlog and their assets only → And name the two new skills for the rest, without links into their folders.
  Tested in `scripts/check-skills.ps1` (rule 5) and `grep` of moved section names · Evidence: check-skills, test-check-skills and plugin validate OK; [review](review.md#s01--round-1) · commit `135618a`

- [x] **AC03 — Every caller names the new owner**
  When any skill, agent, hook, doc or scenario cites a moved section → The system must name the skill that now owns it → And `.claude-plugin/plugin.json`, `docs/skills.md`, `AGENTS.md` and `CHANGELOG.md` list the new skills.
  Tested in `grep -rn "documentation-conventions" .` against the moved section names, `claude plugin validate .` and `scripts/test-check-skills.ps1` · Evidence: check-skills, test-check-skills and plugin validate OK; [review](review.md#s01--round-1) · commit `88dae94`

- [x] [T01 — Create technical-design-conventions](tasks/T01-create-technical-design-conventions.md) · 60k / 60-80k
- [x] [T02 — Create diagram-conventions](tasks/T02-create-diagram-conventions.md) · 25k / 50-65k
- [x] [T03 — Trim documentation-conventions](tasks/T03-trim-documentation-conventions.md) · 15k / 60-80k
- [x] [T04 — Register the new skills](tasks/T04-register-new-skills.md) · 21k / 50-65k
- [x] [T05 — Flow skills name the new owners](tasks/T05-flow-skills-name-new-owners.md) · 21k / 60-75k
- [x] [T06 — Other callers name the new owners](tasks/T06-other-callers-name-new-owners.md) · 21k / 50-65k
- [x] [T07 — CHANGELOG for the split](tasks/T07-changelog-for-the-split.md) · 20k / 46-50k

### S02 — The data model is seen while it is agreed

- **Review:** at the end

- [x] **AC04 — ERD on top of the data model**
  When `data-model.md` is written → The system must open it with a Mermaid `erDiagram` of entities, keys and relationships only → And the Technical Design must link it instead of holding its own.
  Tested in the `data-model.md` and `technical-design.md` templates and `conventions/workflow-conventions/assets/test_check_plan.ps1` · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `c4c9174`

- [x] **AC05 — Draft ERD in the design stage**
  When `design-solution` presents the data piece → The system must draw a draft ERD in the chat with the touched entities and their direct neighbors → And mark new or changed entities as a proposal.
  Tested in the `design-solution` skill text · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `ab1103a`

- [x] **AC06 — Technical Design can wait**
  If the human answers «not now» to the Technical Design offer → The system must record `later` with a backlog item when the project keeps one → And in an existing project the Technical Design grows with the sections each change touches.
  Tested in the `technical-design-conventions`, `scope-change` and `project-template.md` text; `tests/sessions/design-decline` expected still holds · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `8a48a65`

- [x] [T08 — ERD on top of the data model](tasks/T08-erd-on-top-of-data-model.md) · 45k / 50-65k
- [x] [T09 — Draft ERD in design-solution](tasks/T09-draft-erd-in-design-solution.md) · 10k / 50-65k
- [x] [T10 — Technical Design later and progressive](tasks/T10-technical-design-later-and-progressive.md) · 25k / 80-100k

### S03 — Performance audits see concurrency

- **Review:** at the end

- [x] **AC07 — What runs at the same time**
  When `audit-performance` traces a flow that shares data or resources → The system must list each process with its trigger, frequency, reads, writes and what protects it → And draw it with the concurrency view of `diagram-conventions`.
  Tested in the `audit-performance` and `diagram-conventions` text · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `ca948d7`

- [x] [T11 — Concurrency inventory in audit-performance](tasks/T11-concurrency-inventory.md) · 10k / 55-70k

### S04 — Diagrams when the human does not follow, and no orphans

- **Review:** at the end

- [x] **AC08 — Diagram trigger in every session**
  If the human says they do not understand, or the agent explains the same thing twice → The system must switch to a diagram or a worked example → And the start hook's brevity line must say so.
  Tested in `hooks/test-hooks.ps1` and the `ground-rules` text · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `7b44391`

- [x] **AC09 — Unused code from the change is removed**
  When a change leaves imports, variables or functions unused → The system must remove them → And flag dead code that was already there without removing it.
  Tested in the `ground-rules` text · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `7e3eaff`

- [x] [T12 — ground-rules owns diagrams and orphans](tasks/T12-ground-rules-diagrams-and-orphans.md) · 40k / 60-75k
- [x] [T13 — Hook brevity line names diagrams](tasks/T13-hook-brevity-line.md) · 30k / 70-90k

### S05 — An unclear goal is asked first

- **Review:** at the end

- [x] **AC10 — Outcome before scope**
  If the human wants something but the goal is unclear → The system must ask what they want to reach before scoping or interviewing → And stop there in unattended mode.
  Tested in the `interview-decisions`, `scope-change` and `coordinator` text · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `4a9a19b`

- [x] [T14 — Outcome question in interview-decisions](tasks/T14-outcome-question.md) · 40k / 60-80k

### S06 — sync-setup trims what subagents load

- **Review:** round 1 · 1 blocker, fixed → [review](review.md#s06--round-1)
- [x] **AC11 — sync-setup trims project MCP servers and connectors**
  When `sync-setup` reviews plugins → The system must also propose turning off project MCP servers used only now and then (`disabledMcpjsonServers` in `.claude/settings.local.json`) → And `ENABLE_CLAUDEAI_MCP_SERVERS=false` when the claude.ai connectors are unused.
  Tested in the `sync-setup` text, checked against the Claude Code docs in the final review · Evidence: check-skills, test-hooks, test_check_plan and plugin validate OK; [review](review.md#s06--round-1) · commit `f2982e5`

- [x] [T15 — sync-setup trims MCP servers and connectors](tasks/T15-sync-setup-trims-mcp.md) · 40k / 60-80k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 861-1105k |
| Reviews | 300-340k |
| Orchestrator and runs | 100-140k |
| Reserve | 120-160k |
| Total | 1381-1745k |

Floor 46k (lowest real task in the last 3 summaries); factors from «Learnings» applied per task kind. The S01 review counts a second round, since it changes many skills. Optional real sessions (`design-new-project`, `design-decline`, `sync-setup`, ~51k each) are not counted: they need the human's yes for the quota.

## Risks

- **A stale reference survives the split:** the validator does not catch moved section names; S01 ends with a `grep` of each one.
- **Executors read the cached kit, not the repo:** each assignment gives the repo paths and asks to load `write-skill` with the Skill tool.
- **CRLF or eaten backslashes from shell edits:** the orchestrator checks `git ls-files --eol` and the diff of each task.

## Out of scope

- A validator rule for stale section references — a checker change costs ~130-150k; the S01 `grep` covers it now.
- Coupling through shared data (a client reading another app's tables) in `design-principles` — not asked yet.
- The implementer preloading only the executor part of `implement-task` — ~1-1.5k per implementer against 60-80k plus review; goes to the backlog at close.
- Splitting `security-baseline` per surface — small saving per task, not measured.
