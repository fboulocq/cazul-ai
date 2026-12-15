# Research: project backlog

- **Question:** where the kit keeps work «for later» today, what must change for a `docs/backlog.md` with `BL-NN` items, and the tensions.
- **Researcher:** Claude Code · haiku · 2026-12-14 · 155k tokens · read-only.
- **Verified by the orchestrator:** `project-template.md:59` (Technical Design refusal precedent), `summary.md:58-60` (`Left for other work`), `review-changes/SKILL.md:99` (Suggestions → polish task). Wrong: `documentation-conventions/SKILL.md:59` is not the Technical Design refusal rule (line differs).

## Conclusion

- No cross-plan list of open work exists. `state.md` is rewritten, not accumulated (`flow/continuity/SKILL.md`, «Update», «Size»).
- Open work lives today in: plan `Out of scope` (`plan-conventions/assets/plan.md:84`), summary `Accepted limits` / `Left for other work` (`summary.md:54-60`), review Suggestions (`review-changes:73,99`; declined polish has no destination), state «Blockers» (only `Needs from human`), chat-only pending items with no plan (`implement-task:67`, `scope-change:30`). At plan close they leave the working view; only `meta/retrospective` reads summaries.
- `security-baseline:25` and `observability-baseline:16` say «record what is left for later with the risk» with no destination. `assess-application-maturity:71` «do not reopen accepted risks» names no store.
- `BL-` has no collisions in the repo.

## Changes needed (file:line)

| Where | Change |
|---|---|
| `flow/close-task/SKILL.md:33,39-41` | Intake: `Left for other work` worth doing, declined Suggestions, accepted deferred risks; with `Backlog: no`, report in chat; list new items in the close report; delete items the plan resolved |
| `flow/coordinator/SKILL.md:14-16` | Ask once with the memory question; record in `project.md` |
| `flow/coordinator/SKILL.md:23,40` | Read the backlog when picking next work and before leaving it alone |
| `flow/coordinator/assets/project-template.md:5-8` | `- **Backlog:**` line (precedent `:59`) |
| `flow/continuity/SKILL.md:21`, `assets/state-template.md:35` | Backlog items never go to `state.md` |
| `flow/scope-change/SKILL.md:12,15,28-30` | Read overlapping items; an item promoted to a plan is removed at close |
| `meta/sync-setup/SKILL.md:13-17,22,27` | Ask the Backlog line once for existing projects |
| `conventions/documentation-conventions/SKILL.md:15-29,36` | Docs catalog row; an item is not a finding or a decision |
| `conventions/workflow-conventions/SKILL.md:84-136`, `AGENTS.md:30-41` | `BL-NN` vocabulary and owner |
| `security-baseline:25`, `observability-baseline:16` | Name the destination |
| `plan-conventions/assets/summary.md:58-60`, `plan.md:84` | `Left for other work` links `BL` items; `Out of scope` stays the exclusion |
| `meta/retrospective/SKILL.md:23` | Compare with the backlog too |
| `tests/sessions/sync-setup/scenario.json` | Expected: Backlog question |
| `docs/technical-design/index.md:37-51`, `processes.md:66-75` | State-files row; close-task step |
| `CHANGELOG.md` | MINOR |

No change: `hooks/session-start.sh`, `scripts/check-skills.ps1`.

## Tensions

- T1 One owner skill (AGENTS.md «Kit coherence»): docs templates live in `documentation-conventions/assets/`, not `continuity`.
- T2 Backlog must not enter `state.md` (6 KB cap, hook cuts at 700 chars).
- T3 `Out of scope` / `Left for other work` overlap: plan keeps the exclusion, backlog the open item, linked.
- T4 `| no` needs a date and «not offered again» like the Technical Design refusal.
- T5 With `Backlog: no`, intake goes to chat or is lost.
- T6 File content in `Docs language`, labels in English.
- T7 IDs: never reused + deleting done items loses the counter; audit IDs restart per analysis, so links need the analysis path.
- T8 Hypothesis findings are not work; promotion needs the human.
- T9 Blockers and missing mandatory controls cannot be deferred; deferred-risk acceptance stays a decision in the plan.
- T11 The backlog file has no cap; if the coordinator reads it each session, define one.
- T12 `sync-setup` covers only `.cazul/` files.
- T14 No hook prints the backlog; reading depends on the skills.

## Not verified

- `agents/*.md`, READMEs, `docs/guides/*`, `delegate-work`, `design-solution`, `start-project`, other session scenarios.
