# Summary — Project backlog for work left for later

- **Plan:** [plan.md](plan.md)
- **Closed:** 2026-12-14
- **Type · Risk:** FEATURE · Moderate

## What was done

Projects that use the kit can keep a backlog, `docs/backlog.md`. It holds work left for later, one line per item, each with a stable `BL-NN` ID. The kit offers it once, alongside the memory question or through `sync-setup`. `close-task` adds and deletes items without asking, and `scope-change` and `coordinator` read it. Before this, that work was lost in the «Left for other work» section of closed summaries. The kit adopts the backlog itself; its first item is BL-01.

## Decisions

| Decision | Why | Source |
|---|---|---|
| Owner `documentation-conventions`; `close-task` writes, `coordinator` and `scope-change` read | It already owns the `docs/` templates; one rule lives in one skill | [plan](plan.md#decisions) · human, 2026-12-14 |
| `Next ID: BL-NN` line; done items deleted, IDs never reused | The counter must survive an empty file | [plan](plan.md#decisions) · human, 2026-12-14 |
| Asked once; refusal `no backlog (declined YYYY-MM-DD)`; with no backlog, pending items go to the chat | Technical Design precedent; nothing is lost | [plan](plan.md#decisions) · human, 2026-12-14 |
| What enters and what never enters (blockers, missing mandatory controls, hypotheses) | The backlog holds open work, not decisions | [plan](plan.md#decisions) · human, 2026-12-14 |
| `close-task` adds items without asking | The human already accepted the file; unattended mode cannot ask | [plan](plan.md#decisions) · human, 2026-12-14 |
| Content in `Docs language`, labels in English | It is a document people read | [plan](plan.md#decisions) · orchestrator, 2026-12-14 |
| One review at the end | Text-only stages; ~160k against ~400k for a review per stage | [plan](plan.md#decisions) · orchestrator, 2026-12-14 |
| Polish task T09 for F01-F03, including `interview-decisions`, outside the plan | Recorded human approval in chat | [review](review.md#s03--round-1) · human, 2026-12-14 |

## Discarded

| What | Why | Source |
|---|---|---|
| Template `Next ID: BL-01` next to a sample `BL-01` item | The counter must point past the last ID used | [T01](tasks/T01-backlog-rule-and-template.md) · orchestrator, 2026-12-14 |
| Template value `` `docs/backlog.md` `` as a literal option | The glossary test reads `\|` values as terms; it became a `<file, usually docs/backlog.md>` placeholder | [T02](tasks/T02-coordinator-asks-and-reads.md) · orchestrator, 2026-12-14 |
| «A control that applies is never left for later» in the baselines | It contradicted «Backlog»; reworded to «a missing control the exposure requires is a blocker» | [T05](tasks/T05-baselines-name-backlog.md) · orchestrator, 2026-12-14 |

## Contract changes

- **S03:** polish task T09 added after the final review (Suggestions F01-F03); `Size` Tasks 598-766k → 638-826k — human, 2026-12-14

## What changed in the model

None.

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| The glossary test (`glossary-covers-flow-templates`) failed after adding a line to `project-template.md` | A new `project.md` field also needs its glossary row in `workflow-conventions`; estimate it with the template task | the process |
| Skill-text tasks that only name a rule cost 47-59k against 76-92k estimated | The «pure skill-text» factor overestimates tasks that add one or two reference sentences | the process |
| The Skill tool serves the plugin cache, which predates the plan; implementers had to read repo copies | Assignments for kit skills must say to read the repo copy of the changed rule | a tool |
| The research report cited the wrong line (`documentation-conventions:59`) | Open each researcher location before copying it into a task | the process |
| An implementer's `test-run-session.ps1` failed from a bash without coreutils on its PATH | Run the runner tests in the orchestrator before trusting a failure | a tool |

## Accepted limits

- The real `language-*` sessions were not re-run after T09; only the offline runner tests prove their expected text.

## Left for other work

- [BL-02](../../backlog.md) Run the real `language-*` sessions to confirm the coordinator records the `Backlog` line

## How it went

- **Stages:** 3, 9 implementer assignments (8 sonnet, 1 haiku for the glossary row) and 1 review
- **Interview:** 1 round, 5 decisions approved
- **Review:** 1 round at the end (opus · low), 0 blockers, 4 Suggestions (F04 fixed by the orchestrator, F01-F03 in T09)
- **Tests:** `check-skills.ps1`, `test_check_plan.ps1` (375), `test-run-session.ps1`, `test-hooks.ps1`; 1 real session ([run](run.md)), 41 s, 36,425 + 277,382 cache read
- **Orchestrator:** Claude Code · opus
- **Count:** tasks 468k + glossary fix 44k + review 70k = 582k
- **Estimate vs actual:**

  | Task | Estimate | Actual | Deviation | Locations |
  |---|---|---|---|---|
  | T01 rule and template | 76-92k | 57k | -19k (-25 %) | 0 outside, 0 wrong |
  | T02 coordinator | 76-92k | 57k | -19k (-25 %) | 0 outside, 1 wrong |
  | T03 sync-setup | 50-70k | 49k | -1k (-2 %) | 0 outside, 0 wrong |
  | T04 close-task | 76-92k | 50k | -26k (-34 %) | 0 outside, 0 wrong |
  | T05 baselines | 60-80k | 50k | -10k (-17 %) | 0 outside, 0 wrong |
  | T06 review, retrospective, plan | 90-120k | 47k | -43k (-48 %) | 0 outside, 1 wrong |
  | T07 scope-change, continuity | 80-100k | 51k | -29k (-36 %) | 0 outside, 0 wrong |
  | T08 kit adopts it | 90-120k | 59k | -31k (-34 %) | 0 outside, 0 wrong |
  | T09 polish | 40-60k | 48k | 0 | 0 outside, 0 wrong |

  Every task landed at or below its range; none were re-estimated or near the cap. Tasks that add reference sentences to 1-3 skills cost 47-59k, whatever their count of skills: that becomes a `Factor:` line in «Learnings». The researcher's locations were worth it: 2 of 9 were wrong, both by a few lines.
