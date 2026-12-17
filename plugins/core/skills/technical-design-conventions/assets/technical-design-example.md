<!-- Reference example: cazul-ai Technical Design, shortened, in the single-template format (assets/technical-design.md). It shows the expected level; the data and links come from that repo. With no database, it has no ERD but «State files». -->
# cazul-ai Technical Design

> **Status:** implemented; describes version 1.0.0. Approval: not applicable, it is a description of what exists.

## Index

- [Processes](#processes)
- [State files](#state-files)
- [Context and scope](#context-and-scope)
- [Architecture](#architecture)
- [Risks and assumptions](#risks-and-assumptions)
- [Sources and decisions](#sources-and-decisions)

## Processes

### Start a session with the kit

- **Trigger:** the agent opens, resumes, clears or compacts a session in a project with the plugin installed.
- **Steps:**
  1. The `SessionStart` hook (`hooks/session-start.sh`, run with `sh`) compares the kit version recorded in `.cazul/project.md` with the installed one.
  2. It tells the agent to use `coordinator` as the entry point, unless a delegated assignment says otherwise.
  3. `coordinator` reads `.cazul/state.md` and picks the skill for the next step.
- **If it fails:** if the hook does not run or takes more than 5 seconds, the session goes on without the notice; the human can invoke `coordinator` by name. If the version differs, it only warns: `sync-setup` is what updates `.cazul/`, with permission.

### Validate the kit before committing

- **Trigger:** a `git commit` in the kit repo (`pre-commit` hook) or a manual run of `scripts/check-skills.ps1`.
- **Steps:**
  1. The script reads the skills without modifying them.
  2. It checks frontmatter, names, `plugin.json`, links, retired terms and that no models are named.
  3. It lists each problem with its file.
- **If it fails:** it exits with code 1 and the commit is not made; fix it and commit again. The script never fixes anything on its own.

## State files

The kit has no database: its state is Markdown and JSON files.

| State file | What it stores | Who writes it and when |
|---|---|---|
| `.cazul/project.md` | The project's commands, conventions and kit version | `coordinator` when it recognizes the project; `sync-setup` when reconciling, with permission |
| `.cazul/state.md` | Where the work stands | `coordinator`, at every step forward |
| `.cazul/agent-routing.json` | Which executor fills each role | `coordinator` or `sync-setup` from the template; afterwards, the person by hand |
| `docs/plans/<plan>/plan.md` | Scope, criteria and evidence of a change | `scope-change` creates it; `implement-task` and `close-task` mark it |
| `CHANGELOG.md` and `.claude-plugin/plugin.json` | Kit changes and version | Whoever closes a task and whoever prepares a version |

How the plan's fields relate: skill `workflow-conventions`.

## Context and scope

The kit gives a coding agent a working method that survives across sessions. It is solved without a server: everything is files the agent reads (skills in Markdown) and scripts that validate them.

| In scope | Out of scope |
|---|---|
| Skills for Claude Code | Running or hosting agents |
| PowerShell 7 validators | Windows PowerShell 5.1 support |
| `SessionStart` and `PreCompact` hooks | Hooks for other agents |

## Architecture

The kit is a set of Markdown skills grouped by category, plus validator scripts, two hooks and a progress band; there is no server, so there are no layers to separate. Each rule lives in one skill and the others name it, so a change touches one file. Models stay outside the kit: skills name roles, and each person chooses tool and model per role in `<repo>/.cazul/agent-routing.json`, kept out of Git.

## Risks and assumptions

| Risk, assumption or open topic | Impact | Mitigation or next step |
|---|---|---|
| A skill does not activate | The agent goes on without the method | `coordinator` picks the skill for the step; the human can invoke it by name |
| The agent skips a limit of the method when the case looks easy | Changes without the evidence the plan asks for | Tests in real sessions and explicit rules («even if the cause seems obvious») |

## Sources and decisions

- [README](../../../README.md) and `.claude-plugin/plugin.json` (version).

---

Owner: the kit maintainer. Last updated: 2026-12-14. Last verified: 2026-12-14, against the repo on `main`.
