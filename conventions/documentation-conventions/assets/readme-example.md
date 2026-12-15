<!-- Reference example: the cazul-ai README, shortened. It shows the expected level; the data and links come from that repo and are relative to its root. -->
# cazul-ai (Costa Azul AI)

cazul-ai is a Claude Code plugin that makes the agent agree on the scope and acceptance criteria with you, delegate the work, get it checked by a separate agent review, and close each criterion with evidence. It keeps project memory between sessions.

For developers who want auditable agent work on a repo; not for one-off scripts or for those who want the fastest result.

[Install](#install) · [See a real plan](#a-real-criterion) · [What it touches](#what-it-touches) · [Español](README.es.md)

![cazul-ai: agree → delegate → review → evidence. A Claude Code plugin · Costa Azul AI](docs/assets/wordmark.png)

## A real criterion

From the kit's own plan for the project backlog (`plan.md`, AC03). It is a quote, not a mock-up:

> - [x] **AC03 — Existing project asked once**
>   If an existing `project.md` has no `Backlog` line → The system must offer it in `sync-setup`, with the file's confirmation, once.
>   Tested in `tests/sessions/sync-setup` (real session, with the human's yes for the quota) · Evidence: [run.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/run.md#session-2026-12-14) · commit `34976f2`

The run it points to (`run.md`):

- **Command:** `pwsh -NoProfile -File scripts/run-session.ps1 -Scenario sync-setup`
- **Observed:** it loaded only `sync-setup`, asked for `Docs language` and `Backlog` together, and `git status --short` was empty after the run.
- **Cost:** 41 s, 36,425 tokens (plus 277,382 read from cache).

Legend: `AC03` is a criterion; `[x]` means done with evidence. Sources, pinned to the release: [plan.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/plan.md), [run.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/run.md).

And what «continue» reads, a real `.cazul/state.md` at [v1.1.0](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/.cazul/state.md) (shortened):

```markdown
## Where I left off

- Unattended mode plan closed: T01-T12, final review round 2 with no blockers, summary. Nothing pushed.

## Next step

- Push the branch and open a PR: needs the human's permission.

## Blockers and pending decisions

- None.
```

> ### A real plan, 1.1.0 (2026-12-14)
>
> Unattended mode, [plan](https://github.com/fboulocq/cazul-ai/tree/v1.1.0/docs/plans/2026-12-14-unattended-mode). A snapshot, not a promise.
>
> - **What the review caught.** Blocker F01 in the final review ([review.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/review.md)): when the plugin option said `branch` and `state.md` said `local`, the mode still counted as on. The rule became «off when they differ», fixed in `51c7698`.
> - **Cost.** Tasks: 647k tokens actual against 892-1,089k estimated ([summary.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/summary.md)).
> - **What was not done:** no real unattended run was made.
> - **Reading it:** the method costs more than one session and buys auditability, not speed.

## How it works

```mermaid
flowchart LR
    A(["You ask"]) --> B(["You agree the scope"])
    B --> C["Plan with criteria"]
    C --> D["Build, task by task"]
    D --> E["Separate agent reviews"]
    E --> F(["Close with evidence"])
```

Rounded boxes are where you decide: you agree the scope, approve the plan (moderate and critical risk), and allow any push or PR. Every skill and the full flow: [Kit skills](docs/skills.md).

| Word | Meaning |
|---|---|
| Criterion | One checkable promise of the change (`AC01`); a plan has several |
| Evidence | A test, a run in the app, or for docs-only changes a review of the text — with its commit |
| Roles | Orchestrator (you talk to it), implementer, reviewer, researcher; each can use a different model |
| Risk | Low, moderate or critical; it decides plan and review |
| Memory (`.cazul/`) | Commands, decisions and progress the agent reads at the start of a session |

## What to tell the agent

| You write | What happens |
|---|---|
| `catch up` | It reads the memory and tells you where you left off and what is left to decide |
| `scope, don't implement: <change>` | It investigates, asks you and classifies the risk; it does not touch code |
| `implement it` | It delegates the implementation of the approved scope |
| `continue` | It resumes from `.cazul/state.md`, also in another session |
| `close it` | It checks the evidence and closes the plan |

## What it touches

```text
In the repo, versioned (your choice; this kit versions all of it)
├── .cazul/
│   ├── state.md, project.md, agent-routing.json
├── docs/plans/YYYY-MM-DD-*/        plans, reviews, runs
└── docs/audits/, technical-design/, glossary.md, dependencies.md, backlog.md   (when used)

In the repo, local (not committed)
├── .git/info/exclude               one line: .cazul/, or agent-routing.json if memory is versioned
└── .claude/settings.local.json     accepted permission rules, plugins turned off per repo

Personal, on the machine
└── the plugin and the marketplace (user scope by default)
```

- **Network.** No network calls or telemetry: the hook is a local shell script ([`hooks/session-start.sh`](hooks/session-start.sh)).
- **Permissions.** Permission rules are written only after you say yes.
- **A trial on one repo.** Install, then turn it off elsewhere: `claude plugin disable cazul-ai@cazul-ai --scope local` in the repos you do not want it in. To remove it, see [Uninstall](#uninstall).

## Safety

Unattended mode lets the agent keep working approved plans while you are away. It is off by default.

- Two switches must match: the plugin option `unattended` and the `Unattended` line of `.cazul/state.md`. Only the human sets that line. If they differ, the mode is off and the hook warns.
- `local` commits locally. `branch` may also push the plan branch and open a PR, never `main`, merge or tag.
- It stops at model, data, contract or security changes and new dependencies ([configuration guide](docs/guides/configuration.md)).

## Cost

| Risk | Plan | Review |
|---|---|---|
| Low | No: the scope stays in the chat | Self-check of the diff and tests; another agent, optional |
| Moderate | Yes | Another agent, focused |
| Critical | Yes | Another agent, with reinforced checks |

## Install

Requirements:

- [Claude Code](https://code.claude.com/docs/en/overview).
- On Windows, Git Bash (Git for Windows): the hooks run with `sh` ([source](https://code.claude.com/docs/en/hooks#failed-hooks-on-windows-without-git-bash)).

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

It installs at user scope; skills run as `/cazul-ai:<skill>`. To update: `claude plugin update cazul-ai@cazul-ai`; when the hook warns the kit version changed, the `sync-setup` skill brings a repo's `.cazul/` up to date.

## Configuration

Plugin options, the test permission, which model does each role and what the hooks do: [configuration guide](docs/guides/configuration.md).

## Uninstall

```bash
claude plugin uninstall cazul-ai@cazul-ai
claude plugin marketplace remove cazul-ai
```

What the kit leaves in each repo and how to remove it: [uninstall guide](docs/guides/uninstall.md).

## Troubleshooting

A skill that does not trigger, the kit missing in a repo or something that goes wrong across sessions: [troubleshooting guide](docs/guides/troubleshooting.md).

## Contents

The skills live in five areas: `flow/` (the work cycle), `conventions/` (stack-agnostic rules), `analysis/` (diagnosis and audits), `communication/` (deliverables for business) and `meta/` (improving the kit). Next to them, `agents/`, `hooks/` and `output-styles/`. Every skill: [Kit skills](docs/skills.md). How it works inside: [Technical Design](docs/technical-design/index.md).

## Contributing

How to propose a change and run the checks: [CONTRIBUTING.md](CONTRIBUTING.md). License: [MIT](LICENSE). Changelog: [CHANGELOG.md](CHANGELOG.md).

Version 1.1.1, Claude Code only. Made by [@fboulocq](https://github.com/fboulocq).

Last updated: 2026-12-15.
