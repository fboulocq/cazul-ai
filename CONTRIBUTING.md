# Contributing to cazul-ai

Thanks for wanting to improve the kit. Every change reaches `main` through a pull request; nobody pushes to `main` directly.

## Index

- [Before you start](#before-you-start)
- [Make the change](#make-the-change)
- [Run the checks](#run-the-checks)
- [Open the pull request](#open-the-pull-request)

## Before you start

- For a bug, open an issue with the bug template. For a new skill or a big change, open an issue with the idea template first, so we agree on it before you write it.
- One skill per pull request. A change that has to touch several skills (a renamed term, a shared format) says so in the description and lists them.
- By taking part you accept the [code of conduct](CODE_OF_CONDUCT.md). Security problems are not reported in issues: see [SECURITY.md](SECURITY.md).

## Make the change

1. Fork the repo and create a branch from `main` named by the change type, for example `fix/plan-checker-empty-stage` or `feature/new-audit-skill` (skill `ground-rules`, «Git»).
2. Turn on the repo's Git hooks once:

   ```bash
   git config core.hooksPath .githooks
   ```

3. To create or change a skill, load the `write-skill` skill and follow its steps: structure, names and criteria are there. Skills are written in English and their `description` contains «Use when…».
4. Each rule lives in one skill; the others name it. Before adding a rule, search whether it already exists. If you change a term, format or status, search where else it is used.
5. Add an entry under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md) with the effect a user notices (skill `changelog-conventions`). Renaming or deleting a skill is a MAJOR change.
6. If you change something the README describes, update both [README.md](README.md) and [README.es.md](README.es.md).
7. Commit in English with [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), for example `fix(workflow-conventions): accept an empty locations line`, without attribution trailers (skill `ground-rules`, «Git»).

## Run the checks

The scripts need PowerShell 7 (`pwsh`). The `pre-commit` hook runs the ones your commit needs; run them yourself before opening the pull request:

| When | Command |
|---|---|
| Always | `pwsh -NoProfile -File scripts/check-skills.ps1` |
| You touched `scripts/check-skills.ps1` or its test | `pwsh -NoProfile -File scripts/test-check-skills.ps1` |
| You touched `plugins/core/hooks/` or `plugins/core/.claude-plugin/plugin.json` | `pwsh -NoProfile -File plugins/core/hooks/test-hooks.ps1` |
| You touched `workflow-conventions` or the plan checker | `pwsh -NoProfile -File plugins/core/skills/workflow-conventions/assets/test_check_plan.ps1` |
| You touched `scripts/run-session.ps1` or `tests/sessions/` | `pwsh -NoProfile -File scripts/test-run-session.ps1` |
| You touched `.claude-plugin/` or `plugins/core/.claude-plugin/` | `claude plugin validate plugins/core` |

Every pull request also runs these checks, plus `claude plugin test plugins/core`, in the `checks` job on GitHub Actions ([workflow](.github/workflows/checks.yml)).

To see how a skill behaves in a real session, use the [run-session guide](docs/guides/run-session.md).

## Open the pull request

- Target `main` and fill in the template: what changes, why and how you tested it.
- Keep it small; a reviewer must be able to read it in one go.
- Do not skip the hooks (`--no-verify`). If a check fails and you think the check is wrong, say so in the pull request.
