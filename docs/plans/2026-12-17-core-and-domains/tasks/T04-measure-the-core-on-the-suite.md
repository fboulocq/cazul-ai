# T04 — Measure the core on the suite

- **Plan:** [plan.md](../plan.md) · S02 · AC03
- **Blocked by:** T03
- **Estimate:** 40-60k
- **Skills:** —

## Goal

- Run the 21 cases kit-only with the core plugin on Sonnet, 3 runs per case first, report tokens, then 6 where results are unclear.
- Check `error` per run before reading a score; read traces for any drop above 15 points.
- Record the run and a comparison with runs 47, 49, 50 and 51 in `evals/RUNS.md`.

## Where

- `evals/RUNS.md` — new run rows and note
- `evals/results/` — run JSON

## Done when

- every case has a kit-arm result with no runs cut by limits
- the average and each drop are in `evals/RUNS.md`

## Implemented

- **Executor:** Claude Code · opus (orchestrator)
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 30k
- **Time:** —
- **Locations:** 0 outside, 0 wrong

## Notes

- 3 runs per case were enough: no case was unclear except new-project-idea, explained by the question count (BL-12).
