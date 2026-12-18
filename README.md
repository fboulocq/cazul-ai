![cazul-ai, a Claude Code plugin: agree, delegate, review, evidence. One core, six optional domains and a .NET stack pack.](docs/assets/readme-banner.png)

# cazul-ai

Your agent agrees the scope with you, delegates, gets it reviewed and closes each promise with evidence. It remembers where you left off.

[Domains](#domains) · [How it works](#how-it-works) · [Measured](#measured) · [Install](#install) · [Español](README.es.md)

## Domains

![The core holds the work cycle and the rules every app needs. Six optional domains: operations for any backend app, data for a database that grows, performance when something is slow, security before exposing a flow, quality when getting ready for production, automation when you repeat a process. Optional .NET stack pack.](docs/assets/readme-domains.png)

Install only what you need. The agent tells you when a domain is missing; it never installs it. Stack packs are optional too: `cazul-ai-dotnet` adds C#/.NET companions and the author's own C# conventions. [Every skill](docs/skills.md).

## How it works

![You ask and agree the scope; for moderate or critical risk you approve the plan, while low risk skips it. Agents build task by task with tests, a separate agent reviews until no blockers are left, and each criterion closes with its evidence and commit. Pushing or opening a PR always needs your permission.](docs/assets/readme-flow.png)

| You write | It does |
|---|---|
| `I want to build <idea>` | Asks what matters, proposes, builds after your yes |
| `scope, don't implement: <change>` | Investigates and classifies the risk; no code |
| `implement it` | Delegates and reviews the approved scope |
| `continue` | Resumes from `.cazul/state.md` |
| `close it` | Checks the evidence and closes the plan |

## Measured

![Claude Sonnet with and without cazul-ai: feature request 29 to 95 percent, security bug report 29 to 100, vague request 33 to 100, plan to approve 55 to 100, open decisions 38 to 88, resume a session 73 to 100. Simple tasks score 100 in both. Security audits: core alone 30, core plus the security domain 93.](docs/assets/readme-measured.png)

Same model, same prompts, with and without the kit ([eval log](plugins/core/evals/RUNS.md), run 65). The graders check what the kit promises, so read it as a behavior change, not a benchmark. It costs more tokens: it buys auditability, not speed.

## Install

Needs [Claude Code](https://code.claude.com/docs/en/overview) (on Windows, Git Bash). Add the marketplace once:

```bash
claude plugin marketplace add fboulocq/cazul-ai
```

**Where it is on.** Pick one:

| Scope | On in | Saved in |
|---|---|---|
| `user` (default) | all your repos | `~/.claude/settings.json` |
| `project` | this repo, for the whole team | `.claude/settings.json` (goes to Git) |
| `local` | this repo, only for you | `.claude/settings.local.json` |

All your repos:

```bash
claude plugin install cazul-ai@cazul-ai
```

This repo, for the whole team:

```bash
claude plugin install cazul-ai@cazul-ai --scope project
```

This repo, only for you:

```bash
claude plugin install cazul-ai@cazul-ai --scope local
```

A domain, with the same scope you chose (here, all your repos):

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

**How it starts.** Option `start_mode`:

- `auto` (default): every session starts with `coordinator`, which picks the next skill.
- `manual`: nothing is added at start; type `/coordinator`, or any kit skill, when you want it.

Both bring back the work in progress after a compaction, in repos with `.cazul/`. Install in manual mode:

```bash
claude plugin install cazul-ai@cazul-ai --config start_mode=manual
```

Change it later (or in `/plugin` → `cazul-ai` → Configure options):

```bash
echo '{"start_mode":"auto"}' | claude plugin configure cazul-ai@cazul-ai --values-stdin
```

Update:

```bash
claude plugin update cazul-ai@cazul-ai
```

Off in one repo:

```bash
claude plugin disable cazul-ai@cazul-ai --scope local
```

It writes `.cazul/` (memory) and `docs/plans/` in your repo, and settings only after your yes. No network calls, no telemetry.

## More

[Configuration](docs/guides/configuration.md) · [Uninstall](docs/guides/uninstall.md) · [Troubleshooting](docs/guides/troubleshooting.md) · [Technical Design](docs/technical-design/index.md) · [Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [MIT](LICENSE)

Named after Costa Azul, Buenos Aires, Argentina. By [@fboulocq](https://github.com/fboulocq).
