# Project backlog for work left for later

## Status

- **Status:** Closed
- **Type · Risk · Mode:** FEATURE · Moderate · One pass
- **Created · Approved · Closed · Updated:** 2026-12-14 · 2026-12-14 — chat · 2026-12-14 · 2026-12-14
- **Origin:** direct request
- **Summary:** [summary.md](summary.md)

## Problem

Work left for later has no home that outlives a plan. It is scattered over the plan's `Out of scope`, the summary's `Left for other work` and `Accepted limits`, declined review Suggestions, accepted deferred risks and chat-only pending items; when the plan closes it leaves the working view, and `state.md` is rewritten, not accumulated. Two baselines say «record what is left for later» without saying where.

**Found while investigating** ([research](../../../.cazul/research/backlog.md)):

- `conventions/plan-conventions/assets/summary.md:58-60`: `Left for other work` is read only by `meta/retrospective`.
- `flow/review-changes/SKILL.md:99`: a declined polish task has no destination.
- `conventions/security-baseline/SKILL.md:25`, `conventions/observability-baseline/SKILL.md:16`: «left for later» with no destination.
- `BL-` has no collisions in the repo.

## Solution

- A `docs/backlog.md` per project, offered once; its rule and template live in `documentation-conventions`.
- `close-task` writes it, `coordinator` and `scope-change` read it, the baselines and the review name it as the destination, `sync-setup` offers it to existing projects.
- The kit adopts it for itself, with its first item.

## Decisions

- ✅ Owner skill `documentation-conventions` (rule and template); `close-task` writes, `coordinator` and `scope-change` read — because it already owns the `docs/` templates and one rule lives in one skill — human, 2026-12-14
- ✅ The file opens with a `Next ID: BL-NN` line; done or dropped items are deleted (history in Git and CHANGELOG) and IDs are never reused — because the counter must survive an empty file — human, 2026-12-14
- ✅ Asked once with the memory question; a refusal is `no backlog (declined YYYY-MM-DD)` and is not offered again; with no backlog, close-task lists the pending items in the chat — because it follows the Technical Design precedent and nothing is lost — human, 2026-12-14
- ✅ What enters: out of scope worth doing, declined review Suggestions, accepted deferred risks (the decision stays in the plan, the item links it), baseline controls left for later; never blockers, missing mandatory controls or unconfirmed hypotheses; audit findings linked with the analysis path — because the backlog holds open work, not decisions, and audit IDs restart per analysis — human, 2026-12-14
- ✅ close-task adds items without asking and lists them in the close report, and deletes the items the plan resolved — because the human already accepted the file, and unattended mode cannot ask — human, 2026-12-14
- ✅ Content in `Docs language`, labels in English — because it is a document people read (skill `ground-rules`, «Language») — orchestrator, 2026-12-14
- ✅ One review at the end of the plan — because the stages change text only and a review per stage would cost ~400k against ~160k — orchestrator, 2026-12-14

## Stages

### S01 — Every project can have a backlog

- **Review:** at the end

- [x] **AC01 — Rule and template**
  When an agent must record work for later → The system must give, in `documentation-conventions`, the file, the `Next ID` line, the item line format, what enters and what never does → And a template in its `assets/`.
  Tested in `scripts/check-skills.ps1` and the review of the skill text · Evidence: `scripts/check-skills.ps1` OK; final review [review](review.md#s03--round-1) · commit `4e4cfeb`

- [x] **AC02 — New project asked once**
  When the coordinator creates `.cazul/` → The system must ask for the backlog in the same question as the memory → And record `- **Backlog:**` in `project.md`, never asking again.
  Tested in the coordinator skill text and `tests/sessions/language-*` expected · Evidence: coordinator text; `tests/sessions/language-*` expected; `scripts/test-run-session.ps1` OK · commit `29f97fe`

- [x] **AC03 — Existing project asked once**
  If an existing `project.md` has no `Backlog` line → The system must offer it in `sync-setup`, with the file's confirmation, once.
  Tested in `tests/sessions/sync-setup` (real session, with the human's yes for the quota) · Evidence: [run.md](run.md#session-2026-12-14) · commit `34976f2`

- [x] [T01 — Backlog rule and template](tasks/T01-backlog-rule-and-template.md) · 57k / 76-92k
- [x] [T02 — Coordinator asks and reads the backlog](tasks/T02-coordinator-asks-and-reads.md) · 57k / 76-92k
- [x] [T03 — sync-setup offers the backlog](tasks/T03-sync-setup-offers-backlog.md) · 49k / 50-70k

### S02 — Work left for later lands in the backlog

- **Review:** at the end

- [x] **AC04 — close-task writes it**
  When a plan closes with work worth doing later → The system must add one item per piece with the next ID, link it from the summary, delete the items the plan resolved → And list them in the close report, or in the chat when the project has no backlog.
  Tested in the close-task skill text and the summary template · Evidence: close-task text and summary template; final review · commit `63372ad`

- [x] **AC05 — Baselines name it**
  When a baseline control is left for later → The system must record it in the backlog with its risk.
  Tested in the security-baseline and observability-baseline skill text · Evidence: baseline texts; final review · commit `fd92823`

- [x] **AC06 — Review, retrospective and plan name it**
  When a polish task is declined, a retrospective compares pending work, or a plan writes `Out of scope` → The system must point to the backlog for work worth doing later.
  Tested in the review-changes, retrospective and plan template text; `test_check_plan.ps1` passes · Evidence: skill texts; `test_check_plan.ps1` OK (375) · commit `b567807`

- [x] **AC07 — Scope reads it, state never holds it**
  When a change is scoped → The system must check the backlog for overlapping items → And never copy backlog items into `state.md`.
  Tested in the scope-change and continuity skill text · Evidence: skill texts; final review · commit `2289cf1`

- [x] [T04 — close-task writes the backlog](tasks/T04-close-task-writes-backlog.md) · 50k / 76-92k
- [x] [T05 — Baselines name the backlog](tasks/T05-baselines-name-backlog.md) · 50k / 60-80k
- [x] [T06 — Review, retrospective and plan name the backlog](tasks/T06-review-retro-plan-name-backlog.md) · 47k / 90-120k
- [x] [T07 — scope-change reads, continuity excludes](tasks/T07-scope-change-reads-continuity-excludes.md) · 51k / 80-100k

### S03 — The kit uses its own backlog

- **Review:** round 1 · no blockers → [review](review.md#s03--round-1)

- [x] **AC08 — Kit adopts it**
  When the feature ships → The system must document it in the Technical Design, README and CHANGELOG → And the kit's own `docs/backlog.md` must hold its first item.
  Tested in `scripts/check-skills.ps1`, `conventions/workflow-conventions/assets/test_check_plan.ps1` and reading the docs · Evidence: `check-skills.ps1` and `test_check_plan.ps1` OK; `docs/backlog.md` holds BL-01 · commit `a3f3d13`

- [x] [T08 — The kit adopts its backlog](tasks/T08-kit-adopts-backlog.md) · 59k / 90-120k
- [x] [T09 — Polish: review suggestions F01-F03](tasks/T09-polish-review-suggestions.md) · 48k / 40-60k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 638-826k |
| Reviews | 150-170k |
| Orchestrator and runs | 60-90k |
| Reserve | 120-150k |
| Total | 968-1236k |

No closed plan in this repo, so no floor from summaries; estimates use the per-kind factors in «Learnings». The reserve covers a second review round over many skills. Optional real sessions (sync-setup and the three language scenarios, ~51k each) are not counted: they need the human's yes for the quota.

## Risks

- **Two homes for the same item:** the plan keeps the exclusion and the decision; the backlog keeps only the open item and links them.
- **The backlog grows unread:** coordinator and scope-change read it; done items are deleted.

## Out of scope

- A hook that prints the backlog at session start — reading depends on the skills; reconsider if items are missed.
- Migrating existing summaries' `Left for other work` into backlogs — no migrations (release decision).
- Unattended mode — its own plan; it will use the backlog for what it leaves for later.
