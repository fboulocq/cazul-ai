# State

- **Updated:** 2026-12-15
- **Branch:** release/1.2.0 (`fix/band-closed-plan` + `feat/pages-site`)
- **Last commit:** `2c32fec` (main at `a49f9d1`, 1.1.1)
- **Plan:** [README showcase](../docs/plans/2026-12-15-readme-showcase/summary.md) (Closed 2026-12-15)

## Goal

- Cut the initial context of the orchestrator session and of kit subagents, measuring before building.

## Progress

- [x] Kit 1.0.0 published: GitHub `fboulocq/cazul-ai`, tag and release `v1.0.0`, marketplace from GitHub; README PR #1 merged
- [x] 1.1.0 merged (PR #2): unattended mode, project backlog, release leftovers
- [x] 1.1.1 merged (PR #3): README showcase plan closed with summary
- [x] Token measurements (headless `claude -p`, haiku, toy repo, real user settings): implementer first turn 43.4k with `disallowedTools`; `tools:` allowlist (Read, Edit, Write, Bash, PowerShell, Grep, Glob, Skill, WebFetch, WebSearch) 27.2k; + `mcp__plugin_microsoft-docs_microsoft-learn` 28.6k; + `ToolSearch, mcp__*` 27.0k; without `Skill` 15.9k (skills listing goes with the tool). Main session `/context` 47.2k; `ENABLE_CLAUDEAI_MCP_SERVERS=false` -3k; `includeGitInstructions: false` -0.3k; `permissions.deny: ["AskUserQuestion"]` hides the tool (<1k)
- [x] Branch `fix/band-closed-plan`, in `[Unreleased]`, no PR (human's call): band hides Closed/Discarded plans (`3544f25`); sync-setup offers denying `AskUserQuestion` (`1ae8437`); uninstall guide row (`12fd1f8`); `continuity` keeps state fresh: close links `summary.md`, update after publishing, resume rewrites from Git (`c0d8bd8`); agents' extended `disallowedTools`, LSP kept for the implementer (`2c2c39d`; re-measured: implementer 29.7k, researcher 26.0k, MCP and skills still used)
- [x] MCP/Skill battery (implementer sonnet, researcher haiku, single runs): `mcp__*` in a `tools:` allowlist does not grant MCP tools (ToolSearch finds them but cannot load them; falls back to WebFetch); exact `mcp__plugin_<p>_<s>` does. Without `Skill` the subagent loads a skill only when given its path, never on its own. Extended `disallowedTools` (hybrid: + Artifact*, Cron*, worktrees, LSP, Monitor, SendMessage, AskUserQuestion, plan mode, `mcp__claude_ai_*`…): implementer 29.7k, researcher 26.0k first turn, MCP still works
- [x] Backlog trimmed (human, 2026-12-15): BL-03 and BL-04 dropped, BL-06 done by the human; BL-05 readme example rebuilt from the current README (`5e4b539`); BL-02 real `language-*` sessions run: all three ask memory, `Docs language` and backlog, create no `.cazul/`, answer in the request's language
- [x] BL-01: optional `Implemented` `Time` (harness `duration_ms`), summed per stage and in total in `summary.md`, validated by `check_plan.ps1` (`b1923e6`; 385 checker scenarios OK)

## In flight

- None.

## Where I left off

- Band, sync-setup, continuity and agents changes committed on `fix/band-closed-plan`, reviewed, validator OK; real sync-setup session not run (quota). Merged branches `docs/readme-showcase` and `fix/release-leftovers` deleted. Open after BL-05: template `documentation-conventions/assets/readme.md` still prescribes the old layout (banner, badges, `## Index`); `docs/assets/banner.png` is unused.

## Next step

- No hook additions (human, 2026-12-15). Re-run the subagent probe on each Claude Code version to catch new tools.
- Backlog: BL-07. `close-task` now suggests a new session after closing (`fe5bddb`).
- Release 1.2.0 on `release/1.2.0` (human, 2026-12-15: one PR): band, sync-setup, continuity, agents, `Time`, `close-task`, pre-compact text (`6c7e2e1`), band drops agents that end without a report (`02df2f2`) and the Pages site v1 (`d91ac48`). Version bumped; push and PR need the human's OK. After merge: tag `v1.2.0`, the human enables Settings → Pages → Source «GitHub Actions».

## Blockers and pending decisions

- None.
