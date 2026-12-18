<!--
Rules (delete this comment on delivery):
- Written when the whole plan closes (skill close-task), not per stage. File: summary.md, in the plan folder.
- Sources: plan.md, review.md, log.md, interview.md, run.md and the session chat. Read them whole before writing.
- The ## titles are fixed and all go, in this order, so the summaries of all plans can be compared. If a section has nothing, write «None.».
- Why: only the recorded reason (log, interview, ADR, chat). If it was not recorded, «no recorded reason»; do not deduce it.
- Link the log entry, the interview round or the ADR instead of copying them. One line per row.
- About: the system (code, data, contracts) | the process (plan, skills, review, delegation) | a tool (CLI, sandbox, MCP).
- If the plan is reopened, it is corrected in place when it is closed again.
-->

# Summary — <Plan title>

- **Plan:** [plan.md](plan.md)
- **Closed:** YYYY-MM-DD
- **Type · Risk:** <Type> · <Risk>

## What was done

<What changed for whoever uses it and what problem it solves. 2–4 lines.>

## Decisions

| Decision | Why | Source |
|---|---|---|
| <what was chosen> | <recorded reason> | [log](log.md#<anchor>) · <who>, YYYY-MM-DD |

## Discarded

Options not chosen, refuted hypotheses and adjustments left out.

| What | Why | Source |
|---|---|---|
| <option or idea> | <recorded reason> | [interview](interview.md#round-n) |

## Contract changes

What was approved and changed afterwards: adjusted criteria, criteria accepted with another test or left without `[x]` by human decision, and corrected risks, solution or scope.

- **<AC, risk or section>:** <what changed> — <why> · <who>, YYYY-MM-DD

## What changed in the model

New or changed entities, fields, contracts and terms, each linking to where it now lives (`docs/glossary.md`, `docs/technical-design/data-model.md`, `docs/contracts/`). It is the sum of the stage deliveries (skill `implement-task`); if the model did not change, write «None.».

- **<entity, contract or term>:** <new | changed | removed>, <what> — [<document>](<path>#<anchor>)

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| <unexpected fact> | <what to do differently next time> | the system \| the process \| a tool |

## Accepted limits

- <what is known not to work or not to be covered and was left that way on purpose>

## Left for other work

- [BL-NN](../../backlog.md) <idea or pending item that came up and does not fit in this plan>; with no backlog, the item itself

## How it went

- **Stages:** <N>, <assignments>
- **Interview:** <rounds and questions, or «no interview»>
- **Review:** <rounds per stage and total blockers>
- **Tests:** <tests, tests in the app or in real sessions, and their cost if measured>
- **Orchestrator:** <tool · model · effort>, or the tools if it changed
- **Count:** <tokens summed over the tasks and reviews, if the plan has them; executor run time summed per stage and in total, only from the tasks' `Time`, saying how many tasks lacked it>
- **Estimate vs actual:** only if the plan has tasks (`T01…`); without tasks, omit it.

  | Task | Estimate | Actual | Time | Deviation | Locations |
  |---|---|---|---|---|---|
  | <T01 and what it did> | <original range of `Estimate` (the first value before any `→`), e.g. `70-90k`> | <`Tokens` of `Implemented`> | <`Time` of `Implemented`; `-` if missing> | <± and % against the nearest end of the original range; 0 if inside> | <`Locations` of `Implemented` (N outside, M wrong); `-` if the task had none> |

  <One-line conclusion: which tasks were re-estimated or ended near the per-task cap (skill `workflow-conventions`), whether the estimation factor should be adjusted (a kind consistently off becomes a `Factor:` line in «Learnings», `project.md`), and whether the researcher's locations are worth it (outside and wrong against the tasks that had them); the cap is changed only by the human.>
