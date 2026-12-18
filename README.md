# cazul-ai (Costa Azul AI)

A Claude Code plugin that makes the agent work like a careful teammate: it agrees the scope with you before touching code, delegates the work, has another agent review it, and closes each promise with evidence. It remembers where you left off between sessions.

Install the core, then add only the domains your app needs.

[Install](#install) · [Domains](#domains) · [How it works](#how-it-works) · [Español](README.es.md)

![cazul-ai: agree → delegate → review → evidence. A Claude Code plugin · Costa Azul AI](docs/assets/wordmark.png)

## Install

Needs [Claude Code](https://code.claude.com/docs/en/overview); on Windows, Git Bash (the hooks run with `sh`).

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

Inside a session: `/plugin install cazul-ai --marketplace fboulocq/cazul-ai`. Then open your repo and say what you want; the agent starts with the `coordinator` skill.

## Domains

The core has the work cycle and the rules every app needs. Everything else is a domain plugin from the same marketplace. You do not need to guess: when a request touches a domain you lack, the agent names the plugin and its command, and waits. It never installs anything.

| Plugin | Adds | Install when |
|---|---|---|
| `cazul-ai-operations` | Logging and its audit, retries and recovery, background jobs, dates and time zones | Any backend app (recommended) |
| `cazul-ai-data` | Archive, purge and restore old rows | A database that grows |
| `cazul-ai-performance` | Find why a flow is slow, benchmark with a baseline | Something is slow or must be measured |
| `cazul-ai-security` | Security audit of a flow with a fix plan | Before exposing a flow, or on a security review |
| `cazul-ai-quality` | Production readiness, test coverage, bug diagnosis, checks in the running app, changelog | Getting ready for production |
| `cazul-ai-automation` | Turn a process you do by hand into tested skills, write skills, retrospectives | You repeat a process, or maintain your own skills |

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

## How it works

```mermaid
flowchart LR
    A(["You ask"]) --> B(["You agree the scope"])
    B --> C["Plan with criteria"]
    C --> D["Built task by task"]
    D --> E["Another agent reviews"]
    E --> F(["Closed with evidence"])
```

Rounded boxes are yours: you agree the scope, approve the plan when the risk is moderate or critical, and allow any push or PR. A small, low-risk change skips the plan and stays in the chat.

| You write | What happens |
|---|---|
| `I want to build <idea>` | It asks the few questions that matter, proposes, and builds the base only after your yes |
| `scope, don't implement: <change>` | It investigates, asks you and classifies the risk; no code |
| `implement it` | It delegates the approved scope and reviews it |
| `continue` | It resumes from `.cazul/state.md`, also in a new session |
| `close it` | It checks the evidence and closes the plan |

## What we measured

The kit is measured with `claude plugin eval` on 23 real cases (scoping, interviews, reviews, audits, resuming work), Sonnet as the yardstick:

- **91-93% average** on the core with 2.0.0, against 90% for the old single plugin ([eval log](plugins/core/evals/RUNS.md)).
- **Effort matters:** Opus at `medium` scored 93%, at `low` 82%. Give the orchestrator `medium` or higher ([configuration](docs/guides/configuration.md)).
- **Questions shape the result:** asking one decision per question, with options and a recommendation, took the new-project case from 40% to 100%.
- **It costs more than one session.** Plans and a separate review buy auditability, not speed.

## What it writes

- `.cazul/` in your repo: commands, decisions and where you left off. You choose whether to version it.
- `docs/plans/` for changes that need a plan.
- Settings and permission rules in `.claude/settings.local.json`, only after you say yes.
- No network calls or telemetry: the hooks are local shell scripts.

## More

[Configuration](docs/guides/configuration.md) · [Every skill](docs/skills.md) · [Uninstall](docs/guides/uninstall.md) · [Troubleshooting](docs/guides/troubleshooting.md) · [Technical Design](docs/technical-design/index.md) · [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [License: MIT](LICENSE)

The skills are in English; the agent talks to you and writes docs in the languages set in `.cazul/project.md`. Named after Costa Azul, a coastal town in Buenos Aires, Argentina, where the author lives. Version 2.0.0, Claude Code only. Made by [@fboulocq](https://github.com/fboulocq).
