# Research — Critique: tech lead evaluating adoption

- **Plan:** [plan.md](../plan.md)
- **Source:** Claude Code · sonnet · 2026-12-15

## Question

As the lead of a 6-person team deciding on a trial: what the README must answer (cost, footprint, safety, coexistence, partial use), which real numbers reassure or scare, and what to change in the accepted direction.

## Conclusion

A trial for 1-2 people on one repo, not the team. The README answers what it is and how to uninstall, but not what it costs per change, what it does on the machines, or how it coexists with CLAUDE.md and other plugins. Numbers exist but are large and unframed.

Top 5:
1. A «Cost» block: real figures with date and exclusions; the unit cost of one delegated task (47-59k); say it costs several times one session and buys auditability, not speed.
2. A «What it touches» block above Install: files, hooks, settings keys, permission rules, worktrees; the SessionStart hook prints into every session at user scope, also in repos without `.cazul/`; «no network calls» linked to `hooks/session-start.sh`.
3. A «Safety» block for unattended mode: off by default, two switches, `branch` pushes the plan branch and opens a PR, never `main`, no real run made.
4. Do not claim a review catch that does not exist (see Evidence: the claim was wrong).
5. A «Trial in your team» note: `--scope local` on one repo, what to measure, how to back out.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| Cost per change is not stated | Fact | `README.md:119-127` |
| The footprint is only in the uninstall table | Fact | `README.md:197-208` |
| «No network calls or telemetry» is one buried sentence | Fact | `README.md:169` |
| The hook prints into every session, also without `.cazul/` | Fact | `hooks/session-start.sh:24` |
| The hook asks Claude to edit settings and `.gitignore`; it writes nothing itself | Fact | `hooks/session-start.sh:120-183` |
| Backlog plan: 582k = tasks 468k + glossary fix 44k + review 70k; orchestrator tokens excluded | Fact | `docs/plans/2026-12-14-project-backlog/summary.md:65` |
| Backlog review: 0 blockers, 4 Suggestions | Fact | `docs/plans/2026-12-14-project-backlog/review.md:12-15` |
| Neither review had a blocker | Fact, corrected | Wrong: the unattended review had blocker F01 (`docs/plans/2026-12-14-unattended-mode/review.md:13,26`), closed in `51c7698`; the critic did not read that file |
| Unattended mode had no real run | Fact | `docs/plans/2026-12-14-unattended-mode/summary.md:49` |
| A «what lands in your repo» tree, a measurable comparison table, a cost chart and a two-switch diagram help a team decision | Suggested solution | rows above |

## Not verified

- No hook or session was run; skill texts and `plan-progress.tsx` were not read.
- Whether hook-requested settings edits show a permission prompt.
