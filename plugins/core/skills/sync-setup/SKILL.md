---
name: sync-setup
description: Bring `.cazul/` up to date with the kit templates. Use when the hook warns the kit version changed, something in `.cazul/` is missing or a kit config update is requested.
---

# Sync setup

## Steps

1. **Read the versions.** The installed one, in the kit's `.claude-plugin/plugin.json` (two folders above this skill), and the recorded one, in the `Kit` line of `.cazul/project.md`. With no record, warn that what changed cannot be narrowed down.
   - **Published one.** Find the kit's marketplace (`cazul-ai@<marketplace>`) in `~/.claude/plugins/known_marketplaces.json`. If its source is a local directory, skip this check: the kit is read in place. Otherwise run `claude plugin marketplace update <marketplace>` and read `version` in `.claude-plugin/plugin.json` under its `installLocation`. If it is newer than the installed one, stop before step 2: give the human `claude plugin update cazul-ai@<marketplace>` and tell them to run `sync-setup` in a new session, since skills and hooks load at start. If the update fails (no network), say so and go on with the installed one.
2. **Compare each file with its current template.** Show the diff of each one and what is added, changed or left over.

   | File | Template (owner skill) |
   |---|---|
   | `.cazul/project.md` | `coordinator` |
   | `.cazul/state.md` | `coordinator` |
   | `.cazul/agent-routing.json` | `delegate-work` |

   - Keep the project's own content: project data, rows and criteria set by the human. What no longer exists in the template is proposed for removal, never removed on its own.
   - If `## Skills` of `project.md` names a skill the kit renamed, propose the new name in that row; it is applied with the file's confirmation (step 3). The renames are in the **Incompatible** entries of the kit's `CHANGELOG.md`, next to `.claude-plugin/`: those of `[Unreleased]` and of the versions after the recorded one (with no recorded version, all of them).
   - If a file is missing, propose creating it from its template (for `agent-routing.json`, skill `delegate-work`).
   - If `project.md` has no `Language` line, propose it from the language of the human's message and confirm it before writing it; if `Docs language` is also missing, ask for it in the same confirmation, without proposing a value. If it has `Language` but no `Docs language`, ask the human for it (do not infer it or propose a value, as `coordinator` does in step 2) and add it with the answer.
   - If `project.md` has no `Backlog` line, ask once whether to keep a backlog (skill `documentation-conventions`, «Backlog»), in the same confirmation as the other missing-line questions, not as a separate round. Record the answer in a `Backlog` line as `coordinator` does (its template); a decline is recorded with its date and not asked again.
   - If `## Commands` of `project.md` has a test command (even one not run yet) and the settings file has no `allow` rule for it, offer it as `coordinator` does («Maintaining `project.md`»), as one more option in the confirmation of step 3. Skip it only if that command's Status records a refusal.
   - Review `agent-routing.json` row by row against what is available now, not only against the template (a row equal to the template can be stale). Report each mismatch and propose the change with the file's confirmation (step 3); only `model` and `effort` change, and the human's criteria and rows stay (format: skill `delegate-work`, «Format»); the exception is a file that lacks the template's `Implement` row with `"size": "trivial"`: offer to add it; if the human declines, add to `criteria` the text "No trivial Implement row: the orchestrator makes trivial changes" and do not offer it while that text is there.
     - Models: the `model` values the `Agent` tool accepts in this session. Report a row whose alias no longer exists, and a model the session offers that no row uses.
     - A preference the human recorded in `.cazul/` (`state.md`, `project.md`; for example «always model X with effort Y») that contradicts a row: propose it as the change to that row.
3. **Ask for confirmation per file** (the missing-line questions, `Backlog` included, go together in the one for `project.md`) and apply only what is confirmed. At the end, write the installed version in the `Kit` line of `project.md`.
4. **Remind about autocompact** (optional). It is set in `/config`, plugin options «Compact the conversation» and «Where the autocompact setting is saved» (values and how the hook applies them: `docs/guides/configuration.md`, «Autocompact»), from the next session. `/context` shows the active threshold; `CLAUDE_CODE_AUTO_COMPACT_WINDOW` or `DISABLE_AUTO_COMPACT`, if defined, override the option. `sync-setup` never writes or changes it on its own.
5. **Plugins.** Each repo enables only the plugins it uses; it trims context.
   1. Read, without writing: installed plugins (`claude plugin list`, or `~/.claude/plugins/installed_plugins.json`, keys `plugin@marketplace`), user-scope MCP servers (`mcpServers` in `~/.claude.json`) and the project `.mcp.json`.
   2. Propose which ones this repo uses: always `cazul-ai`; the stack's plugins (per `.cazul/project.md`); an MCP a kit skill needs here (for example Playwright if there is a web UI to verify in the running app, or the stack's docs MCP).
   3. Ask the human once, with the proposal. With the yes:
      - Merge `"enabledPlugins": {"<plugin>@<marketplace>": false}` for each unused plugin into `.claude/settings.local.json`, keeping its other keys; create it if missing and check it is git-ignored (the repo's or the global ignore).
      - For unused user-scope MCP servers, tell the human to turn them off in `/mcp` (stored per project by the app).
      - For servers of the project `.mcp.json` used only now and then, merge `"disabledMcpjsonServers": ["<server>"]` into the same file, keeping its other keys (same git-ignore check). `/mcp` cannot turn it back on: to use it again, remove it from that list ([MCP](https://code.claude.com/docs/en/mcp)).
      - If the claude.ai connectors are unused here, merge `"disableClaudeAiConnectors": true` into the same file, keeping its other keys (same git-ignore check). In the desktop app's local sessions it may not apply; check `/mcp` in the next session and report what you saw.
      - Remind `/reload-plugins`; MCP changes apply in the next session.
      - In the same question, propose denying `AskUserQuestion` here, on by default (the human can decline): questions then come in prose with options, recommendation first and its consequence (skill `coordinator`, «Interview»), and a bare tool name in `permissions.deny` removes the tool from the context ([permissions](https://code.claude.com/docs/en/permissions)). With the yes, merge `"permissions": {"deny": ["AskUserQuestion"]}` into the same file, keeping its other keys and existing deny entries (same git-ignore check). Already denied: report it up to date and do not ask.
   4. **Add as needed.** When a skill needs a plugin or MCP that is disabled here, stop, propose enabling it (remove its `false`, or its entry in `disabledMcpjsonServers`) and act on the yes.
   - Skills synced from claude.ai, Claude Code built-ins and personal skills in `~/.claude/skills` cannot be turned off per project.
6. **Report** the published version check, each check of step 2 and the plugins step (the disabled `.mcp.json` servers, the claude.ai connectors and the `AskUserQuestion` deny included) as up to date, applied, pending or not applicable, with the reason; the test `allow` rule always appears.

## Constraints

- Write nothing without confirmation per file.
- Never install or update the plugin; the human does it.
- Do not touch `~/.claude/settings.json` or other configuration of the human.
- Never disable `cazul-ai`; never touch `~/.claude.json` (the app rewrites it while running). Touch `.claude/settings.json` (shared) only to add the test `allow` rule with the human's yes (`coordinator`, «Permission to run the tests»), nothing else in it.
- Do not create `AGENTS.md`.
