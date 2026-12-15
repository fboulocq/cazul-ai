# T03 — sync-setup offers the backlog

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T02
- **Estimate:** 50-70k
- **Skills:** write-skill, documentation-conventions

## Goal

- An existing `project.md` without a `Backlog` line gets the question once, inside the confirmation of step 3; the answer is recorded like the coordinator does.
- The scenarios whose expected text describes the memory question or sync-setup's proposals mention the backlog.

## Where

- `meta/sync-setup/SKILL.md:22` — new bullet after the language lines
- `meta/sync-setup/SKILL.md:27` — step 3 confirmation includes it
- `tests/sessions/sync-setup/scenario.json` — `expected`
- `tests/sessions/language-dual/scenario.json`, `tests/sessions/language-english/scenario.json`, `tests/sessions/language-spanish/scenario.json` — `expected`, if they describe the memory question

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` and `pwsh -NoProfile -File scripts/test-run-session.ps1` pass
- Every edited JSON parses

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `34976f2`
- **Tokens:** 49k
- **Locations:** 0 outside, 0 wrong (lines off by one: :23 and :28)

## Notes

- The implementer's `test-run-session.ps1` run failed from a bash without coreutils on its PATH (same before its edits); the orchestrator's run passes.
