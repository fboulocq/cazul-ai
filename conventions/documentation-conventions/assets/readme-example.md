<!-- Reference example: the cazul-ai README, shortened. It shows the expected level; the data and links come from that repo and are relative to its root. -->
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
<a href="CHANGELOG.md"><strong>Changelog</strong></a>
</p>

</div>

Your agent writes code, but it half understands the request, starts every session from scratch and says «done» without proof. cazul-ai is a Claude Code plugin that gives it a method, memory between sessions and evidence. It is stack-agnostic: skills for a specific stack live outside the kit.

> **Status:** version 1.0.0, Claude Code only.

## Index

- [Why it exists](#why-it-exists)
- [How a session flows](#how-a-session-flows)
- [What to tell the agent](#what-to-tell-the-agent)
- [Install](#install)
- [Agent roles](#agent-roles)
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

You open Claude Code and say «catch up». The agent reads the project memory and tells you where you left off. You ask for a change: first it asks what is unclear, a few questions at a time and with its recommendation, and it classifies the risk. If the risk is low, you agree on it in the chat; otherwise it builds a plan you approve. Then it delegates the implementation, has another agent review it and tells you when there is something for you to decide.

```mermaid
flowchart LR
    C[coordinator] --> S[scope-change]
    S -->|low risk| I[implement-task]
    S -->|moderate or critical| P[approved plan] --> I
    I --> R[review-changes]
    R -->|blockers| I
    R -->|no blockers| X[close-task]
```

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

Requires [Claude Code](https://code.claude.com/docs/en/overview); on Windows, also Git Bash, because the hooks run with `sh`. From your shell:

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

It is installed at user scope: in every session, the `SessionStart` hook points the agent to the `coordinator` skill. The skills are invoked as `/cazul-ai:<skill>`.

| To | How |
|---|---|
| Turn it off in one project | `claude plugin disable cazul-ai@cazul-ai --scope local` |
| Get a new version | `claude plugin update cazul-ai@cazul-ai` |
| Bring a repo's `.cazul/` up to date | When the hook warns that the kit version changed, the `sync-setup` skill |

## Agent roles

The session you open orchestrates; implementing, reviewing and researching are delegated to subagents. The skills do not name models: each person picks them in `<repo>/.cazul/agent-routing.json`, a personal file kept out of Git.

- `coordinator` creates it from the [agent-routing template](flow/delegate-work/assets/agent-routing-template.json) when it is missing; it never overwrites an existing one.
- The reviewer is never the agent that implemented the work.

## Troubleshooting

| Symptom | What to do |
|---|---|
| A skill does not trigger | Name it in your request or invoke it: `/cazul-ai:<skill>` |
| The kit does not show up in a repo | Check `/plugin`: it may be turned off in that project |
| A project instruction is missing or outdated | Ask it to use the `sync-setup` skill |
| Something goes wrong over and over across sessions or plans | `/cazul-ai:retrospective sessions` or `/cazul-ai:retrospective plans` analyze them and propose improvements |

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

How it works inside: [Technical Design](docs/technical-design/index.md).

## Developing the kit

| To | Command |
|---|---|
| Validate the skills | `pwsh -NoProfile -File scripts/check-skills.ps1` |
| Test the validator | `pwsh -NoProfile -File scripts/test-check-skills.ps1` |
| Test the hooks | `pwsh -NoProfile -File hooks/test-hooks.ps1` |

The `pre-commit` hook (`git config core.hooksPath .githooks`) runs `check-skills.ps1` when the commit needs it. The version lives in `.claude-plugin/plugin.json` and `CHANGELOG.md`. To create or change a skill, use the `write-skill` skill.

<div align="right"><a href="#top">Back to top</a></div>

---

Last updated: 2026-12-14.
