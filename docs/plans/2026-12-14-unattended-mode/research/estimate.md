# Research: estimate of T01-T10

- **Plan:** [plan.md](../plan.md)
- **Source:** researcher · haiku · 2026-12-14, 138k tokens. The orchestrator checked the corrected locations: `plugin.json:113-118`, `continuity:12-17`, `session-start.sh:67-76`, `README.md:180` and `processes.md:19`.

## Conclusion

- **Size:**
  - Tasks 782-944k. Reviews 150-170k. Orchestrator and runs 60-90k. Reserve 120-150k.
  - Total 1112-1354k.
- **Cap:** no task reaches it. The largest is T09, at 130-150k.
- **Locations:**
  - 4 were wrong: T01, T02, T09, T10.
  - 4 tasks were missing locations: T05, T06, T07, T10.
  - The corrections are in each task's `Where`.
- **Glossary:** T02 must add `Unattended`, `off`, `local` and `branch` to the English column. The check is case-sensitive.
  - T04 is safe if its edits stay inside the template comment.
- **T10** waits for T01-T08.
- **AC04** names `test_check_plan.ps1`, but T04 adds no scenario. Its `Tested in` must change, or T04 adds one.

## Estimate

- **Floor:** 47k.
- **Factors:**
  - pure skill text, 76-92k: T01-T07;
  - reference sentences, 50-65k, plus ~15k for the git exception: T08, 65-80k;
  - hook with test scenarios, ~130k: T09, 130-150k;
  - docs: T10, 55-70k.
- **Caveat:** the backlog plan's rule tasks came in at 50-59k.
