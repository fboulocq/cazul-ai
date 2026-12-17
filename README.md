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
- **Observed:** it loaded only `sync-setup`, asked for `Docs language` and `Backlog` together, offered the test `allow` rule, and `git status --short` was empty after the run.
- **Cost:** 41 s, 36,425 tokens (plus 277,382 read from cache).

The three tasks of that stage, `actual / estimate` in tokens:

```text
- [x] T01 — Backlog rule and template                 · 57k / 76-92k
- [x] T02 — Coordinator asks and reads the backlog    · 57k / 76-92k
- [x] T03 — sync-setup offers the backlog             · 49k / 50-70k
```

Legend: `AC03` is a criterion, `T01` a task; `[x]` means done with evidence. Sources, pinned to the release: [plan.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/plan.md), [run.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/run.md). SHAs by role: implementation `34976f2`, run on `a1ce75b`. Task commits are on the PR branch; the release squashed them ([PR #2](https://github.com/fboulocq/cazul-ai/pull/2)).

And what «continue» reads, a real `.cazul/state.md` at [v1.1.0](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/.cazul/state.md) (shortened):

```markdown
## Where I left off

- Unattended mode plan closed: T01-T12, final review round 2 with no blockers, summary. Nothing pushed.

## Next step

- Suggested: `/retrospective plans 1` on the unattended plan.
- Push the branch and open a PR: needs the human's permission.

## Blockers and pending decisions

- None.
```

> ### A real plan, 1.1.0 (2026-12-14)
>
> Unattended mode, [plan](https://github.com/fboulocq/cazul-ai/tree/v1.1.0/docs/plans/2026-12-14-unattended-mode). A snapshot, not a promise.
>
> - **What the review caught.** Blocker F01 in the final review ([review.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/review.md)): when the plugin option said `branch` and `state.md` said `local`, the mode still counted as on, so an agent reading only the option could push and open a PR the human had not allowed. The rule became «off when they differ», fixed in `51c7698`.
> - **Cost.** Tasks: 647k tokens actual against 892-1,089k estimated ([summary.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/summary.md)).
> - **What the figures exclude:** the orchestrator's own tokens.
> - **What was not done:** no real unattended run was made.
> - **Reading it:** the method costs more than one session and buys auditability, not speed. Each delegated task that points skills to a rule cost 44-55k.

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
| Stage | A slice of the plan (`S01`) that is built, reviewed and closed together |
| Evidence | A test, a run in the app, or for docs-only changes a review of the text — with its commit |
| Roles | Orchestrator (you talk to it), implementer, reviewer, researcher; each can use a different model |
| Risk | Low, moderate or critical; it decides plan and review |
| Memory (`.cazul/`) | Commands, decisions and progress the agent reads at the start of a session |

## What to tell the agent

| You write | What happens |
|---|---|
| `catch up` | It reads the memory and tells you where you left off and what is left to decide |
| `scope, don't implement: <change>` | It investigates, asks you and classifies the risk; it does not touch code |
| `diagnose: <symptom>` | It reproduces the bug and looks for the cause, without fixing it |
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
├── .claude/settings.local.json     autocompact keys, accepted permission rules,
│                                   plugins turned off per repo, outputStyle if you pick Mentor
└── .gitignore                      the settings.local.json line, if Claude added it

Personal, on the machine
└── the plugin and the marketplace (user scope by default)
```

- **Hooks.** The `SessionStart` hook prints guidance into every session at user scope, also in repos without `.cazul/` ([`hooks/session-start.sh:24`](plugins/core/hooks/session-start.sh)). It writes nothing itself: when a setting needs a change, it asks Claude to make it (`hooks/session-start.sh`, autocompact section).
- **Network.** No network calls or telemetry: the hook is a local shell script ([`hooks/session-start.sh`](plugins/core/hooks/session-start.sh)).
- **Permissions.** Permission rules are written only after you say yes.
- **A trial on one repo.** Install, then turn it off elsewhere or scope it: `claude plugin disable cazul-ai@cazul-ai --scope local` in the repos you do not want it in. To remove it, see [Uninstall](#uninstall).

## Safety

Unattended mode lets the agent keep working approved plans while you are away. It is off by default.

- Two switches must match: the plugin option `unattended` and the `Unattended` line of `.cazul/state.md`. Only the human sets that line; the agent never writes it. If they differ, the mode is off and the hook warns (`hooks/session-start.sh:69-83`).
- `local` commits locally. `branch` may also push the plan branch and open a PR, never `main`, merge or tag.
- It stops at model, data, contract or security changes and new dependencies ([configuration guide](docs/guides/configuration.md)).
- No real unattended run has been made.

## Cost

Low risk means no plan: the scope stays in the chat (the cheaper path; not measured). Moderate and critical go through plan plus a separate review, and cost more than one session: see the box «A real plan, 1.1.0» above.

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

Or inside a Claude Code session (v2.1.275 or later): `/plugin install cazul-ai --marketplace fboulocq/cazul-ai`.

It installs at user scope; skills run as `/cazul-ai:<skill>`. To turn it off in one project: `claude plugin disable cazul-ai@cazul-ai --scope local` (only you) or `--scope project` (the team). To update: `claude plugin update cazul-ai@cazul-ai`; when the hook warns the kit version changed, the `sync-setup` skill brings a repo's `.cazul/` up to date.

### Domain plugins (optional)

The core `cazul-ai` has the work cycle and the rules every app needs. Domain skills ship as separate plugins from the same marketplace; install the ones you need. The `coordinator` suggests one when the work calls for it, with the command, and never installs it.

| Plugin | What it adds | When to install |
|---|---|---|
| `cazul-ai-operations` | Logging (and its audit), resilience and recovery, background jobs, date and time | Any backend app (recommended) |
| `cazul-ai-data` | Archive, purge and restore old rows | A database that grows |
| `cazul-ai-performance` | Diagnose slow flows, benchmark with a baseline | Something is slow or must be measured |
| `cazul-ai-security` | Security audit of a flow with a remediation plan | Before exposing a flow or on a security review |
| `cazul-ai-quality` | Maturity assessment, test coverage, bug diagnosis, running-app verification, changelog | Production readiness, or to raise coverage and verify |
| `cazul-ai-automation` | Write or improve skills, retrospectives | You maintain your own skills |

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

Inside a session: `/plugin install cazul-ai-operations@cazul-ai`.

## Configuration

Plugin options (review timing, test style, design stage, mutation testing, autocompact, parallel tasks, unattended mode, progress band), the test permission, which model does each role and what the hooks do: [configuration guide](docs/guides/configuration.md).

## Uninstall

```bash
claude plugin uninstall cazul-ai@cazul-ai
claude plugin marketplace remove cazul-ai
```

Add `--scope project` or `--scope local` if you installed at another scope. What the kit leaves in each repo and how to remove it: [uninstall guide](docs/guides/uninstall.md).

## Troubleshooting

A skill that does not trigger, the kit missing in a repo or something that goes wrong across sessions: [troubleshooting guide](docs/guides/troubleshooting.md).

## Contents

The core skills live in `plugins/core/skills/` (the work cycle and the stack-agnostic rules); each domain plugin has its own `plugins/<domain>/skills/` (operations, data, performance, security, quality, automation). Next to the skills, the core has `agents/`, `hooks/` and `output-styles/`. Every skill by plugin: [Kit skills](docs/skills.md). How it works inside: [Technical Design](docs/technical-design/index.md). The kit is stack-agnostic; skills for one stack (for example .NET) live in your user skills or the project's.

## Contributing

How to propose a change and run the checks: [CONTRIBUTING.md](CONTRIBUTING.md). Thanks: [ACKNOWLEDGMENTS.md](ACKNOWLEDGMENTS.md). License: [MIT](LICENSE). Changelog: [CHANGELOG.md](CHANGELOG.md).

## About the name and language

«Costa Azul AI»: named after Costa Azul, a coastal town in Buenos Aires, Argentina, where the author lives.

The skills are in English. The agent talks to you in the language of the `Language` line of `.cazul/project.md` and writes what people read in the repo (plans, reviews, docs) in the language of the `Docs language` line. It asks you for the docs language instead of guessing it; without that line, `Language` applies.

Version 2.0.0, Claude Code only. Made by [@fboulocq](https://github.com/fboulocq).

Last updated: 2026-12-17.
