# T08 — The kit adopts its backlog

- **Plan:** [plan.md](../plan.md) · S03 · AC08
- **Blocked by:** T01, T02, T03, T04, T05, T06, T07
- **Estimate:** 90-120k
- **Skills:** documentation-conventions, changelog-conventions

## Goal

- The Technical Design lists `docs/backlog.md` among the state files and close-task's backlog step among its processes.
- README and README.es (same commit, voseo) list the backlog where they list project files.
- CHANGELOG `[Unreleased]` `### Added`: the backlog.
- The kit's own `docs/backlog.md` from the template, with `BL-01`: record each task's executor run time (harness `duration_ms`) in `Implemented`, the sum per stage and the real total in `summary.md`, run time only — for later analysis (human, 2026-12-14).
- `.cazul/project.md` gets its `Backlog` line.

## Where

- `docs/technical-design/index.md:37-51` — state-files row
- `docs/technical-design/processes.md:66-75` — close-task step
- `README.md:208`, `README.es.md:208` — project files list
- `CHANGELOG.md:11-15` — `[Unreleased]` Added
- `docs/backlog.md` — new
- `.cazul/project.md:5-8` — Backlog line

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` and `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` pass
- `git diff -- CHANGELOG.md` touches only `[Unreleased]`

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `a3f3d13`
- **Tokens:** 59k
- **Locations:** 0 outside, 0 wrong

## Notes

—
