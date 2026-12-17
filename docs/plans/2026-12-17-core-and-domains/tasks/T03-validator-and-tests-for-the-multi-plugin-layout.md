# T03 — Validator and tests for the multi-plugin layout

- **Plan:** [plan.md](../plan.md) · S01 · AC02
- **Blocked by:** T02
- **Estimate:** 70-100k
- **Skills:** testing-conventions

## Goal

- `scripts/check-skills.ps1` checks every plugin under `plugins/`, each `plugin.json` and the marketplace.
- It fails when a core skill names a skill outside core, except in the coordinator domain map.
- `hooks/test-hooks.ps1` and `test_check_plan.ps1` run from their new paths; the pre-commit hook calls the validator there.
- `docs/skills.md` rows follow the new layout.

## Where

- `scripts/check-skills.ps1`
- `plugins/core/hooks/test-hooks.ps1`
- `plugins/core/skills/workflow-conventions/assets/test_check_plan.ps1`
- `docs/skills.md`

## Done when

- validator passes; a planted core reference to `archive-and-purge` fails it
- `test-hooks.ps1` exits 0 and the plan checker reports its 385 scenarios OK

## Implemented

- **Executor:** Claude Code · sonnet (with T02)
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 46k
- **Time:** 4m 54s
- **Locations:** 0 outside, 0 wrong

## Notes

- The new rule removed core pointers to domain skills (`diagnose-bug`, `verify-running-app`, `changelog-conventions`, `datetime-conventions`, `archive-and-purge`, `logging-conventions`, `resilience-recovery`, `background-jobs-conventions`, `improve-test-coverage`) → T07's domain map must route those topics, so the routing is not lost when the domain is installed.
- `scripts/test-run-session.ps1` was failing from the phase 1-2 hook wording; its filter now matches the current hook.
- Lesson: deleted skills leave empty `assets/` folders after `git rm`; check `ls` after folding → T05
