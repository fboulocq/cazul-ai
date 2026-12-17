# <Project>

How to work on this project. Check here before looking for commands or documentation.

- **Kit:** cazul-ai <version>
- **Memory:** versioned | outside Git
- **Language:** <tag>
- **Docs language:** <tag>
- **Backlog:** <file, usually `docs/backlog.md`> | no backlog (declined YYYY-MM-DD)

<!-- Kit: version of the kit's `.claude-plugin/plugin.json` this file was created or reconciled with. Memory: one option only. Backlog: the backlog file or the dated refusal (skill `documentation-conventions`, «Backlog»); never its items. Language: language of the conversation with the human. Docs language: language of what is written for people in the repo (skill `ground-rules`, «Language»); if missing, Language applies. Both a standard tag (`es-AR`, `en`, `pt-BR`); `es-AR` implies voseo. One line each, in that format, so a script can read them. -->

## Components

| Path | Stack and version | Version source |
|---|---|---|
| `services/api` | Python 3.12, FastAPI | `pyproject.toml` |
| `web/` | Angular 19 | `package.json` |

## Skills

Only those that apply to the project, from any origin, one row per moment (up to about 12). Filled in from the session's skill list; with no skill for a topic, the row says which official documentation to use.

| When | Skills | Origin |
|---|---|---|
| Code in `services/api` | `api-conventions`, `api-logging-conventions` | user global (`~/.claude/skills`) |
| Questions about FastAPI | — no skill; use fastapi.tiangolo.com | official documentation |
| Writing release notes | `release-notes` | plugin `release-tools` |
| Changing the API contract | `api-contract-checks` | project (`.claude/skills`) |
| Code in `web/` (Angular 19) | — no skill; use angular.dev | official documentation |

## Structure

Architecture: hexagonal — source: `docs/technical-design/architecture.md` (ADR: `docs/decisions/ADR-001.md`). Up to six rows, a summary of that document; without it, filled in from what the repo shows (skill `design-principles`).

| What | Where |
|---|---|
| Use case | `core/use_cases/<domain>/<operation>/` |
| Port | `core/use_cases/<domain>/<operation>/ports/` |
| Adapter | `adapters/<technology>/<domain>/` |
| Tests | `tests/`, same path as what they test |

- Drift: `core/use_cases/archiving/` has 21 loose files → gradual migration proposed (skill `start-project`).

## Commands

| Action | Command | Directory | Status |
|---|---|---|---|
| Build | `pip install -e .` | `services/api` | ✅ verified 2026-11-01 |
| Test | `pytest` | `services/api` | ✅ verified 2026-11-01; allow rule added |
| Start | `npm start` | `web/` | not run |
| Migrations | `alembic upgrade head` | `services/api` | ⚠️ affects the database; ask permission |

## Where to look

- Project documentation: `docs/`
- Official documentation, by component and version: `services/api` (Python 3.12, FastAPI) → fastapi.tiangolo.com; `web/` (Angular 19) → angular.dev
- Plans: `docs/plans/`
- Dependencies: `docs/dependencies.md` (skill `dependency-conventions`) | none yet
- Technical Design: `docs/technical-design/index.md` | later (BL-NN, YYYY-MM-DD) | no Technical Design (declined YYYY-MM-DD)

## Conventions

- <rule> — source: <human decision / config / guide>.

## Learnings

- <symptom> → <cause> → <fix>.
- <task over its estimate or budget> → <cause> → <what to estimate or do next time> (plan <folder>, TNN).
- Factor: <kind of task> ×<n> (source: <plan folder> TNN-TNN). One line per kind; the researcher applies it to each task of that kind (skill `scope-change`, step 8). The orchestrator adds or updates it when a summary's «Estimate vs actual» shows that kind consistently off.
