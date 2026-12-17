<!--
How to fill each field (delete this comment on delivery). The rules are in the skill `workflow-conventions`, «Mode» and «Plan files»; `check_plan.ps1` validates the result.
- Location: docs/plans/YYYY-MM-DD-description/plan.md, with the real creation date. Other files of the folder and who writes them: «Plan and log».
- Status: one line per row. Type, Risk and Mode take the values of the skill; Approved is `—` or `YYYY-MM-DD — <source: chat, PR, issue>`; Closed is `—` until it closes. Origin is `direct request` or a link to the analysis. Summary is `—` or `[summary.md](summary.md)`.
- Problem, Solution, Decisions: after approval the contract does not change without a human request; the only exception is unattended mode (skill `workflow-conventions`, «Unattended mode»), which may add `🤖` and provisional `⏳` lines to Decisions. Each decision and each exclusion carries its reason, even a short one. An exclusion stays in Out of scope; work worth doing later also goes to the backlog at close (skill `documentation-conventions`, «Backlog»).
- Unattended Decisions lines: `🤖 <decision> — because <reason> — orchestrator (unattended), YYYY-MM-DD`; provisional change: `⏳ <change> — because <reason> — orchestrator (unattended), YYYY-MM-DD · commit <sha>`. The human answers ✅ to keep a provisional change, or refuses and its commit is reverted.
- Stage heading: `### S01 — <result>`, with ` ✓` at the end when done. `Review` is `pending`, `at the end` (every stage but the last, with the review at the end of the plan) or `round N · <result> → [review](review.md#<anchor>)`; the reviewer, the tokens and the detail go in review.md (skill `review-changes`). `Needs from human` is optional: delete the line if it does not apply.
- Criterion: checkbox and title, then the lines indented below. First line: `When`, `While`, `If` or `Where` <trigger> → The system must <response>, with `→ And <more>` for another response. Second line: `Tested in <public interface>`, plus `· Evidence: <test or run.md link> · commit <sha>` (or `· Pending: <what failed>`) when it is `[x]`.
- Task index line: `- [ ] [T01 — <title>](tasks/T01-<slug>.md)`; when done, `[x]` and ` · <real>k / <lo>-<hi>k` (the Tokens of its file and its original Estimate). The task itself is the file (template task.md).
- Size: the rows of the table; Tasks is the sum of the original estimates plus their `correction` ranges and Total the sum of the rows.
- Delete lines and sections that do not apply; leave no placeholders. A minimal plan keeps Status, Problem, Stages and one task file; Solution, Decisions, Size, Risks and Out of scope are deleted if empty.
-->

# <Title in plain language>

## Status

- **Status:** Identified | Ready for approval | Approved | In progress | …
- **Type · Risk · Mode:** BUG | FEATURE | CHANGE | REFACTOR | TEST | CI | DOCS | CHORE · Low | Moderate | Critical · Minimal plan | One pass | Staged
- **Created · Approved · Closed · Updated:** YYYY-MM-DD · — | YYYY-MM-DD — <source> · — | YYYY-MM-DD · YYYY-MM-DD
- **Origin:** direct request | [<analysis>](<path>)
- **Summary:** — | [summary.md](summary.md)

## Problem

<What happens today, to whom and how much it costs. 2–4 lines.>

**Found while investigating:**

- <fact with a concrete path or datum>
- <hypothesis, marked as such>

## Solution

- <what is built or changed, at component level>

## Decisions

- ✅ <decision> — because <reason> — <who>, YYYY-MM-DD
- ✅ <decision from the interview> — because <reason> — <who>, YYYY-MM-DD · [round N](interview.md#round-n)
- ✅ <decision with ADR> — see [ADR-NNNN](<path>)
- ⏳ <pending decision: options and recommendation>

## Stages

### S01 — <result of the stage>

- **Review:** pending | at the end | round N · <result> → [review](review.md#<anchor>)
- **Needs from human:** <what and what for>

- [ ] **AC01 — <short title>**
  When <trigger> → The system must <observable response> → And <another response to the same trigger>.
  Tested in <public interface: endpoint, use case, message> · Evidence: <test or run.md link> · commit `<sha>`

- [ ] **AC02 — <short title>**
  If <something goes wrong> → The system must <observable response>.
  Tested in <public interface>

- [ ] [T01 — <short title>](tasks/T01-<slug>.md)
- [ ] [T02 — <short title>](tasks/T02-<slug>.md)

### S02 — <result of the stage>

- [ ] **AC03 — <short title>**
  When <trigger> → The system must <observable response>.

- [ ] [T03 — <short title>](tasks/T03-<slug>.md)

## Size

| Concept | Tokens |
|---|---|
| Tasks | <sum of the task estimates, range> |
| Reviews | <range> |
| Orchestrator and runs | <range> |
| Reserve | <range> |
| Total | <sum of the rows above, range> |

<What the reserve covers and what would make it grow.>

## Risks

- **<risk>:** <how it is covered>

## Out of scope

- <what is explicitly not done> — <why>
