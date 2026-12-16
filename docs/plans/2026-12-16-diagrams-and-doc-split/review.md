# Review — Diagrams, a smaller documentation skill and leaner subagents

- **Plan:** [plan.md](plan.md)

## S01 — round 1

- **What happened:** `61f7e0f..0e4c8f1` · Claude Code · opus · low · no blockers
- **Impact:** S01; AC01-AC03 met; check-skills, test-check-skills and `claude plugin validate .` pass; moved text compared line by line against `61f7e0f`

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Suggestion | `docs/skills.md:75,85` | The two new skills are listed as called by `another skill`; the row they came from was `both` and their descriptions trigger on a direct request | The catalog says a human never calls them | Both rows say `both` | Fixed (orchestrator) |
| F02 | Suggestion | `conventions/technical-design-conventions/SKILL.md:74` | «Do not migrate, rename or delete existing design documents without approval» repeats `documentation-conventions`, «Constraints», which line 73 already points to | The same rule in two places can drift | Line 74 deleted | Fixed (orchestrator) |

The second round planned for S01 was not run: no blockers and two one-line fixes.

## S06 — round 1

- **What happened:** `0e4c8f1..5d435c7` · Claude Code · opus · low · 1 blocker
- **Impact:** S02-S06 (final review); AC04-AC10 met, AC11 met after F03; check-skills, test-check-skills, test-hooks (99), test_check_plan (385) and `claude plugin validate .` pass

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F03 | Blocker | `meta/sync-setup/SKILL.md:37` | Said a server in `disabledMcpjsonServers` is enabled again in `/mcp`; the docs say `/mcp` writes other keys and the entry still rejects it ([MCP](https://code.claude.com/docs/en/mcp)) | The server could not be turned back on as told | It says to remove the entry, and «Add as needed» covers it | Fixed (orchestrator) |
| F04 | Suggestion | `meta/sync-setup/SKILL.md:38`, `docs/guides/uninstall.md:37` | The documented setting is `disableClaudeAiConnectors`; `ENABLE_CLAUDEAI_MCP_SERVERS` is a shell override, not documented in a settings `env` | The proposal might not apply | It proposes `disableClaudeAiConnectors: true` and notes the desktop-app limit | Fixed (orchestrator) |
| F05 | Suggestion | `meta/sync-setup/SKILL.md:32` | Lost separator in the list of sources | Three sources read as two | Comma restored | Fixed (orchestrator) |
| F06 | Suggestion | `conventions/ground-rules/SKILL.md:34` | «or it replaces longer text» was dropped with the old limit | Fewer up-front diagrams than before | «Brevity» keeps it beside the new trigger | Fixed (orchestrator) |
| F07 | Suggestion | `docs/technical-design/processes.md:34-43` | The scope-change process lacks the outcome question and the `later` answer | The kit's design doc drifts | Both named | Fixed (orchestrator) |
| F08 | Suggestion | `plan.md` AC11 | `tests/sessions/sync-setup` does not exercise AC11 | The stated test does not cover it | AC11's «Tested in» names the text and the docs check | Fixed (orchestrator) |
| F09 | Suggestion | `tasks/T10-…md` «Locations» | The Backlog follow-up in `113d326` was not traced to T10 | Record and change disagree | T10 «Locations» names it | Fixed (orchestrator) |
