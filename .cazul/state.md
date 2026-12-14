# State

- **Updated:** 2026-12-14
- **Branch:** `fix/release-leftovers` (local, not pushed; accumulating changes before one PR)
- **Last commit:** `a51dd33` test(sessions): clearer sync-setup hook case title and expected proposals
- **Plan:** no plan

## Goal

- Fix minor release leftovers (PATCH, no plan), then design unattended mode and the backlog on the same branch.

## Progress

- [x] Kit 1.0.0 published: GitHub `fboulocq/cazul-ai`, tag and release `v1.0.0`, marketplace from GitHub; README PR #1 merged
- [x] Leftovers: design-solution «rápido» wording (`a262502`), README template banner (`46dcabe`), plan checker message for pre-1.0 Spanish plans (`b823787`), README cost note and signs + CONTRIBUTING row (`94d5c76`), sync-setup session scenario (`a1281c2`, `a51dd33`; real run passed, 28.6k tokens)

## In flight

- None.

## Where I left off

- Leftovers done and verified (check-skills, 375 plan checker scenarios, run-session tests, real sync-setup session). Nothing pushed.

## Next step

- Scope unattended mode and the backlog (scope-change, plan each). Agreed direction:
  - Unattended: plugin userConfig `unattended` = `off | local | branch`, line in `state.md`, orchestrator advances everything in active plans, records decisions with `🤖` marker in plan `Decisions`; stops at push to main, merge, tag, publish, deploy, new dependencies, shared resources, weakening security, accepting deferred risk.
  - Backlog: always `docs/backlog.md` if the human accepts it (`- **Backlog:**` line in `project.md`), template in `continuity/assets/`, items `BL-01`, done items deleted (history in Git + CHANGELOG).

## Blockers and pending decisions

- Which goes first: backlog or unattended mode.
