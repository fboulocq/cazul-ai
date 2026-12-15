# T03 — Coordinator runs unattended

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T01, T02
- **Estimate:** 76-92k
- **Skills:** write-skill, coordinator

## Goal

- «Before leaving it alone» becomes the switch-on check of unattended mode (permission rules, keep-awake, `Needs from human`, sync-setup and memory questions done)
- The coordinator reads `${user_config.unattended}` (fallback `off` if not substituted) and the `state.md` line; on, it works the frontier of approved plans and decides or stops per `workflow-conventions` «Unattended mode»
- The Constraint «Do not approve your own decisions» names the exception: 🤖 and provisional ⏳ inside an approved plan, never a plan approval

## Where

- `flow/coordinator/SKILL.md:38-40` — scope and «Before leaving it alone»
- `flow/coordinator/SKILL.md:59` — constraint exception

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `4839c56`
- **Tokens:** 46k
- **Locations:** 0 outside, 0 wrong

## Notes

- The implementer did not load `write-skill` through the Skill tool; it read the repo files directly. The diff follows the kit criteria.
- Orchestrator adjustments: «(skill `sync-setup`; step 2)» → «(skill `sync-setup` and step 2 above)».
