<a id="top"></a>

<div align="center">

<img width="100%" src="docs/assets/banner.png" alt="cazul-ai wordmark with two blue waves" />

<p><strong>Give your agent a method: it scopes with you, delegates, gets the work reviewed and closes with evidence.</strong></p>

<p>
<img src="https://img.shields.io/badge/version-1.1.0-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="Version 1.1.0">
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

> **Status:** version 1.1.0, Claude Code only.

## Highlights

<table>
<tr>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-1-plan-evidence.png" width="120" alt="A checklist with ticked items next to an unfolded map with a route" /><br />
<strong>Plan with evidence</strong><br />
Each criterion closes with its test or app run and the commit.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-2-separate-review.png" width="120" alt="One person hands a document to another, who inspects it with a magnifying glass" /><br />
<strong>Separate review</strong><br />
A different agent from the one that implemented reviews the work.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-3-memory.png" width="120" alt="A lighthouse standing on an open book with a bookmark" /><br />
<strong>Memory between sessions</strong><br />
<code>.cazul/</code> keeps commands, decisions and progress for «continue».
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-4-token-estimates.png" width="120" alt="A gauge next to two bars comparing an estimate with the actual value" /><br />
<strong>Estimates vs actual</strong><br />
Each task is estimated in tokens and compared with what it really cost.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-5-roles.png" width="120" alt="One coordinator box connected to three role boxes below it" /><br />
<strong>Roles and models</strong><br />
Implementing, reviewing and researching go to the model you pick per role.
</td>
</tr>
</table>

## Index

- [Highlights](#highlights)
- [Why it exists](#why-it-exists)
- [How a session flows](#how-a-session-flows)
- [What to tell the agent](#what-to-tell-the-agent)
- [Install](#install)
- [Configuration](#configuration)
- [Uninstall](#uninstall)
- [Troubleshooting](#troubleshooting)
- [Contents](#contents)
- [Contributing](#contributing)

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

The rounded boxes are where you decide; the rest is the agent. The review runs per stage by default ([configurable](docs/guides/configuration.md#options)).

```mermaid
flowchart TD
    A([You ask for a change]) --> C["coordinator<br/>reads the memory in .cazul/"]
    C --> SC["scope-change<br/>investigates and asks"]
    SC --> Q(["You answer the questions"])
    Q --> R{Risk}
    R -->|Low: no plan| L(["You agree on the scope in the chat"])
    R -->|Moderate or Critical| P["Plan: criteria, stages and tasks"]
    P --> PA(["You approve the plan"])
    L --> ITL["implement-task<br/>+ self-check of the diff and tests"]
    ITL -->|review by another agent optional| PU
    PA --> IT["implement-task<br/>one task at a time, delegated"]
    IT -->|next task| IT
    IT -->|stage done| RC["review-changes<br/>a different agent"]
    RC -->|blockers| IT
    RC -->|blockers after 3 rounds| HD(["You decide"])
    RC -->|no blockers| CT["close-task<br/>checks the evidence"]
    CT -->|next stage| IT
    CT -->|plan done| PU(["You allow push or PR"])
```

Delegating and reviewing with another agent costs more than doing everything in one session.

What each step costs depends on the risk:

| Risk | Plan | Review |
|---|---|---|
| Low | No: the scope stays in the chat | Self-check of the diff and tests; another agent, optional |
| Moderate | Yes | Another agent, focused |
| Critical | Yes | Another agent, with reinforced checks |

Every skill and the whole flow, drawn: [Kit skills](docs/skills.md).

Signs it is working:

- Before touching code, the agent asks what is unclear.
- Each plan says what will be tested and how, and closes with evidence.
- In a new session, «catch up» knows where you left off.
- Diffs carry only what was asked, with files where the project map says.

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

## Configuration

Plugin options (when the review runs, how tests are written, design stage, mutation testing, autocompact, parallel tasks, unattended mode, progress band), the test permission, which model does each role and what the hooks do: [configuration guide](docs/guides/configuration.md).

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
   | Project documentation | `docs/plans/YYYY-MM-DD-*/` and, when used, `docs/audits/`, `docs/technical-design/`, `docs/glossary.md`, `docs/dependencies.md`, `docs/backlog.md` | They are your project's documentation, written with you: keep them or delete them |

## Troubleshooting

A skill that does not trigger, the kit missing in a repo or something that goes wrong across sessions: [troubleshooting guide](docs/guides/troubleshooting.md).

## Contents

The skills live in five areas: `flow/` (the work cycle), `conventions/` (stack-agnostic rules), `analysis/` (diagnosis and audits), `communication/` (deliverables for business) and `meta/` (improving the kit). Next to them, `agents/` (role agents), `hooks/` and `output-styles/`. Every skill: [Kit skills](docs/skills.md). How it works inside: [Technical Design](docs/technical-design/index.md).

## Contributing

How to propose a change and run the checks: [CONTRIBUTING.md](CONTRIBUTING.md). Thanks: [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md). License: [MIT](LICENSE).

<div align="right"><a href="#top">Back to top</a></div>

---

<div align="center">

Made by [@fboulocq](https://github.com/fboulocq) · [github.com/fboulocq/cazul-ai](https://github.com/fboulocq/cazul-ai)

</div>

Last updated: 2026-12-14.
