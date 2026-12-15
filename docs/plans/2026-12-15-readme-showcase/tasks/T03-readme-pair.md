# T03 — README pair

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T01, T02
- **Estimate:** 90-130k
- **Skills:** documentation-conventions

## Goal

- `README.md` becomes the approved [prototype](../prototype/README.md), with the real `wordmark.png` and the uninstall guide from T01; Markdown image syntax.
- `README.es.md`: the same content in es-AR with voseo; quoted plan excerpts stay in English, marked as such; Spanish anchors consistent.
- Keep the `#install` anchor (inbound from the guides) and the five-area Contents list (`meta/write-skill/SKILL.md:15`). Drop `<a id="top">` if nothing links it.
- Delete `docs/assets/coast.png` and `docs/assets/hl-*.png`.
- One commit for both READMEs (AGENTS.md, «Language»).

## Where

- `README.md` — whole file
- `README.es.md` — whole file
- `docs/assets/coast.png`, `docs/assets/hl-1-plan-evidence.png` … `hl-5-roles.png` — delete

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- A link and anchor check of both READMEs and the guides finds nothing broken; `v1.1.0` links exist (`gh api repos/fboulocq/cazul-ai/contents/<path>?ref=v1.1.0`)
- `git grep -n "coast.png\|hl-[1-5]" -- ':!docs/plans'` is empty
- `git ls-files --eol README.md README.es.md` shows LF

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `f1af737`
- **Tokens:** 76k
- **Locations:** 0 outside, 0 wrong

## Notes

- Orchestrator adjustments: the `hooks/session-start.sh` citation in both READMEs moved from `:68-83` to `:69-83` (the block starts at 69).
