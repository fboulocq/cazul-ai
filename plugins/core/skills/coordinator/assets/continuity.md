# Continuity

Part of skill `coordinator`, «Continuity». `.cazul/state.md` says where we left off; Git says what changed; the plan has the detail. Do not duplicate between them.

## Resume

1. Read `state.md` and the plan, if any. Compare with `git log`, `git status` and the branch; if they disagree (branch merged or gone, other last commit, next step done), rewrite `state.md` from Git first. Work committed after the saved state goes to review (skill `review-changes`) before more code, even if you spot defects reading it.
2. Work in progress and corrections go before the next pending item; a staged plan's stage without its round is work in progress.
3. Before the next stage, check its `Needs from human` against «Blockers and pending decisions». A still-valid authorization is not asked again.

## Update

Use the [template](./state-template.md) (rules inside) when starting a task or stage, after a commit or progress that changes the next step, on a blocker or its resolution, after publishing, and before pausing. Not for every file or command.

- «In flight»: who holds each assignment and how to resume it, researchers included (skill `delegate-work`, step 7).
- «Blockers and pending decisions»: one line per stage `Needs from human` left (`🔴 <what> → blocks S08`), removed when given. Backlog items never go here.
- Do not invent approvals from a summary, and do not report as just run tests you only reused.
