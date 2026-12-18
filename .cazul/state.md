# State

- **Updated:** 2026-12-18
- **Branch:** `fix/hook-posix-shell` (local, not pushed), from `main` at `d96805d`
- **Last commit:** see git log
- **Plan:** [core and domains](../docs/plans/2026-12-17-core-and-domains/summary.md) — Closed; [automate-process](../docs/plans/2026-12-17-automate-process/plan.md) — In progress, AC02 open

## Goal

- Keep 2.0.0 healthy after its release and fix the Linux CI failure of the start hook.

## Progress

- [x] 2.0.0 merged (PR #6, `d96805d`), tag `v2.0.0` and GitHub Release published
- [x] Kit installed in this repo with `--scope local` (core, automation, quality 2.0.0); removed from user scope
- [x] Start hook back to POSIX sh (CI ran it under dash); hook tests parse both hooks with dash; tests pass in a Linux container
- [x] Plan core-and-domains closed with its summary; BL-19 added
- [ ] Push `fix/hook-posix-shell`, PR, and decide whether it ships as 2.0.1

## In flight

- None.

## Next step

- With the human's permission: push `fix/hook-posix-shell` and open its PR; on merge, bump to 2.0.1 (plugin.json + CHANGELOG), tag and release.
- automate-process AC02: run the skill once with the human on a real process (writes in `~/.claude/skills/`), then close the plan.

## Blockers and pending decisions

- 🔴 Push and PR of `fix/hook-posix-shell`, and 2.0.1 → human decides
- 🔴 automate-process AC02 needs a trial with the human → blocks closing that plan
- 🔴 Delete the merged `feat/core-and-domains` (local and origin) and the `snapshot/*` pointer branches → human decides

## Where I left off

- `main` checks fail until the hook fix is merged (dash: `"(" unexpected`). Backlog open: BL-07, 08, 09, 10, 11, 16, 17, 18, 19.
