---
name: git-conventions
description: Kit Git rules for branches, commits, staging, push and PRs, and how to avoid automatic attribution. Use when you need to create a branch, commit, prepare a PR or publish changes.
---

# Git conventions

Single source of the Git rules. The workflow skills name it (skill `git-conventions`) without repeating them. If the project has its own convention, the project's wins.

## Branch

`<prefix>/<summary-in-kebab-case>` according to the change type (skill `workflow-conventions`), for example `fix/order-total-rounding`.

The prefix is the lowercase type followed by `/` (`feature/`, `refactor/`); BUG is the exception: `fix/`.

- No tool or model name in the branch (`claude/…`).
- The orchestrator creates the branch; the delegated executor reuses the one it receives.
- Never commit on `main`, `master` or `develop`.

## Commit

Format [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/): `type(scope): subject`, with an optional body and footer separated by a blank line.

- **Language:** English (type, scope, subject and body), whatever `Language` or `Docs language` say. Only an explicit commit convention of the project (see above) changes it.
- **Subject:** imperative and short. Git recommends a summary line of up to 50 characters, and the text up to the first blank line is the title it uses everywhere ([`git commit`, DISCUSSION](https://git-scm.com/docs/git-commit#_discussion)); do not exceed ~72.
- **Body:** only for the why.
- **Types:** `feat` and `fix` have version meaning; `docs`, `refactor`, `test`, `chore` and `ci` do not. A breaking change carries `!` before the colon or the footer `BREAKING CHANGE:`.
- **No** plan, stage, criterion or review IDs (they repeat across plans), and no file lists.
- **No** attribution trailers (`Co-Authored-By`, «Generated with…») or `Ejecutor:`.
- Example: `feat(orders): stream the export`.

## Staging and safety

1. Review the diff and add explicit paths.
2. Run `git diff --cached --check`.
3. Do not use `git add .`, `-A`, `--no-verify`, `amend`, `reset`, `stash`, `clean` or `force`. Fixes go in a new commit.
4. Do not rewrite commits that were already reviewed.

## Parallel tasks

Only with `parallel_implementers` above 1 (skill `delegate-work`, step 4): the orchestrator gives each task its own worktree, branch and database, and merges them locally one at a time, never pushing; the executor works in the worktree it receives. Steps and shared resources: [parallel tasks](assets/parallel-tasks.md).

## Publishing

- Push, PR, merge, rebase and tags, only with the human's permission, every time. Exception: the local merges of step 3 in [parallel tasks](assets/parallel-tasks.md), which `parallel_implementers` above 1 authorizes; they are never pushed. Exception: with unattended mode on as `branch` (both switches `branch`; skill `workflow-conventions`, «Unattended mode»), push the plan's branch and open its PR without asking; never push to `main`, merge or tag.
- PR: a short description of what changes and how it was tested.

## Attribution

The agent does not add trailers. Claude Code adds them by default; the human turns that off in their own settings: [attribution](assets/attribution.md).

## Constraints

- Do not change `~/.claude/settings.json` on your own: it belongs to the human.
- Do not initialize a repository or switch branches with uncommitted changes without asking.
