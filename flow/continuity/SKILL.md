---
name: continuity
description: Keep `.cazul/state.md` current so work can resume between sessions. Use when work resumes or pauses, progress or a blocker appears, or the human says to continue; at session start, coordinator.
---

# Continuity

`state.md` says where we left off; Git says what changed; the plan (if any) has the detail. Do not duplicate between them.

## Update `state.md`

Rewrite it with the [template](assets/state-template.md) (do not append; the history is in Git):

- When starting a task or unit of the plan.
- Midway, after each commit or progress that changes the next step.
- On a blocker or its resolution.
- After publishing: push, PR opened, merge known.
- Before pausing or ending the session.

`state.md` carries the progress in broad strokes (section "Progress", fixed format in the template), not the fine steps of the unit in progress. Section «In flight» (fixed format, in the template) says who holds which assignment and how to resume it, researchers included; the orchestrator updates it when delegating and on each delivery (skill `delegate-work`, step 7). If there is a plan, `state.md` links it; the plan has no continuity section. If `.cazul/` does not exist and the human did not want it, leave the state in the chat summary.

The `Unattended:` line is set only by the human; an agent never changes it, and keeps it as is when rewriting. The mode is on only when it and the userConfig `unattended` are both on and equal (skill `workflow-conventions`, «Unattended mode»).

In «Blockers and pending decisions», copy the `Needs from human` (skill `plan-conventions`, «Plan and log») of each stage left, one line per item with the stage it blocks (`🔴 <what> → blocks S08`); remove the line when the human provides it. The hook prints this section with a short cap: no history, one line each.

Backlog items (skill `documentation-conventions`, «Backlog») never go into `state.md`; at most, link the file when it matters to the next step.

## Size

The orchestrator reads `state.md` at every session start and after each compaction, so keep it under 6 KB: only what is needed to resume. History goes to Git, plan summaries and `CHANGELOG.md`, not here. When the hook warns that it passed the cap, rewrite it with the template, moving long history out.

## Resume

1. Read `state.md` and, if there is one, the plan.
2. Compare with `git log`, `git status` and the current branch. If `state.md` disagrees (branch merged or gone, branch or last commit differ, next step already done), rewrite it from what Git shows before continuing.
3. Prioritize work in progress and corrections before the next pending item. If the plan is staged and the stage in progress has not had its round (skill `interview-decisions`, «Stage round»), that is the work in progress.
4. Before starting the next stage, do its `Needs from human` check (skill `plan-conventions`, «Plan and log») against «Blockers and pending decisions».
5. If the authorization is still valid, continue without asking for it again.

## Close

The close is decided by the skill `close-task`. Here, only leave `state.md` as closed: result and next step, if any remains. The `Plan` line links the plan's `summary.md` with its closed status, not `plan.md`.

## Constraints

- Keep `state.md` short: about 30 lines. Do not list changed files or commands run; that is in Git.
- Do not update it for every edited file or command.
- Do not invent approvals from a summary.
- Do not report as just run tests that you only reused.
