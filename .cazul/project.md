# cazul-ai

How to work on this project. Check here before looking for commands or documentation.

- **Kit:** cazul-ai 2.0.0
- **Memory:** versioned
- **Language:** es-AR
- **Docs language:** en
- **Backlog:** docs/backlog.md

<!-- Kit: version of the kit's `plugins/core/.claude-plugin/plugin.json` this file was created or reconciled with. Memory: one option only. Language: language of the conversation with the human. Docs language: language of what is written for people in the repo (skill `ground-rules`, «Language»); if missing, Language applies. Both a standard tag (`es-AR`, `en`, `pt-BR`); `es-AR` implies voseo. One line each, in that format, so a script can read them. -->

## Components

| Path | Stack and version | Version source |
|---|---|---|
| `plugins/<plugin>/skills/` | Skills in Markdown (`SKILL.md`) | `plugins/core/.claude-plugin/plugin.json` (the core; each domain plugin has its own `plugin.json`, same version) |
| `plugins/core/hooks/` | Bash hooks, TSX progress band; tests in PowerShell 7 | `plugins/core/.claude-plugin/plugin.json` |
| `scripts/` | PowerShell 7 (`pwsh`) | `CONTRIBUTING.md` |

## Skills

| When | Skills | Origin |
|---|---|---|
| Creating or changing a skill or an agent | `write-skill` | `cazul-ai-automation` |
| Noting changes or preparing a version | `changelog-conventions` | `cazul-ai-quality` |
| Plugin manifest, hooks, marketplace or output style | — no skill; use code.claude.com/docs | official documentation |
| Scripts in `scripts/` and `plugins/core/hooks/` tests (PowerShell 7) | — no skill; use learn.microsoft.com/powershell | official documentation |

## Structure

Architecture: Claude Code plugin made of skills — source: `README.md`, `docs/technical-design/index.md`. Up to six rows (skill `design-principles`).

| What | Where |
|---|---|
| Skill | `plugins/<plugin>/skills/<name>/SKILL.md`; plugins `core`, `operations`, `data`, `performance`, `quality`, `automation`, `unlisted` |
| Skill templates and long detail | `plugins/<plugin>/skills/<name>/assets/` |
| Agents, output style and types | `plugins/core/agents/`, `plugins/core/output-styles/`, `plugins/core/types/` |
| Hooks and their tests | `plugins/core/hooks/` |
| Validators and their tests; real-session scenarios | `scripts/`; `tests/sessions/` |
| Skill index, Technical Design, guides; plans | `docs/skills.md`, `docs/technical-design/`, `docs/guides/`; `docs/plans/` (created by the first plan) |

## Commands

| Action | Command | Directory | Status |
|---|---|---|---|
| Validate skills | `pwsh -NoProfile -File scripts/check-skills.ps1` | root | ✅ verified 2026-12-14 |
| Test | `pwsh -NoProfile -File scripts/test-check-skills.ps1` | root | ✅ verified 2026-12-14 |
| Test plan checker | `pwsh -NoProfile -File plugins/core/skills/workflow-conventions/assets/test_check_plan.ps1` | root | ✅ verified 2026-12-14; 375 scenarios |
| Test hooks | `pwsh -NoProfile -File plugins/core/hooks/test-hooks.ps1` | root | ✅ verified 2026-12-14; times each script (< 1 s), so a slow start can fail it: rerun |
| Test run-session | `pwsh -NoProfile -File scripts/test-run-session.ps1` | root | ✅ verified 2026-12-14; ~30 s |
| Validate plugin | `claude plugin validate plugins/core` | root | ✅ verified 2026-12-14; also without login (empty `CLAUDE_CONFIG_DIR`) |
| Test progress band module | `claude plugin test plugins/core` | root | ✅ verified 2026-12-14; 11 tests, no login needed |
| CI | `.github/workflows/checks.yml`, job `checks`, on pull requests and push to `main`: every check above but the real session | — | ✅ verified 2026-12-14 on ubuntu-latest (PR #1); ~1.5 min |
| Real session | `pwsh -NoProfile -File scripts/run-session.ps1 -Scenario <scenario>` | root | ✅ verified 2026-12-14 with scope-change (sonnet); ~33 s, ~51k tokens; uses the human's plan quota, ask first |

## Where to look

- Installation and contents: `README.md` (Spanish: `README.es.md`).
- Repo rules: `AGENTS.md`; contributing: `CONTRIBUTING.md`.
- Changes: `CHANGELOG.md`.
- Dependencies: none yet.
- Technical Design: `docs/technical-design/index.md`.
- Options, agent roles, hooks and progress band: `docs/guides/configuration.md`; problems: `docs/guides/troubleshooting.md`.
- Real-session tests with a toy scenario: `docs/guides/run-session.md`.

## Conventions

- Everything in English; only `README.es.md` and `ACKNOWLEDGMENTS.es.md` in Argentine Spanish with voseo, updated in the same commit as their English counterpart; skill and folder names in English, kebab-case — source: `AGENTS.md`.
- Changes reach `main` only through pull requests — source: `AGENTS.md`, `CONTRIBUTING.md`.
- The kit validator (`check-skills.ps1`) runs in the `pre-commit` hook (`.githooks/`) — source: `CONTRIBUTING.md`.
- When touching a skill or an agent (`plugins/core/agents/`), always with the skill `write-skill`, also in delegated assignments — source: human, 2026-12-14.
- Examples for the human use things from the project itself; no texts in languages or alphabets the human does not understand — source: human, 2026-12-14.

## Learnings

- `pwsh -File script.ps1 -Param a,b` passes `a,b` as a single string → the array is not built → split by commas inside the script.
- `ForEach-Object Name` honors `-WhatIf` and returns nothing in a simulation → use `ForEach-Object { $_.Name }`.
- In `claude plugin test`, the test's hooks receive paths resolved by the host (`C:\repo\a` on Windows) and answer `$` events with `{ value }` → normalize paths in the fakes.
- Executors underestimate their own tokens → record the harness count (`subagent_tokens`) in `Implemented`, not the executor's guess.
- Reviews cost more than a flat per-stage guess (~95k per one-round stage, 150-170k with a second round) → estimate the `Size` Reviews row per stage, with a second round for stages that change the checker or skills broadly.
- In Bash, `grep -c` that counts 0 exits with 1 and stops an `&&` chain: a write chained after it silently does not run → do not chain writes after `grep -c`, or end it with `|| true`.
- Testing a skill with a new agent (`claude -p`): `--allowedTools` accepts several values and swallows the prompt → pass the prompt via stdin; `PowerShell(pwsh *)` does not match every way the agent invokes a script → use `PowerShell(*<script>.ps1*)`.
- In `pwsh` on Windows every startup takes ~4 s → tests that open a `pwsh` per scenario take minutes.
- Subagents implementing used `sed -i` although the assignment forbade it → the assignment alone is not enough → when supervising, check `git ls-files --eol` of what was touched and restore with `git checkout -- <file>` if it ended up CRLF.
- Editing with `sed`, heredocs or `python -c` from Bash eats the `\` (a regex `[\\/]` became `[\/]`; a `\r` in a path turned into a carriage return) → for text with backslashes, use Edit/Write; when supervising, compare the regexes against the lines the diff removed.
- An implementer added the CHANGELOG bullet under every `### Changed`, also in published versions → when supervising, `git diff -- CHANGELOG.md` must touch only `[Unreleased]`.
- Every test `claude -p` comes out of the human's plan quota: 7 scenarios in parallel with Opus consumed it quickly → before a batch, say how much it consumes and run one at a time, with Sonnet if it is enough.
- A delegated implementer may skip loading `write-skill` with the tool even when the assignment lists it → for tasks that edit skills, the assignment says to call the Skill tool for `write-skill` first and report the loaded list.
- A failing real-session `expected` can be the scenario's fault: before copying a rule into a skill to satisfy it, check the owner skill.
- Factor: a task that changes `check_plan.ps1` and adds test scenarios costs ~130-150k against 80-110k estimated (source: kit maintainer) → estimate it from ~130k; pure skill-text tasks land at 76-92k.
- Factor: a task that adds or changes ≤ 3 lines in one skill estimates 30-50k (source: kit maintainer).
- Factor: a task that adds reference sentences (naming a rule, no new rule) to 1-3 skills costs 47-59k, whatever the number of skills (source: [backlog plan summary](../docs/plans/2026-12-14-project-backlog/summary.md)) → estimate it at 50-65k.
- Factor: a hook change with its `test-hooks.ps1` scenarios costs about 70k; estimate it at 70-90k (source: [unattended plan summary](../docs/plans/2026-12-14-unattended-mode/summary.md)).
