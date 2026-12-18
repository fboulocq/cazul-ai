# Repo instructions

Engineering skills kit, published as the Claude Code plugin `cazul-ai`. How to install it and what it contains: `README.md`. How to contribute: `CONTRIBUTING.md`.

## Project memory

- Project memory (`.cazul/`): **yes, versioned, all of it**, including `agent-routing.json` (in this repo it does not go to `.git/info/exclude`).
- How to work on the project (commands, stack, where to look): `.cazul/project.md`.
- Where we left off: `.cazul/state.md`.

## When creating or changing a skill

- Load the `write-skill` skill and follow its steps. Structure, names and criteria are there.
- Work on one skill at a time, the one the human is analyzing.
- The skill is written in English and its `description` contains «Use when…», without quotes (`write-skill`; the kit validator, `scripts/check-skills.ps1`, requires it).
- Before committing, the kit validator (`scripts/check-skills.ps1`) must pass (the `pre-commit` hook runs it).
- Record the change in `CHANGELOG.md` (skill `changelog-conventions`). Renaming or deleting a skill is MAJOR.

## Versions

- The kit version lives in `plugins/core/.claude-plugin/plugin.json` and in the `CHANGELOG.md` section (skill `changelog-conventions`): when preparing a version, bump it in both.
- After the release PR is merged: tag `vX.Y.Z` (annotated) on its merge commit and publish a GitHub Release from it, titled `cazul-ai X.Y.Z`, with that version's `CHANGELOG.md` section as notes; every tag has its release (human, 2026-12-16).
- With a local folder marketplace, changes are picked up in place with `/reload-plugins`; the version lets the `SessionStart` hook warn the projects that fell behind.

## Kit coherence

Skills are read by agents and also by the humans who maintain them: they must be readable, coherent and short.

- Each rule lives in one skill; the others name it. Before adding something, search whether it already exists.
- When changing a term, format or status, search where else it is used and report which skills are left out of line.
- Fixed vocabulary (use it, do not invent another; the plan glossary is in `workflow-conventions`, «Glossary»; the domain glossary is `technical-design-conventions`, «Domain glossary»):
  - Plan, mode, tasks, estimates and plan files: skill `workflow-conventions`. IDs `AC01` (criteria), `S01` (stages), `T01` (tasks). Review: `Blocker` / `Suggestion`, IDs `F01`.
  - Change types, risk and statuses: skill `workflow-conventions`.
  - Adversarial review: IDs `A01`, confidence and severity `high` / `medium` / `low`, states `probable` / `discarded` / `confirmed`: skill `workflow-conventions`.
  - Audit findings (evidence state, priority, IDs `LOG-01`) and the analysis template: skill `documentation-conventions`.
  - Backlog items `BL-01` (`docs/backlog.md`): skill `documentation-conventions`.
  - Roles: orchestrator / implementer / reviewer / researcher; in `agent-routing.json`, `Implement`, `Review` and `Research` (skill `delegate-work`).
  - Runs in the app: `run.md` (skill `verify-running-app`).
  - Performance measurements, IDs `BM-01` and states `Measured` / `Partial` / `Not comparable` / `Blocked`: skill `benchmark-performance`.
  - Security controls, IDs `IDN-01`, `AUZ-01`, `IO-01`, `BRW-01`, `CFG-01`, `NET-01`, `DEP-01`, `AUD-01`, `ABU-01`, `AI-01`, and public / account / internal exposure: skill `security-baseline`.
  - Observability controls, IDs `OBS-01`: skill `observability-baseline`.
  - Recovery findings `RES-01`: skill `resilience-recovery`. Maturity findings `MAT-01`: skill `assess-application-maturity`. Performance findings `PERF-01`, `BUG-01` and `RISK-01`: skill `audit-performance`. Security findings `SEC-01`: skill `audit-security`. Logging findings `LOG-01`: skill `audit-logging`.
  - Test strategies `tdd` / `after`: skill `testing-conventions`.

## Language

- Everything in the repo is in English, clear and direct: skills, `assets/`, agents, hooks, output style, `.cazul/`, `docs/`, `README.md`, `CHANGELOG.md` and the community files.
- In Spanish (Argentina, with voseo): only `README.es.md`, `ACKNOWLEDGMENTS.es.md` and the site's Spanish page `site/es/`. When their English counterpart changes, update them in the same commit.
- The kit's own rule for the languages of a project that uses it (`Language` and `Docs language` in `.cazul/project.md`) is in skill `ground-rules` («Language»).
- Commits in English (skill `ground-rules`, «Git»).
- Skill and folder names in English, kebab-case.

## Constraints

- Do not change skills other than the one being analyzed without asking.
- Changes reach `main` only through pull requests (`CONTRIBUTING.md`).
- Do not push, tag or publish the repo without permission.
