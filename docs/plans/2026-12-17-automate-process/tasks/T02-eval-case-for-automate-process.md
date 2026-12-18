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

—

## Notes

—
