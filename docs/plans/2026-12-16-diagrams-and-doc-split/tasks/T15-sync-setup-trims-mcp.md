# T15 — sync-setup trims MCP servers and connectors

- **Plan:** [plan.md](../plan.md) · S06 · AC11
- **Blocked by:** —
- **Estimate:** 60-80k
- **Skills:** write-skill

## Goal

- The «Plugins» step also reads the project `.mcp.json` and proposes turning off servers used only now and then with `disabledMcpjsonServers` in `.claude/settings.local.json`, to enable when needed.
- If the claude.ai connectors are unused, it proposes `"env": {"ENABLE_CLAUDEAI_MCP_SERVERS": "false"}` in the same file.
- Same question as the rest of the step; the report lists both.

## Where

- `meta/sync-setup/SKILL.md:31-42` — «Plugins»
- `docs/guides/uninstall.md:35-37` — rows to undo both

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** this commit
- **Tokens:** 40k
- **Locations:** 0 outside

## Notes

—
