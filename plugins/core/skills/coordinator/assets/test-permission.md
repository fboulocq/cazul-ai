# Permission to run the tests

A plugin cannot ship permission rules, and without an `allow` rule a subagent's test run waits for approval (in `claude -p`, it is denied). When you record or verify the test command, check whether the settings file (`${user_config.autocompact_file}`, default `local`: `local` → `.claude/settings.local.json`, `shared` → `.claude/settings.json`) already has a matching rule.

1. If there is no matching rule, show the human the exact rule for that command and tool: `Bash(npm test*)`, or `PowerShell(*test-check-skills.ps1*)` when it runs from the PowerShell tool (a `pwsh *` pattern does not match every way an agent invokes a script). Never `Bash(*)` or a broader wildcard. The same applies to anything else the work will call that would wait for approval: an MCP tool (its exact name, `mcp__<server>__<tool>`, not the whole server) or a command a subagent runs.
2. Only with the human's yes, add it under `permissions.allow` of that file, without touching other keys or `~/.claude/`. With `local`, the file must stay out of Git (same `git check-ignore` check as the autocompact setting). Without the yes, write nothing.
3. Ask once per project: a refusal is noted in the Status column of that command in `## Commands`, and it is not asked again.
