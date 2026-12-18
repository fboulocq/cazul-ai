![cazul-ai, a Claude Code plugin: agree, delegate, review, evidence. One core and six optional domains.](docs/assets/readme-banner.png)

# cazul-ai

Makes the agent work like a careful teammate: it agrees the scope with you before touching code, delegates the work, has another agent review it, and closes each promise with evidence. It remembers where you left off between sessions.

[Install](#install) · [Domains](#domains) · [How it works](#how-it-works) · [Measured](#measured) · [Español](README.es.md)

## Install

Needs [Claude Code](https://code.claude.com/docs/en/overview); on Windows, Git Bash (the hooks run with `sh`).

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

It installs for your user; add `--scope local` to try it in one repo first. Inside a session (Claude Code v2.1.275 or later): `/plugin install cazul-ai --marketplace fboulocq/cazul-ai`. Then open your repo and say what you want.

Update with `claude plugin update cazul-ai@cazul-ai`; when the kit warns that its version changed, the `sync-setup` skill brings the repo up to date. Turn it off in one repo with `claude plugin disable cazul-ai@cazul-ai --scope local`.

## Domains

![The core holds the work cycle and the rules every app needs. Six optional domains: operations for any backend app, data for a database that grows, performance when something is slow, security before exposing a flow, quality when getting ready for production, automation when you repeat a process.](docs/assets/readme-domains.png)

Install only what your app needs. When a request touches a domain you lack, the agent names the plugin and its command, and waits; it never installs anything.

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

Then `/reload-plugins` in an open session. The others: `cazul-ai-data`, `cazul-ai-performance`, `cazul-ai-security`, `cazul-ai-quality`, `cazul-ai-automation`. What each skill does: [every skill](docs/skills.md).

## How it works

![You ask and agree the scope; for moderate or critical risk you approve the plan, while low risk skips it. Agents build task by task with tests, a separate agent reviews until no blockers are left, and each criterion closes with its evidence and commit. Pushing or opening a PR always needs your permission.](docs/assets/readme-flow.png)

| You write | What happens |
|---|---|
| `I want to build <idea>` | It asks the few questions that matter, proposes, and builds the base only after your yes |
| `scope, don't implement: <change>` | It investigates, asks you and classifies the risk; no code |
| `implement it` | It delegates the approved scope and reviews it |
| `continue` | It resumes from `.cazul/state.md`, also in a new session |
| `close it` | It checks the evidence and closes the plan |

## Measured

![Security audits on Claude Sonnet: core alone 36, 29 and 25 percent; with the security domain 79, 100 and 100. Claude Opus over 10 cases: 82 percent at low effort, 93 at medium. New-project case: 40 to 100 percent once each question asked one decision.](docs/assets/readme-measured.png)

Every change to the kit is measured with `claude plugin eval` on fixture repos, Claude Sonnet as the yardstick: the 2.0.0 core scored 91% over 21 cases, against 90% for the old single plugin ([eval log](plugins/core/evals/RUNS.md), runs 52-64). Give the orchestrator effort `medium` or higher ([configuration](docs/guides/configuration.md)). Implementation itself cannot be measured in the eval sandbox, and plans plus a separate review cost more than one session: they buy auditability, not speed.

## What it writes

- `.cazul/` in your repo: commands, decisions and where you left off. You choose whether to version it; if not, one line in `.git/info/exclude`.
- `docs/plans/` for changes that need a plan.
- Autocompact and permission settings in `.claude/settings.local.json`, only after you say yes.
- The kit's hooks are local shell scripts: no network calls, no telemetry.

## More

[Configuration](docs/guides/configuration.md) · [Uninstall](docs/guides/uninstall.md) · [Troubleshooting](docs/guides/troubleshooting.md) · [Technical Design](docs/technical-design/index.md) · [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [License: MIT](LICENSE)

The skills are in English; the agent talks to you and writes docs in the languages set in `.cazul/project.md`. Named after Costa Azul, a coastal town in Buenos Aires, Argentina, where the author lives. Made by [@fboulocq](https://github.com/fboulocq).
