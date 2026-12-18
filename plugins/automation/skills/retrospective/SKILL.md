---
name: retrospective
description: Run a retrospective on a project's latest sessions or closed plans, find where progress was hard and propose improvements to the environment. Use when the human invokes /retrospective.
argument-hint: "[sessions | plans] [count, default 10]"
disable-model-invocation: true
---

# Retrospective

Improves the environment, not the code. It only proposes; nothing changes until the human chooses.

## Steps

1. **Choose the source and the count.** `/retrospective sessions 15` or `/retrospective plans 5`: the source is `sessions` or `plans` and N, the count. Without a source, `sessions` (`/retrospective 15` still works); without a number, 10. If there are fewer, use what there is and say so. If the human names specific sessions or plans, use those.

   | Source | What is read | Where |
   |---|---|---|
   | `sessions` | The N most recent sessions of the project, the current one included if it has work | Claude Code: `~/.claude/projects/<project path with \ and : as ->/*.jsonl`, by modification date (the subfolders are subagent logs) |
   | `plans` | The `summary.md` of the N most recently closed plans, by closing date | `docs/plans/*/summary.md` (location in skill `workflow-conventions`). A `Closed` plan with no summary: warn and propose writing it first (skill `close-task`, Summary step) |

2. **Find the stumbles.** Note the evidence for each: session and moment, or plan and section.
   - **In a session:** concrete moments where progress was hard: long searches, errors, human corrections, failed commands, missing information, skills that guided badly. Split the reading among researchers (see [Tools](#tools)).
   - **In a summary:** «Surprises and lessons» (each row with its `About`), «Contract changes», the «no recorded reason» entries in «Decisions» and «Discarded», «Accepted limits» and the numbers in «How it went» (rounds, blockers, incomplete count). Compare with the pending topics in `.cazul/state.md` («Blockers and pending decisions»): if they are already there, add the plan count instead of duplicating them. Do the same with `docs/backlog.md` if it exists (skill `documentation-conventions`, «Backlog»): a stumble already there as an item gets its plan count, not a new one.
3. **Group.** Put together the stumbles with the same cause and count in how many sessions or plans they appear. What repeats weighs more than what happened once. With `plans`, also note what works: what is best left alone.
4. **Review the repo's guards.** Look at what runs on its own: formatter, linter, build and tests in a hook or in CI. Read first the commands the repo already has (build scripts, CI workflow). A repo with no guard at all is a finding in itself, even if the sessions went well.
5. **Classify** each group with the [destinations table](#destinations). If the error is mechanical (a fixed pattern, a forbidden API, a file location), the destination is a check: propose it instead of writing the rule. Text is for what requires judgment.
6. **Review what is left over.** Mark lines of `AGENTS.md` or of skills that changed nothing in the sessions or contradict them. If the line comes from a skill or template of the kit, still report the finding with evidence and Destination «kit template»: propose changing it if the person maintains the kit; if not, draft the text of an issue in its repo. For the rest, follow the destinations table.
7. **Present** the candidates with the [template](assets/retrospective-report.md), ordered by priority (High / Medium / Low). What appears in several sessions or plans goes up in priority. If the human wants to keep it, save it as an analysis (skill `documentation-conventions`).
8. **Apply only the chosen ones.** For changes to skills, use skill `write-skill`.

## Destinations

| What happened | Where the improvement goes |
|---|---|
| Took long to find a file, command or fact | `.cazul/project.md` (commands / where to look) |
| An error a tool could have detected | Automatic check: lint, type, test, hook, CI |
| The repo has no guards | Hook or CI that runs the commands that already exist |
| A judgment error the review missed | Conventions in `.cazul/project.md` or a conventions skill; the reviewer enforces them (skill `review-changes`), not the implementer |
| A skill guided badly, too much or too little | Change to the skill (skill `write-skill`) |
| `AGENTS.md` long or with rules that change nothing | Move to skills or checks, or delete |
| A tool costly for what it returned | Change or simplify the tool |
| Information was missing (logs, state of a service) | Give access: log to file, read-only access |
| A problem was solved that may recur | Learnings in `.cazul/project.md` |
| Practice contradicts a rule across several plans | Human's decision: change the rule or enforce it |

## Tools

- **Researchers** (skill `delegate-work`) to read the logs: one per session or per batch of small sessions, in parallel, up to 3 (skill `delegate-work`, «Research»). Ask each for the list of stumbles with their evidence (session and moment), not a summary of the session. Plan summaries are short: read them yourself.

## Constraints

- Each candidate must point to concrete moments in the sessions, rows in the summaries or a missing guard. No generic advice.
- Do not fix the session's code; that is another task.
- Do not edit anything or install hooks or checks until the human chooses the candidate.
- Do not publish issues without permission.
- Do not add rules to `AGENTS.md` except pointers or permanent constraints; prefer checks and skills.
- If a check already existed but was not wired up, propose wiring it up, not creating another.
- If the sessions or plans went smoothly and there are guards, say so and do not invent candidates.
