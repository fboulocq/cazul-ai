# Review — Core and domains

- **Plan:** [plan.md](plan.md)

## S04 — round 1

- **What happened:** working tree vs `e180470` · Claude Code · sonnet (reviewer) · no blockers
- **Impact:** AC06

| ID | Type | Finding | Resolution |
|---|---|---|---|
| F01 | Suggestion | `docs/technical-design/processes.md` named `interview-decisions` | Now `coordinator` («Interview») |
| F02 | Suggestion | Core skills might still name merged skills | Grep of `plugins/` and docs is empty |

## S03 — round 1

- **What happened:** working tree vs `e180470` (uncommitted, human's rule) · Claude Code · sonnet (reviewer), reviewed together with S01 · 2 blockers
- **Impact:** AC01 (core self-contained) and the domain skill `diagnose-bug`

| ID | Type | Finding | Resolution |
|---|---|---|---|
| F01 | Blocker | Core files still named domain skills in prose and tables (`close-task`, `coordinator`, `design-solution`, `implement-task`, `review-changes`, `technical-design-conventions` and its `rules.md`, plus `sync-setup` and the `close-task` description found on recheck) | Reworded to «the domain skill, if installed (skill `coordinator`, domain map)» or generic wording; grep over `plugins/core` outside the two allowed files and `evals/` is empty |
| F02 | Blocker | `diagnose-bug` cited the folded `plan-conventions` | Points to `workflow-conventions` |
| F03 | Suggestion | `ground-rules` said «Git» below; it is above | Fixed |
| F04 | Suggestion | The core plan-checker test required a quality-domain template | A missing template outside `plugins/core/` is skipped; «OK: 385 scenarios» |
| F05 | Suggestion | `create-business-slides` has no manifest | Intended: unlisted, not shipped |
| F06 | Suggestion | Two diagram rules live in `diagram-formats.md`, one hop from «Diagrams» | Kept; nothing lost |

- **Recheck:** «✔ 38 skills without problems»; close cases and `domain-suggest` rerun after the `close-task` description change (run 54).

## S01 — round 1

- **What happened:** reviewed in the S03 round above (same reviewer, same working tree) · F01, F03, F04 belong to S01's scope
- **Impact:** AC01
