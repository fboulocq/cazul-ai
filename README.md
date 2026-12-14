<a id="top"></a>

<div align="center">

<img width="100%" src="docs/assets/banner.png" alt="cazul-ai wordmark with two blue waves" />

<p><strong>Give your agent a method: it scopes with you, delegates, gets the work reviewed and closes with evidence.</strong></p>

<p>
<img src="https://img.shields.io/badge/version-1.0.0-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="Version 1.0.0">
<img src="https://img.shields.io/badge/for-Claude%20Code-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="For Claude Code">
<img src="https://img.shields.io/badge/license-MIT-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="License MIT">
</p>

<p>
<a href="#install"><strong>Install</strong></a> &bull;
<a href="#what-to-tell-the-agent"><strong>What to tell it</strong></a> &bull;
<a href="#uninstall"><strong>Uninstall</strong></a> &bull;
<a href="CHANGELOG.md"><strong>Changelog</strong></a> &bull;
<a href="README.es.md"><strong>Español</strong></a>
</p>

</div>

Your agent writes code, but it half understands the request, starts every session from scratch and says «done» without proof. cazul-ai is a Claude Code plugin that gives it a method, memory between sessions and evidence. It is stack-agnostic: skills for a specific stack (for example .NET) live outside the kit, in your user skills or the project's.

The name stands for «Costa Azul AI»: it is named after Costa Azul, a coastal town in Buenos Aires, Argentina, where the author lives.

The skills are in English. The agent talks to you in the language of the `Language` line of `.cazul/project.md` and writes what people read in the repo (plans, reviews, docs) in the language of the `Docs language` line. It asks you for the docs language instead of guessing it; without that line, `Language` applies.

> **Status:** version 1.0.0, Claude Code only.

## Index

- [Why it exists](#why-it-exists)
- [How a session flows](#how-a-session-flows)
- [What to tell the agent](#what-to-tell-the-agent)
- [Install](#install)
- [Options](#options)
- [Agent roles](#agent-roles)
- [Hooks, style and progress band](#hooks-style-and-progress-band)
- [Uninstall](#uninstall)
- [Troubleshooting](#troubleshooting)
- [Contents](#contents)
- [Developing the kit](#developing-the-kit)

## Why it exists

An agent without a method fails in the same ways every time:

| Problem | What the kit does |
|---|---|
| It builds what it understood, not what you wanted | Scopes the change with you before touching code and writes the scope down |
| Every session starts from scratch | Keeps commands, decisions and progress in `.cazul/` so «continue» picks up where you left off |
| It reviews its own work | One agent implements and a new, separate agent reviews |
| It says «done» without proof | Every criterion closes with evidence: a test or a run in the app |
| It erodes the structure one file at a time | Each new file goes where the project map says |

## How a session flows

<img width="100%" src="docs/assets/coast.png" alt="Abstract coastline with a path through four steps: scope, implement, review, close" />

You open Claude Code and say «catch up». The agent reads the project memory and tells you where you left off. You ask for a change: first it asks what is unclear, a few questions at a time and with its recommendation, and it classifies the risk. If the risk is low, you agree on it in the chat; otherwise it builds a plan you approve. Then it delegates the implementation, has another agent review it and tells you when there is something for you to decide.

What each step costs depends on the risk:

| Risk | Plan | Review |
|---|---|---|
| Low | No: the scope stays in the chat | Optional |
| Moderate | Yes | Another agent, focused |
| Critical | Yes | Another agent, with reinforced checks |

Every skill and the whole flow, drawn: [Kit skills](docs/skills.md).

## What to tell the agent

| You write | What happens |
|---|---|
| `catch up` | It reads the memory and tells you where you left off and what is left to decide |
| `scope, don't implement: <change>` | It investigates, asks you and classifies the risk; it does not touch code |
| `diagnose: <symptom>` | It reproduces the bug and looks for the cause, without fixing it |
| `implement it` | It delegates the implementation of the approved scope |
| `continue` | It resumes from `.cazul/state.md`, also in another session |
| `close it` | It checks the evidence and closes the plan |

## Install

Requirements:

- [Claude Code](https://code.claude.com/docs/en/overview).
- On Windows, Git Bash (Git for Windows): the hooks run with `sh` ([source](https://code.claude.com/docs/en/hooks#failed-hooks-on-windows-without-git-bash)).

From your shell, add the marketplace and install the plugin:

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

Or in one step, inside a Claude Code session (v2.1.275 or later):

```text
/plugin install cazul-ai --marketplace fboulocq/cazul-ai
```

It is installed at user scope: in every session, the `SessionStart` hook points the agent to the `coordinator` skill. The skills are invoked as `/cazul-ai:<skill>`. The kit adds no network calls or telemetry.

| To | How |
|---|---|
| Turn it off in one project | `claude plugin disable cazul-ai@cazul-ai --scope local` (only you) or `--scope project` (the team), or Space on the plugin in `/plugin`. Local wins over project, and project over user ([source](https://code.claude.com/docs/en/discover-plugins#choose-an-install-scope)) |
| Get a new version | `claude plugin update cazul-ai@cazul-ai`, or `/plugin` → Marketplaces → `cazul-ai` → Update marketplace; auto-update is off by default for this marketplace ([source](https://code.claude.com/docs/en/discover-plugins#keep-plugins-updated)) |
| Bring a repo's `.cazul/` up to date | When the hook warns that the kit version changed, the `sync-setup` skill; it also offers to leave enabled only the plugins the repo uses (its «Plugins» step) |
| Remove the Git attribution | Set `attribution` in `~/.claude/settings.json` by hand; details in the `git-conventions` skill |

## Options

Change them in `/plugin` → Installed → `cazul-ai` → Configure options, or see them with `claude plugin configure cazul-ai@cazul-ai` ([source](https://code.claude.com/docs/en/discover-plugins#manage-installed-plugins)):

| Option | Values | Default |
|---|---|---|
| When the code is reviewed | `task` (a reviewer after each task), `stage` (one when each plan stage closes), `final` (a single one after the whole plan is implemented) | `stage` |
| Adversarial review at the end of the plan | on or off (besides the review, two agents look for flaws and a third decides which are real; uses more tokens) | off |
| When the tests are written | `tdd` (first a failing test for each criterion, then the code), `after` (the same agent writes the tests when it finishes each task; a bug still starts with its red run) | `tdd` |
| Design before implementing | glossary, data model, contracts and sensitive calculations: `guided` (one piece at a time, with your approval on each), `proposed` (all four together in a single round), `off` (skipped) | `guided` |
| Mutation testing in the review | the reviewer breaks a rule on purpose and checks that some test fails: `critical` (only in Critical-risk changes, or Moderate if the criterion asks for it), `always` (in Critical and Moderate), `off` (never) | `critical` |
| Compact the conversation | context size at which Claude summarizes the conversation (`270k` or `270000`, minimum 100k), `unchanged` (uses the Claude Code value) or `off` (never compacts) | `270k` |
| Where the autocompact setting is saved | `local` (only for you, `.claude/settings.local.json`) or `shared` (for the whole team, `.claude/settings.json`, goes to Git) | `local` |
| Parallel tasks | 1 to 4: how many plan tasks run at once, each in its own copy of the repo (worktree); the kit merges the results into the plan branch, without push | `1` |
| Progress band | on or off (line above the prompt with the agent that is working and the tokens it has used) | on |

Parallel tasks: with `1`, the orchestrator hands out one task at a time in the same tree. With more, it hands out up to that many tasks at once that have no pending `Blocked by` and do not touch the same files. Worktrees, branches and the local merge are in the `git-conventions` skill.

### Autocompact

A plugin cannot change settings, so the kit asks Claude to do it. At session start, the hook compares the «Compact the conversation» option with the file chosen in «Where the autocompact setting is saved» (`autoCompactWindow` and `autoCompactEnabled`) and, if they do not match, asks Claude to edit only those keys, never `~/.claude/`. The change takes effect from the next session. With `local`, it also asks Claude to check with `git check-ignore` that Git ignores the file and, if not, to add it to `.gitignore`. If `CLAUDE_CODE_AUTO_COMPACT_WINDOW` or `DISABLE_AUTO_COMPACT` is set, it overrides the option and the hook says so. `sync-setup` only reminds you of the option; it never writes it.

### Permission to run the tests

The same file holds the rule to run the tests. A plugin cannot ship approved permissions, and without an `allow` rule the subagent that implements with TDD waits for your approval every time it runs the tests (in `claude -p`, it is denied). When the kit records the test command in `.cazul/project.md`, it shows you the exact rule (for example `Bash(npm test*)`, never `Bash(*)`) and writes it under `permissions.allow` only if you say yes. If you say no, it writes nothing and does not ask again.

## Agent roles

The session you open orchestrates; implementing, reviewing and researching are delegated to subagents. The skills do not name models: each person picks them in `<repo>/.cazul/agent-routing.json`, a personal file always kept out of Git (`.git/info/exclude`). Its format is in the `delegate-work` skill.

- `coordinator` creates it from the [agent-routing template](flow/delegate-work/assets/agent-routing-template.json) when it is missing; it never overwrites an existing one.
- The template has `sonnet` implement, `opus` review and `haiku` research, plus `"size": "trivial"` rows: `haiku` implements and `sonnet` reviews trivial changes.
- The reviewer is never the agent that implemented the work.

## Hooks, style and progress band

| Piece | What it does |
|---|---|
| `SessionStart` hook | Points to `coordinator`, reminds the orchestrating session to delegate code and tests, warns if the kit version recorded in `.cazul/project.md` differs from the installed one, warns if `state.md` passes 6 KB or `project.md` 10 KB, states the project languages and the brevity rule, and checks the autocompact setting |
| `SessionStart` hook on compact or resume | Prints the key sections of `.cazul/state.md` (capped) and asks to read it; a delegated executor rereads its task |
| `PreCompact` hook | Says what the summary must keep, including what `state.md` does not have yet |
| Progress band | A line above the prompt with the subagent that is working and its tokens; with no subagent running and a plan open, the plan's stage, criteria and tokens. Turned off with the «Progress band» option |
| `Mentor` output style | Optional. Concise answers and, after a non-obvious decision, a «★ Why this way» block of up to 2 bullets. Pick it with `/output-style` |

## Uninstall

1. Uninstall the plugin: `/plugin` → Installed → `cazul-ai` → Uninstall, or from your shell:

   ```bash
   claude plugin uninstall cazul-ai@cazul-ai
   ```

   If you installed it at another scope, add `--scope project` or `--scope local`.
2. Remove the marketplace:

   ```bash
   claude plugin marketplace remove cazul-ai
   ```

3. In each repo where you used the kit, remove what it left, if you no longer want it:

   | What | Where | How to remove it |
   |---|---|---|
   | Project memory | `.cazul/` | Delete the folder; if it was versioned, commit the deletion |
   | Its line in the Git exclude file | `.git/info/exclude` | Delete the `.cazul/` line (memory outside Git) or the `.cazul/agent-routing.json` line (versioned memory) |
   | Autocompact setting | `.claude/settings.local.json` or `.claude/settings.json` | Delete `autoCompactWindow` and `autoCompactEnabled` |
   | Permission rules | Same file | Delete the rules the kit proposed and you accepted under `permissions.allow`: the test rule (for example `Bash(npm test*)`) and any rule for an MCP tool or a command the work needed |
   | Plugins turned off per repo | `.claude/settings.local.json` | Delete the `"<plugin>@<marketplace>": false` entries under `enabledPlugins` that the `sync-setup` «Plugins» step set |
   | Git ignore for the local settings | `.gitignore` | Delete the `.claude/settings.local.json` line, if Claude added it: the start hook (autocompact), the test permission or the `sync-setup` «Plugins» step can ask for it |
   | Mentor style | `.claude/settings.local.json` | Delete `outputStyle` if you picked Mentor, or pick another style with `/output-style` |
   | Project documentation | `docs/plans/YYYY-MM-DD-*/` and, when used, `docs/audits/`, `docs/technical-design/`, `docs/glossary.md`, `docs/dependencies.md` | They are your project's documentation, written with you: keep them or delete them |

## Troubleshooting

| Symptom | What to do |
|---|---|
| A skill does not trigger | Name it in your request or invoke it: `/cazul-ai:<skill>` |
| The kit does not show up in a repo | Check `/plugin`: it may be turned off in that project (`--scope local` or `project`) |
| The kit is active where you do not want it | `claude plugin disable cazul-ai@cazul-ai --scope local` |
| A project instruction is missing or outdated | Ask it to use the `sync-setup` skill |
| Something goes wrong over and over across sessions or plans | `/cazul-ai:retrospective sessions` analyzes the latest sessions and `/cazul-ai:retrospective plans` the summaries of the latest closed plans, and both propose improvements |

## Contents

| Folder | What is in it |
|---|---|
| `flow/` | The work cycle, from coordinating to closing |
| `conventions/` | Stack-agnostic conventions: design, readability, tests, documentation |
| `analysis/` | Bug diagnosis and audits |
| `communication/` | Deliverables for business |
| `meta/` | Improving the kit and the environment |
| `agents/` | Role agents (implementer, reviewer, researcher) that `delegate-work` uses |
| `hooks/` | `SessionStart` and `PreCompact` hooks and the progress band |
| `output-styles/` | Mentor style, optional |

How it works inside (processes and artifacts): [Technical Design](docs/technical-design/index.md).

## Developing the kit

| To | Command |
|---|---|
| Validate the skills and that `docs/skills.md` lists them and backs its arrows | `pwsh -NoProfile -File scripts/check-skills.ps1` |
| Test the validator | `pwsh -NoProfile -File scripts/test-check-skills.ps1` |
| Test the hooks | `pwsh -NoProfile -File hooks/test-hooks.ps1` |
| Run a real session against a scenario | [run-session guide](docs/guides/run-session.md) |

The scripts need PowerShell 7 (`pwsh`); you only need them to develop the kit, not to use it. The `pre-commit` hook (`git config core.hooksPath .githooks`) runs `check-skills.ps1` when the commit needs it. The version lives in `.claude-plugin/plugin.json` and `CHANGELOG.md`. To create or change a skill, use the `write-skill` skill.

How to contribute: [CONTRIBUTING.md](CONTRIBUTING.md). Thanks: [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md). License: [MIT](LICENSE).

<div align="right"><a href="#top">Back to top</a></div>

---

<div align="center">

Made by [@fboulocq](https://github.com/fboulocq) · [github.com/fboulocq/cazul-ai](https://github.com/fboulocq/cazul-ai)

</div>

Last updated: 2026-12-14.
