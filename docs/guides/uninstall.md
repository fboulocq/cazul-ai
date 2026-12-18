# Uninstall cazul-ai

How to remove the kit from your machine and what it leaves in each repo where you used it. Installing is in the [README](../../README.md#install); options and settings the kit writes, in the [configuration guide](configuration.md); problems in a session, in the [troubleshooting guide](troubleshooting.md).

## Index

- [Remove the plugin and the marketplace](#remove-the-plugin-and-the-marketplace)
- [Clean each repo](#clean-each-repo)

## Remove the plugin and the marketplace

1. Uninstall the plugin: `/plugin` → Installed → `cazul-ai` → Uninstall, or from your shell:

   ```bash
   claude plugin uninstall cazul-ai@cazul-ai
   ```

   If you installed it at another scope, add `--scope project` or `--scope local`. Uninstall each domain plugin you added the same way, for example `claude plugin uninstall cazul-ai-operations@cazul-ai`.
2. Remove the marketplace:

   ```bash
   claude plugin marketplace remove cazul-ai
   ```

## Clean each repo

In each repo where you used the kit, remove what it left, if you no longer want it:

| What | Where | How to remove it |
|---|---|---|
| Project memory | `.cazul/` | Delete the folder; if it was versioned, commit the deletion |
| Its line in the Git exclude file | `.git/info/exclude` | Delete the `.cazul/` line (memory outside Git) or the `.cazul/agent-routing.json` line (versioned memory) |
| Autocompact setting | `.claude/settings.local.json` or `.claude/settings.json` | Delete `autoCompactWindow` and `autoCompactEnabled` |
| Permission rules | Same file | Delete the rules the kit proposed and you accepted under `permissions.allow`: the test rule (for example `Bash(npm test*)`) and any rule for an MCP tool or a command the work needed |
| Plugins turned off per repo | `.claude/settings.local.json` | Delete the `"<plugin>@<marketplace>": false` entries under `enabledPlugins` that the `sync-setup` «Plugins» step set |
| `.mcp.json` servers turned off per repo | `.claude/settings.local.json` | Delete the servers under `disabledMcpjsonServers` that the `sync-setup` «Plugins» step set |
| claude.ai connectors turned off per repo | `.claude/settings.local.json` | Delete `"disableClaudeAiConnectors": true`, if you accepted it in the `sync-setup` «Plugins» step |
| `AskUserQuestion` turned off per repo | `.claude/settings.local.json` | Delete `"AskUserQuestion"` under `permissions.deny`, if you accepted it in the `sync-setup` «Plugins» step |
| Git ignore for the local settings | `.gitignore` | Delete the `.claude/settings.local.json` line, if Claude added it: the start hook (autocompact), the test permission or the `sync-setup` «Plugins» step can ask for it |
| Mentor style | `.claude/settings.local.json` | Delete `outputStyle` if you picked Mentor, or pick another style with `/output-style` |
| Project documentation | `docs/plans/YYYY-MM-DD-*/` and, when used, `docs/audits/`, `docs/technical-design/`, `docs/glossary.md`, `docs/dependencies.md`, `docs/backlog.md` | They are your project's documentation, written with you: keep them or delete them |

Last updated: 2026-12-15
