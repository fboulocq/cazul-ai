# T11 — Concurrency inventory in audit-performance

- **Plan:** [plan.md](../plan.md) · S03 · AC07
- **Blocked by:** T02
- **Estimate:** 55-70k
- **Skills:** write-skill

## Goal

- `audit-performance` step 3: if the flow shares data or resources with other processes, a «What runs at the same time» table (process, trigger, frequency or peak, reads, writes, what protects it; «load pending» without data), drawn with the concurrency view.
- Step 4 «Concurrency» row points to that table.
- `diagram-conventions` view table gains: What runs at the same time and what it shares → `flowchart` with one `subgraph` per process around the shared resource, or `sequenceDiagram` with `par`.

## Where

- `analysis/audit-performance/SKILL.md:22,29`
- `conventions/diagram-conventions/SKILL.md` — «Choose the view» table

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · opus
- **Commit:** this commit
- **Tokens:** 10k
- **Locations:** 0 outside

## Notes

—
