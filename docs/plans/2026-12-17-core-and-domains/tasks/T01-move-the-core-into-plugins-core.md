# T01 — Move the core into plugins/core

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 90-130k
- **Skills:** write-skill, git-conventions

## Goal

- Core skills, `agents/`, `hooks/`, `output-styles/` and `.claude-plugin/plugin.json` live under `plugins/core/`; the plugin keeps the name `cazul-ai`.
- Non-core skills move to `plugins/<domain>/skills/` and stay unregistered until S03.
- Folders inside each plugin: `skills/<name>/`; no `flow/` or `conventions/` levels.
- Every relative link and path in skills, hooks, agents and evals points to the new place.

## Where

- `flow/`, `conventions/`, `analysis/`, `meta/`, `communication/` — moved with `git mv`
- `.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` — new paths and plugin source
- `hooks/`, `agents/`, `output-styles/` — moved into `plugins/core/`
- `evals/*/case.yaml`, `tests/sessions/*/scenario.json` — paths

## Done when

- `claude plugin validate plugins/core` passes
- `git status` shows renames, not deletes and adds

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 109k
- **Time:** 8m 37s
- **Locations:** 0 outside, 0 wrong

## Notes

- `evals/` moved to `plugins/core/evals/` because `claude plugin eval` reads evals below the plugin folder.
- `scripts/test-run-session.ps1` fails 11 cases from the hook wording changed in phase 1-2, not from paths → T03.
- Prose naming old folders (README «five areas», `docs/skills.md` headings) and links to phase-2 deleted skills in `docs/technical-design/` → T08.
- Risk: `plugins/core/evals/_fixture/orders-repo.sh` reads repo-root paths; checked in T04.
