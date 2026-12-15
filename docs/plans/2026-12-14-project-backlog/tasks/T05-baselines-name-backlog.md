# T05 — Baselines name the backlog

- **Plan:** [plan.md](../plan.md) · S02 · AC05
- **Blocked by:** T01
- **Estimate:** 60-80k
- **Skills:** write-skill, documentation-conventions

## Goal

- Where a baseline says to record what is left for later with its risk, it names the backlog (skill `documentation-conventions`) as the destination, and keeps that mandatory controls are never left for later.

## Where

- `conventions/security-baseline/SKILL.md:25` — destination
- `conventions/observability-baseline/SKILL.md:16` — destination

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `fd92823`
- **Tokens:** 50k
- **Locations:** 0 outside, 0 wrong

## Notes

- Orchestrator adjustments: the added «A control that applies is never left for later» contradicted «Backlog» (baseline controls left for later do enter); reworded to «A missing control the exposure requires is a blocker, never a backlog item».
