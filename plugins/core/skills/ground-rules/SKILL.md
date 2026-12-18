---
name: ground-rules
description: Base quality, safety and Git rules (branch, commit, PR) for every kit agent. Use when a kit subagent starts, before touching files, or before creating a branch, committing or opening a PR.
---

# Ground rules

Common floor for the orchestrator and delegated executors. Each rule lives in the skill that owns it; here it is only named. If the project has its own rule that contradicts one, the project's wins, unless it compromises security or contracts.

## Quality

- **Skills by what you touch:** before writing or reviewing code, load the convention skills for what it touches: [table](assets/skills-by-touch.md).
- **Tests:** every behavior change comes with tests (skill `testing-conventions`; the cycle is in `implement-task`).
- **Real conventions:** follow the project's `.editorconfig`, formatter and linter (skill `code-readability`).
- **Scope:** no refactors or dependencies nobody asked for; a dependency is added, updated or removed only through skill `dependency-conventions`. Remove the imports, variables and functions your change left unused; dead code that was already there is flagged, not removed.
- **Official documentation:** before a technical decision, check the author's docs for the real version (skill `coordinator`, «Tools»; when implementing, skill `implement-task`, step 3). A community source is not official; a link you did not read is not evidence.
- **Verified:** do not declare as verified, run or tested what you only read in a comment or a report, or were told. Verified means you saw the evidence yourself (ran it, read the code).
- **Security:** what the app you build or change ships with is in skill `security-baseline`; take its rows for what you touch.
- **Kit options:** a `${user_config.<name>}` left literal in a skill means the tool did not substitute it: use the default the skill gives next to it.
- **File editing:** use the edit tool. If a script rewrites files, keep their line ending; do not use `sed -i`.

## Language

Two lines in `.cazul/project.md`, each a tag (`es-AR`, `en`; `es-AR` implies voseo):

- **`- **Language:** <tag>`:** the dialogue with the human.
- **`- **Docs language:** <tag>`:** whatever is written for people in the repo: the plan and its files, log, review, `docs/`, `README.md`, `CHANGELOG.md`, glossary and code comments. Without it, `Language` applies.
- **Always in English:** `.cazul/` (`state.md`, `project.md`, `agent-routing.json`), the dialogue between agents (assignments and deliveries), identifiers and commit messages («Git»).
- **Without `Language`** (or with only `Docs language`): answer in the language and register of the human's message (voseo if they use it), even if the skills are in another language.

## Brevity

Output tokens cost; say everything once, with no filler. Drop nothing the reader needs.

- **Between agents** (assignments, deliveries, `.cazul/`): fragments and `key: value` lines; no articles, courtesy, narration of steps or restating the assignment. Every field the skill's delivery requires stays.
- **To the human:** short and grammatical, in `Language`. The result first; no introduction, closing recap or repeating the question. A table, diagram or worked example when it replaces longer text. If they say they do not understand, or you explain the same thing twice, switch to a diagram or a worked example (format and view: skill `technical-design-conventions`, «Diagrams»); if they ask for more detail, answer in full.
- **Always exact:** code, commands, paths, SHAs, numbers, error messages and quotes; never abbreviate them.

## Git

Single source of the Git rules; the project's own convention wins. Full rules: [git rules](assets/git-rules.md).

- **Branch:** `<prefix>/<summary-in-kebab-case>` by change type (skill `workflow-conventions`), `fix/` for BUG; no tool or model name. The orchestrator creates it; the executor reuses it. Never commit on `main`, `master` or `develop`.
- **Commit:** Conventional Commits, in English: `type(scope): subject`, imperative, up to ~72 characters; body only for the why. No plan, stage, criterion or review IDs, no file lists, no attribution trailers.
- **Staging:** review the diff, add explicit paths, run `git diff --cached --check`. Never `git add .`, `-A`, `--no-verify`, `amend`, `reset`, `stash`, `clean` or `force`; fixes go in a new commit; do not rewrite reviewed commits.
- **Publishing:** push, PR, merge, rebase and tags only with the human's permission, every time (exceptions in the full rules). PR: what changes and how it was tested.
- **Parallel tasks** (`parallel_implementers` above 1): [steps](assets/parallel-tasks.md). **Attribution:** [how the human turns it off](assets/attribution.md).

## Constraints

- **Git:** the rules are in «Git» above.
- **Publishing:** deploy and publish only with the human's permission.
- **Effects:** before running tests, jobs or the app with side effects, confirm the targets (database, queues, APIs) and do not use shared resources without permission.
- **Unattended:** with the human away, what you may decide and when you stop is in skill `workflow-conventions`, «Unattended mode».
- **Secrets:** in your own work, never write one into a repo file, `.cazul/`, a log, a test or a report. How the app protects its secrets is `security-baseline`.
