# T05 — Split audit into one skill per domain

- **Plan:** [plan.md](../plan.md) · S03 · AC05
- **Blocked by:** T04
- **Estimate:** 80-120k → 80-120k (after T03)
- **Skills:** write-skill

## Goal

- `audit` becomes per-domain audit skills: logging (operations), performance (performance), security (security), maturity (quality); shared steps go to a short asset or into each skill.
- Each one keeps its finding IDs (`LOG-01`, `PERF-01`, `SEC-01`, `MAT-01`) and its assets.
- AGENTS.md vocabulary names the new owners.

## Where

- `plugins/*/skills/audit/` and its assets
- `AGENTS.md` — Fixed vocabulary
- skills naming `audit`

## Done when

- the kit validator passes
- `grep -rn "skill \`audit\`" plugins/` returns nothing

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 67k
- **Time:** 1m 15s
- **Locations:** 0 outside, 0 wrong

## Notes

- Started while T04 ran, since it touched only domain folders; `Blocked by` T04 was about the decision, which held.
- `coordinator` still names `audit` in backticks (not the «skill `x`» pattern the validator checks) → T07.
