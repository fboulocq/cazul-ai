# Unattended mode: the kit keeps working while the human is away

## Status

- **Status:** Closed
- **Type · Risk · Mode:** FEATURE · Moderate · One pass
- **Created · Approved · Closed · Updated:** 2026-12-14 · 2026-12-14 — chat · 2026-12-14 · 2026-12-14
- **Origin:** direct request
- **Summary:** [summary.md](summary.md)

## Problem

When the human leaves, the orchestrator stops at every question, even ones it could answer with its own recommendation. A night of work becomes one task and a pending question. The human wants it to advance as far as it can, decide what it may and leave a short list of what only they can decide.

**Found while investigating** ([research](research/unattended-mode.md)):

- Today the flow waits for the human at about 25 points. Some of them the orchestrator could decide; others are human-only.
- After approval, `Decisions` is frozen (`conventions/plan-conventions/assets/plan.md:5`). The coordinator forbids approving its own decisions (`flow/coordinator/SKILL.md:59`).
- The kit already reads userConfig options in skills (`${user_config.…}`) and in hooks (`CLAUDE_PLUGIN_OPTION_*`). The plan checker does not parse `Decisions` bullets.

## Solution

- **The switch.** A userConfig option `unattended` = `off | local | branch` (default `off`), plus a `- **Unattended:**` line in `state.md`. It runs only when both are on. The SessionStart hook warns when they differ.
- **The rule, in `workflow-conventions` («Unattended mode»).** It defines:
  - what the orchestrator decides, with three levels: `🤖` adjustment, provisional `⏳` change, stop;
  - the stop list;
  - what it does at a stop;
  - what is checked when switching it on.
- **The plan format, in `plan-conventions`.** The `🤖` line, and the provisional `⏳` line with its own commit. It is the one exception to frozen `Decisions`.
- **The flow skills apply it.**
  - `coordinator` runs the loop.
  - `scope-change` recommends One pass.
  - `interview-decisions`, `review-changes`, `close-task`, `delegate-work` and `implement-task` decide or stop per the rule.
  - `git-conventions` gets the `branch` exception: push the plan branch and open a PR, never `main`.
  - `verify-running-app` and `dependency-conventions` name their stops.
- **Docs.** The configuration guide, README pair, CHANGELOG and Technical Design.

## Decisions

- ✅ Rule owner `workflow-conventions`, plan format `plan-conventions` — because one rule lives in one skill and the workflow skill already owns statuses and risk — orchestrator, 2026-12-14
- ✅ What happens at a stop:
  - the task becomes `Blocked`;
  - the stage gets a `Needs from human` line, or a `⏳` decision is recorded;
  - one `🔴` line goes to `state.md`;
  - it keeps working the independent tasks;
  - it spends no quota on the stopped step.
  
  Because the human finds everything possible done, and a short list of what waits for them — human, 2026-12-14 · [round 1](interview.md#round-1)
- ✅ It runs only when both the userConfig and the `state.md` line are on; the hook warns on a mismatch. `branch` pushes the plan branch and opens a PR, with an explicit exception in `git-conventions`, never on `main`. This repo stays `local` — because userConfig is per install, and a work repo must not inherit it — human, 2026-12-14 · [round 1](interview.md#round-1)
- ✅ When the two switches differ (e.g. `local` and `branch`), the mode is off — because it is the safest reading and matches the hook — human, 2026-12-14 · [review F01](review.md#s03--round-1)
- ✅ Three levels for a change at night:
  - **Adjustment inside the promise:** `🤖`, and it keeps going.
  - **Change to the promise** (a criterion, a scope piece, the polish task): provisional. It records `⏳` with the reason and implements it in its own commit; the dependent tasks keep going. The stage review and close wait for the human: ✅ keeps it, a refusal reverts the commit and redoes the dependent tasks.
  - **Model, data, contracts or security:** it stops.
  
  Because it must always advance as far as it can, without approving its own contract changes — human, 2026-12-14 · [round 2](interview.md#round-2)
- ✅ With unattended on in the project, `scope-change` recommends One pass, so the human approves the whole plan and it can run alone. A Staged plan stops at each stage round — because the stage round approves criteria — human, 2026-12-14 · [round 2](interview.md#round-2)
- ✅ The stop list:
  - **Always stops:**
    - push to main, merge, tag, publish, deploy;
    - new dependencies, shared resources;
    - weakening security, accepting deferred risk;
    - a model, data or contract change;
    - real sessions (quota);
    - deleting data;
    - a branch switch with uncommitted changes.
  - **Provisional:** a criterion or scope change, the polish task.
  - **Checked when switching it on, never at night:** permission rules, sync-setup, first-run memory questions.
  
  Because these are irreversible, external, costly or human-only — human, 2026-12-14 · [round 2](interview.md#round-2)
- ✅ One review at the end of the plan — because the stages are mostly skill text, as in the backlog plan — orchestrator, 2026-12-14

## Stages

### S01 — The switch and the rule exist ✓

- **Review:** at the end

- [x] **AC01 — Rule in one owner**
  When an agent needs to know what unattended mode may decide → The system must give, in `workflow-conventions` «Unattended mode»: the three levels, the stop list, what it does at a stop and what is checked when switching it on → And the glossary must hold its terms.
  Tested in `scripts/check-skills.ps1`, `test_check_plan.ps1` and the review of the skill text · Evidence: `conventions/workflow-conventions/SKILL.md:139-171` · commit 3e26926

- [x] **AC02 — The switch**
  When the human sets `unattended` and the `state.md` line → The system must treat the mode as on only if both are on (default `off`) → And `continuity` must keep the line in its template.
  Tested in `.claude-plugin/plugin.json` (`claude plugin validate .`) and the continuity skill text · Evidence: `.claude-plugin/plugin.json:118-124`, `flow/continuity/SKILL.md:21`, switch defined at `workflow-conventions:143` · commit 51c7698

- [x] **AC03 — The orchestrator runs it**
  When unattended is on → The system must check the permission rules, keep-awake and `Needs from human` when the coordinator switches it on → And advance every task of approved plans, deciding or stopping per the rule, without approving a plan.
  Tested in the coordinator skill text · Evidence: `flow/coordinator/SKILL.md:40-41,60` · commit 4839c56

- [x] [T01 — Unattended rule in workflow-conventions](tasks/T01-unattended-rule.md) · 51k / 76-92k
- [x] [T02 — Switch: userConfig and state line](tasks/T02-switch-userconfig-and-state.md) · 50k / 76-92k
- [x] [T03 — Coordinator runs unattended](tasks/T03-coordinator-runs-unattended.md) · 46k / 76-92k

### S02 — The flow decides or stops by the rule ✓

- **Review:** at the end

- [x] **AC04 — Plan records its decisions**
  When the orchestrator decides unattended → The system must write in the plan a `🤖` line for an adjustment, or a provisional `⏳` line with its commit for a change to the promise → And these must be the only changes allowed in a frozen `Decisions`.
  Tested in the plan and log template text; `test_check_plan.ps1` passes · Evidence: `conventions/plan-conventions/assets/plan.md:5-6`, `assets/log.md:4` · commit 9204772

- [x] **AC05 — Plans made to run alone**
  When a change is scoped with unattended on → The system must recommend One pass in `scope-change` → And `interview-decisions` must answer a question with its recommendation and `🤖` only inside an approved plan, never a stage round or a deferred risk.
  Tested in the scope-change and interview-decisions skill text · Evidence: `flow/scope-change/SKILL.md:27`, `flow/interview-decisions/SKILL.md:16,30` · commit b3346a5

- [x] **AC06 — Review and close respect provisional work**
  When a stage has a provisional `⏳` → The system must hold its review and close until the human's ✅ or refusal (a refusal reverts the commit) → And the polish task must go provisional, Suggestions must stay in `review.md`, and close-task must never add a deferred risk to the backlog without a human yes.
  Tested in the review-changes and close-task skill text · Evidence: `flow/review-changes/SKILL.md:100-101`, `flow/close-task/SKILL.md:18,33` · commit 8bf36ea

- [x] **AC07 — Executors and publishing stop where they must**
  When an implementer finds a model or contract change, a new dependency, a data deletion or a branch switch with uncommitted changes → The system must stop that task and continue the independent ones → And `branch` mode may push the plan branch and open a PR, never touching `main`.
  Tested in the delegate-work, implement-task, git-conventions, verify-running-app and dependency-conventions skill text · Evidence: `flow/delegate-work/SKILL.md:53,56`, `flow/implement-task/SKILL.md:22,96`, `conventions/git-conventions/SKILL.md:45` (`3054cef`) · commit c1622d8

- [x] [T04 — Plan format for unattended decisions](tasks/T04-plan-format.md) · 50k / 76-92k
- [x] [T05 — Scope and interview for unattended](tasks/T05-scope-and-interview.md) · 51k / 76-92k
- [x] [T06 — Review and close with provisional work](tasks/T06-review-and-close.md) · 53k / 76-92k
- [x] [T07 — Executors stop by the rule](tasks/T07-executors-stop.md) · 55k / 76-92k
- [x] [T08 — Branch mode and other stops](tasks/T08-branch-mode-and-stops.md) · 49k / 65-80k

### S03 — The kit shows and documents it ✓

- **Review:** round 2 · no blockers → [review](review.md#s03--round-2)

- [x] **AC08 — Hook warns on mismatch**
  If the userConfig `unattended` and the `state.md` line differ → The system must print, from the SessionStart hook, one warning line naming both values → And print nothing when they match or both are off.
  Tested in `hooks/test-hooks.ps1` · Evidence: `hooks/test-hooks.ps1` unattended scenarios (10) · commit 2f01442

- [x] **AC09 — Docs**
  When the feature ships → The system must describe it in the configuration guide, README pair, CHANGELOG and Technical Design.
  Tested in `scripts/check-skills.ps1` and reading the docs · Evidence: configuration guide, `README.md:180`, `README.es.md:180`, `CHANGELOG.md:16`, `processes.md:28` (`d239cce`) · commit 2f01442

- [x] [T09 — Hook mismatch warning](tasks/T09-hook-mismatch-warning.md) · 70k / 130-150k
- [x] [T10 — Docs for unattended mode](tasks/T10-docs.md) · 62k / 55-70k
- [x] [T11 — Off when the switches differ](tasks/T11-switches-differ.md) · 44k / 50-65k
- [x] [T12 — Polish from the final review](tasks/T12-polish.md) · 66k / 60-80k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 892-1089k |
| Reviews | 150-170k |
| Orchestrator and runs | 60-90k |
| Reserve | 120-150k |
| Total | 1222-1499k |

- **Reviews:** one at the end, with a likely second round, since the plan touches a hook with tests and ~12 skills.
- **Reserve:** covers a glossary fix (the backlog plan needed 44k).
- **Not counted:** a real unattended session, ~50k of quota. It is not planned.
- **Caveat:** the backlog plan's rule tasks came in at 50-59k against 76-92k estimated.

## Risks

- **It approves its own contract:** contract changes are provisional and block the stage review and close until the human answers; model, data and contract changes stop.
- **A permission prompt stalls it at night:** the rules are checked when switching it on (coordinator).
- **It spends quota unattended:** real sessions always stop. Implementers follow the per-task cap.

## Out of scope

- A token budget per unattended run — later, if quota becomes a problem
- Running real unattended sessions to prove it — they spend quota; the human decides at close
