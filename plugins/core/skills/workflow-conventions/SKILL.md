---
name: workflow-conventions
description: Kit workflow and plan contract (change type, risk, mode, statuses, plan files and templates, checker). Use when you need a change's type, risk or mode, or create, edit or validate a plan.
---

# Workflow conventions

Single source for what all workflow skills use: change type, risk, mode, plan statuses, the plan and its files, adversarial review vocabulary, the glossary and the plan checker. The others name it without redefining it. Scoping a change belongs to the skill `scope-change`.

## Type

It defines what to ask when scoping, and the plan's `Type` field. The branch for each type is in the skill `ground-rules`, «Git».

| Type | When | What to ask |
|---|---|---|
| BUG | Something does not do what it should | Reproduction, consequences, proven cause or hypothesis, what the fix proves |
| FEATURE | New capability | User, value, scenarios, permissions, errors, exclusions |
| CHANGE | Deliberately changes existing behavior | Before/after, consumers, compatibility, historical data, migration, rollback |
| REFACTOR | Reorganize without changing behavior | What must not change and which tests prove it |
| TEST | Tests only | — |
| CI | Pipelines | — |
| DOCS | Documentation | — |
| CHORE | Tooling or dependencies | For a dependency: version, breaking changes, who uses it (skill `dependency-conventions`) |

## Risk

Classify by impact, not by number of lines. One line can be critical; a large mechanical change can be low.

| Risk | When | Follow-up | Review |
|---|---|---|---|
| Low | Reversible, no new irreversible effects; scope, result and test are clear; no pending dependencies | Scope and test in the chat, no plan | Self-check of the diff and tests; independent optional |
| Moderate | Touches contracts, data, messaging or operations with relevant impact, or behavior decisions are still open | Approved plan | Focused independent |
| Critical | Data loss or corruption, security, irreversible effects, or several deliveries/teams | Approved plan | Independent with reinforced checks |

Low only if it meets all its conditions. When in doubt, go up one level.

## Mode

The mode comes from the risk and the number of tasks, estimated before approval (who estimates and how: skill `research-question`, step 4). A task is one assignment and one commit, whose `Estimate` is a worst-case range; the stage is the unit of review and groups tasks.

| Risk | Tasks | Mode | What it is |
|---|---|---|---|
| Low | — | Direct | Scope and test in the chat, no plan |
| Moderate | One task, all clear | Minimal plan | Problem, criteria and one stage; at most one interview round |
| Moderate or Critical | Several tasks, all clear | One pass | Full interview before approval |
| Moderate or Critical | Long or uncertain | Staged | Approved in broad strokes; each stage is scoped with a short round when reached |

Critical never goes in Direct or Minimal plan. When in doubt, the next one in the order Direct → Minimal plan → One pass → Staged. The plan declares its mode in the `Mode` field of `Status` (Direct has no plan, so it is not declared).

## Plan files

In `docs/plans/YYYY-MM-DD-description/`, one plan per job (reuse the current one), each file with its template; how to fill each field is in its opening comment:

| File | When | Template |
|---|---|---|
| `plan.md` | Every plan | [plan](assets/plan.md) |
| `tasks/TNN-<slug>.md` | Every task, a minimal plan's too | [task](assets/task.md) |
| `interview.md` | Each interview round | [interview](assets/interview.md) |
| `review.md` | First recorded review | [review](assets/review.md) |
| `log.md` | Something that does not fit in one line of the plan | [log](assets/log.md) |
| `summary.md` | Closing the whole plan (skill `close-task`) | [summary](assets/summary.md) |

Tasks, estimates, caps, re-estimates, lessons, `Implemented`, `Needs from human` and the two plan formats: [plan rules](assets/plan-rules.md). Read them when you write or edit a plan or its tasks.

## Plan statuses

Use only the ones that help. Within stages, Pending / In progress / Blocked / Done is enough; in the new format a stage or task status is derived from `[ ]` / `[x]` in the index and from `state.md` «In flight».

| Status | Meaning |
|---|---|
| Identified | Need recorded, no approvable scope |
| Ready for approval | Scope, risks and criteria ready |
| Approved | Verifiable human authorization |
| In progress | Authorized unit under way |
| Pending review | The required review is missing |
| Changes requested | Blocking findings open |
| Pending verification | Mandatory evidence is missing |
| Verified | Criteria, tests and review met |
| Closed | Nothing pending; human notified |
| Blocked | Concrete impediment and a decision needed |
| Discarded | Not continued, with the reason |

Flow: Approved → In progress → (Pending review → Changes requested) → Pending verification → Verified → Closed.

## Adversarial review

Vocabulary of the adversarial review findings (procedure in the skill `review-changes`). Those of the normal review (blocker / suggestion, IDs `F01`) are something else: do not mix them.

| Term | Meaning |
|---|---|
| `A01…` | Finding ID, sequential in the plan |
| Confidence (high, medium, low) | The attacker's; it only orders, it does not decide |
| Severity (high, medium, low) | Impact if it happens in production |

| State | Set by |
|---|---|
| `probable` | The judge, who believes it possible from reading the code |
| `discarded` | The judge discards it, or the red test does not fail |
| `confirmed` | The red test fails |

## Tools

- **Plan checker** (PowerShell, with project paths):
  - `assets/check_plan.ps1 <plan folder>`: validates only the English format (fields, sections and values of the [glossary](#glossary)), in both plan formats, which it tells apart by the `Acceptance criteria` section (the old one has it). What it checks and warns: [checker](assets/check_plan.md).
  - When you modify it, run `assets/test_check_plan.ps1`. It also fails if a label, `##` heading or fixed value of the flow templates is missing from the English column of the [glossary](#glossary): a new label goes into the glossary in the same change.

## Glossary

The fixed English names of the plan structure, with how to show each one to the human in `Language`: [glossary](assets/glossary.md). Read it when writing or showing a plan, task, review or summary.

## Unattended mode

The agent advances approved plans without the human present: switch, levels (`🤖`, `⏳`, stop), what always stops and what to do at a stop are in [unattended](assets/unattended.md). Read it when the mode is on or being switched on.

## Constraints

- A status «Approved» written by the agent is not an authorization.
- Do not mark Closed if an agreed test, a criterion or the required review is missing.
- The implementer cannot be their own independent reviewer.
- Do not mark a criterion `- [x]` because the plan was approved; only with evidence.
