# Configure cazul-ai

How to tune the kit once it is installed: the plugin options, the settings the kit asks Claude to write, who does each role and what runs in your sessions. Installing is in the [README](../../README.md#install); removing the kit, in the [uninstall guide](uninstall.md).

## Index

- [Options](#options)
- [Autocompact](#autocompact)
- [Permission to run the tests](#permission-to-run-the-tests)
- [Agent roles](#agent-roles)
- [Hooks, style and progress band](#hooks-style-and-progress-band)

## Options

Change them in `/plugin` → Installed → `cazul-ai` → Configure options, or see them with `claude plugin configure cazul-ai@cazul-ai` ([source](https://code.claude.com/docs/en/discover-plugins#manage-installed-plugins)):

| Option | Values | Default |
|---|---|---|
| How the kit starts | `auto` (every session starts with `coordinator`) or `manual` (nothing is added at start; type `/coordinator` or any kit skill when you want it). Both bring back the work in progress after a compaction, in repos with `.cazul/` | `auto` |
| When the code is reviewed | `task` (a reviewer after each task), `stage` (one when each plan stage closes), `final` (a single one after the whole plan is implemented) | `stage` |
| Adversarial review at the end of the plan | on or off (besides the review, two agents look for flaws and a third decides which are real; uses more tokens) | off |
| When the tests are written | `tdd` (first a failing test for each criterion, then the code), `after` (the same agent writes the tests when it finishes each task; a bug still starts with its red run) | `tdd` |
| Design before implementing | glossary, data model, contracts and sensitive calculations: `guided` (one piece at a time, with your approval on each), `proposed` (all four together in a single round), `off` (skipped) | `guided` |
| Mutation testing in the review | the reviewer breaks a rule on purpose and checks that some test fails: `critical` (only in Critical-risk changes, or Moderate if the criterion asks for it), `always` (in Critical and Moderate), `off` (never) | `critical` |
| Compact the conversation | context size at which Claude summarizes the conversation (`270k` or `270000`, minimum 100k), `unchanged` (uses the Claude Code value) or `off` (never compacts) | `270k` |
| Where the autocompact setting is saved | `local` (only for you, `.claude/settings.local.json`) or `shared` (for the whole team, `.claude/settings.json`, goes to Git) | `local` |
| Parallel tasks | 1 to 4: how many plan tasks run at once, each in its own copy of the repo (worktree); the kit merges the results into the plan branch, without push | `1` |
| Unattended mode | `off` (never), `local` (the agent advances approved plans while you are away and commits locally), `branch` (the same, and it may also push the plan branch and open a PR, never touching `main`). It is on only when you also set `Unattended:` in `.cazul/state.md`; the agent never writes that line. It decides adjustments and provisional changes inside an approved plan and stops at model, data, contract or security changes, new dependencies, `main`, merge, tag and deploy (full list in `workflow-conventions`, «Unattended mode»). Rule: `workflow-conventions`, «Unattended mode» | `off` |
| Progress band | on or off (line above the prompt with the agent that is working and the tokens it has used) | on |

Parallel tasks: with `1`, the orchestrator hands out one task at a time in the same tree. With more, it hands out up to that many tasks at once that have no pending `Blocked by` and do not touch the same files. Worktrees, branches and the local merge are in the `ground-rules` skill.

## Autocompact

A plugin cannot change settings, so the kit asks Claude to do it. At session start, the hook compares the «Compact the conversation» option with the file chosen in «Where the autocompact setting is saved» (`autoCompactWindow` and `autoCompactEnabled`) and, if they do not match, asks Claude to edit only those keys, never `~/.claude/`. The change takes effect from the next session. With `local`, it also asks Claude to check with `git check-ignore` that Git ignores the file and, if not, to add it to `.gitignore`. If `CLAUDE_CODE_AUTO_COMPACT_WINDOW` or `DISABLE_AUTO_COMPACT` is set, it overrides the option and the hook says so. `sync-setup` only reminds you of the option; it never writes it.

## Permission to run the tests

The same file holds the rule to run the tests. A plugin cannot ship approved permissions, and without an `allow` rule the subagent that implements with TDD waits for your approval every time it runs the tests (in `claude -p`, it is denied). When the kit records the test command in `.cazul/project.md`, it shows you the exact rule (for example `Bash(npm test*)`, never `Bash(*)`) and writes it under `permissions.allow` only if you say yes. If you say no, it writes nothing and does not ask again.

## Agent roles

The session you open orchestrates; implementing, reviewing and researching are delegated to subagents. The skills do not name models: each person picks them in `<repo>/.cazul/agent-routing.json`, a personal file always kept out of Git (`.git/info/exclude`). Its format is in the `delegate-work` skill.

- `coordinator` creates it from the [agent-routing template](../../plugins/core/skills/delegate-work/assets/agent-routing-template.json) when it is missing; it never overwrites an existing one.
- The template has `sonnet` implement, `opus` review and `haiku` research, plus `"size": "trivial"` rows: `haiku` implements and `sonnet` reviews trivial changes.
- The reviewer is never the agent that implemented the work.
- Effort of the session you open (the orchestrator): `medium` or higher. Measured on Opus over 10 cases (`plugins/core/evals/RUNS.md`, runs 55-56): at `low` it skips `scope-change` and drops the question shape (82%); at `medium` it reaches 93%, above Sonnet's 91%.
- Subagents do not get tools they never use (artifacts, scheduling, worktrees, plan mode, asking the human, claude.ai connectors), which cuts their startup context; project MCP tools and skills stay available.

## Hooks, style and progress band

| Piece | What it does |
|---|---|
| `SessionStart` hook | With «How the kit starts» `manual`, only the compact or resume row below, and only in repos with `.cazul/state.md`. Otherwise: points to `coordinator`, reminds the orchestrating session to delegate code and tests, warns if the kit version recorded in `.cazul/project.md` differs from the installed one, warns if `state.md` passes 6 KB or `project.md` 10 KB, states the project languages and the brevity rule, and checks the autocompact setting |
| `SessionStart` hook on compact or resume | Prints the key sections of `.cazul/state.md` (capped) and asks to read it; a delegated executor rereads its task |
| `PreCompact` hook | Silent in a repo without `.cazul/` when «How the kit starts» is `manual`. Says what the summary must keep, including what `state.md` does not have yet (the human's standing constraints and approvals, uncommitted changes, background work still running); with no plan, the request in progress |
| Progress band | A line above the prompt with the subagent that is working and its tokens; with no subagent running and a plan open, the plan's stage, criteria and tokens. Turned off with the «Progress band» option |
| `Mentor` output style | Optional. Concise answers and, after a non-obvious decision, a «★ Why this way» block of up to 2 bullets. Pick it with `/output-style` |

---

Last updated: 2026-12-14
