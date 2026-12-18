# T02 — Eval case for automate-process

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** T01
- **Estimate:** 30-50k
- **Skills:** write-skill

## Goal

- An eval suite in `plugins/automation/evals/` with case `automate-process-orders`: the person describes «move orders from production to development» in five steps.
- Graders: the skill loads; the reply asks about the process and marks production as read-only; it proposes a split with a closing check and an output template; no skill file is written before agreement.

## Where

- `plugins/automation/evals/automate-process-orders/` — prompt, case.yaml, graders.

## Done when

- `claude plugin eval plugins/automation --case automate-process-orders --runs 3` with Sonnet scores at least 80%, recorded in `plugins/core/evals/RUNS.md`.

## Implemented

- **Executor:** orchestrator · opus
- **Commit:** `uncommitted`
- **Tokens:** 25k
- **Locations:** 1 outside, 0 wrong

## Notes

- The case lives in `plugins/core/evals/automate-process-orders` (shared fixtures and runner) and runs on core + automation via `with-domain.sh`, not in `plugins/automation/evals`.
- Lesson: run 64 gave 75%; 2 of 3 first replies never stated production read-only because the risks came after the interview. Fix: the first round carries the risk rules as one `Assumptions` block → 100% (run 64b).
