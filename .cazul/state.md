# State

- **Updated:** 2026-12-14
- **Branch:** `fix/release-leftovers` (local, not pushed; accumulating changes before one PR)
- **Last commit:** see `git log -1` (backlog plan closed)
- **Plan:** [project backlog](../docs/plans/2026-12-14-project-backlog/plan.md) (Closed 2026-12-14, [summary](../docs/plans/2026-12-14-project-backlog/summary.md))

## Goal

- Fix minor release leftovers (PATCH, no plan), then design unattended mode and the backlog on the same branch.

## Progress

- [x] Kit 1.0.0 published: GitHub `fboulocq/cazul-ai`, tag and release `v1.0.0`, marketplace from GitHub; README PR #1 merged
- [x] Leftovers: design-solution «rápido» wording (`a262502`), README template banner (`46dcabe`), plan checker message for pre-1.0 Spanish plans (`b823787`), README cost note and signs + CONTRIBUTING row (`94d5c76`), sync-setup session scenario (`a1281c2`, `a51dd33`; real run passed, 28.6k tokens)
- [x] Project backlog plan closed: T01-T09, final review with no blockers, real sync-setup session passed; kit backlog `docs/backlog.md` with BL-01 (run time per task) and BL-02 (real language-* sessions)

## In flight

- None.

## Where I left off

- Backlog plan closed and committed. Unattended mode: research saved in `docs/plans/2026-12-14-unattended-mode/research/unattended-mode.md`; interview rounds 1-2 answered; plan draft `docs/plans/2026-12-14-unattended-mode/plan.md` with T01-T10, estimated 1112-1354k, approved 2026-12-14, implementing. Nothing pushed.

## Next step

- Scope unattended mode (scope-change). Agreed direction:
  - Unattended: plugin userConfig `unattended` = `off | local | branch`, line in `state.md`, orchestrator advances everything in active plans, records decisions with `🤖` marker in plan `Decisions`; stops at push to main, merge, tag, publish, deploy, new dependencies, shared resources, weakening security, accepting deferred risk.
- Later: [backlog](../docs/backlog.md) BL-01 and BL-02.
- Push the branch and open a PR: needs the human's permission.

## Blockers and pending decisions

- 🔴 Unattended plan, final review F01: the human picks what applies when the two switches differ (off, or the lower value wins). Then a correction task for F01 and polish for F02-F04.
