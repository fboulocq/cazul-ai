# State

- **Updated:** 2026-11-01 18:30
- **Branch:** `feature/export-orders`
- **Last commit:** `a1b2c3d`
- **Plan:** `docs/plans/2026-10-28-export-orders/plan.md` (path only, or "no plan"; the branch has its own line)
- **Unattended:** off <!-- Only the human's value, kept as is: `off`, `local` or `branch`. Omit the whole line when the human has not set it; agents never add or edit it. -->

## Goal

- Export orders to CSV from the admin panel.

## Progress

<!-- Fixed format, read by a script: up to 7 one-line items, `- [x] <item>` (done) or `- [ ] <item>` (pending), and at most one, always `- [ ]`, ending in ` (in progress)`. With a plan, one item per stage (`S01 — <result>`); if there are more than 7, group contiguous stages (`S03-S05 — <result>`), done when all of them finish. Without a plan, the big steps of the goal. -->
- [x] S01 — `GET /orders/export` endpoint with tests
- [ ] S02 — "Export" button in the panel (in progress)
- [ ] S03 — Verification with staging data

## In flight

<!-- Fixed format, read by the SessionStart hook: up to 4 one-line items, `- <role> · <executor> · <model> · <task or question> · agent <ID> · resume: <how>`. Include researchers. Resume with `SendMessage` to the agent ID, or the task file path to reassign it. Remove the line on delivery. Nothing in flight: `- None.` -->
- Implement · Claude Code · <model from agent-routing.json> · T02 · agent a1b2c3d4 · resume: SendMessage to a1b2c3d4, or reassign `tasks/T02-export-button.md`
- Research · Claude Code · <model from agent-routing.json> · where the CSV columns are defined · agent e5f6a7b8 · resume: SendMessage to e5f6a7b8

## Where I left off

- `GET /orders/export` endpoint implemented and tested. The button in the front end is missing.

## Next step

- Add the "Export" button in `web/src/app/orders/orders-list.component.ts` and call the endpoint from it.

## Blockers and pending decisions

<!-- Read by the SessionStart hook, which cuts the section at ~700 characters: one short line per item, no history. With a plan, pending decisions are in its Decisions section (⏳); here only blockers and the stage field `Needs from human` of the stages left, `🔴 <what> → blocks S<NN>`. Delete the line when the human gives it. Backlog items never go here; link `docs/backlog.md` only if relevant. -->
- Waiting for access to the staging database (requested from infrastructure).
- 🔴 Production domain for the download links → blocks S03
