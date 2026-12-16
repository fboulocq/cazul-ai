# Research — Scope of the diagrams and documentation split plan

- **Plan:** [plan.md](../plan.md)
- **Source:** researcher · Claude Code haiku · 2026-12-16; Turnearte context measurement by the orchestrator, 2026-12-16

## Question

Tensions, references to move and per-task estimates for: splitting `documentation-conventions` into three skills, the ERD on top of the data model and its draft in `design-solution`, the Technical Design «not now», the concurrency view, the diagram trigger and orphan rule in `ground-rules` and its hook line, the outcome question. Read-only, repo copies.

## Conclusion

The split touches ~25 files and goes expand–contract. The diagram trigger has three owners today and must end in one. The outcome question needs an explicit exception to the options-and-recommendation format. A subagent's ~45k first context in Turnearte comes from deferred tool names (a large project MCP server and claude.ai connectors the agents' exclusion does not match), not from reading the plan.

## Tensions

- `AGENTS.md` «Constraints»: one skill at a time and no other skills without asking; the human approved the set in chat (2026-12-16); one skill per task.
- `scripts/check-skills.ps1:107-113` (rule 5): a `SKILL.md` link into another skill's folder fails; moved asset links become skill names.
- Diagram trigger owners: `conventions/documentation-conventions/SKILL.md:183`, `conventions/ground-rules/SKILL.md:34`, `flow/coordinator/SKILL.md:36`.
- `flow/interview-decisions/SKILL.md:11` requires options and a recommendation; an outcome question is open. Unattended mode stops at interviews (`conventions/workflow-conventions/SKILL.md`, «Unattended mode»).
- Technical Design refusal wording in `flow/coordinator/assets/project-template.md:60`, `flow/scope-change/SKILL.md:40`, `conventions/documentation-conventions/SKILL.md:114`; `tests/sessions/design-decline/scenario.json:7` expects the dated refusal.
- «Mandatory» Technical Design sections (`conventions/documentation-conventions/SKILL.md:117-119`) against a partial, progressive one.
- ERD rule repeated in `conventions/documentation-conventions/SKILL.md:119`, `assets/technical-design.md:30-35`, `assets/data-model.md:7`, `assets/data-model-example.md:6`.
- `hooks/session-start.sh:50` must equal `hooks/test-hooks.ps1:23`; the hook test has a 1 s limit that flakes.
- The Skill tool serves the plugin cache (1.2.0), not the repo copies.
- `.cazul/project.md` records kit 1.1.0; the installed one is 1.2.0.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| References to moved sections, by target: glossary `AGENTS.md:30`, `flow/interview-decisions/SKILL.md:16`, `flow/review-changes/SKILL.md:67`, `flow/design-solution/SKILL.md:26`; Technical Design `flow/design-solution/SKILL.md:20,43`, `flow/scope-change/SKILL.md:40`, `flow/start-project/SKILL.md:54`, `flow/close-task/SKILL.md:32`, `flow/review-changes/SKILL.md:63`, `flow/implement-task/SKILL.md:43`, `docs/skills.md:75`, `tests/sessions/design-new-project/scenario.json:6`; architecture `flow/start-project/SKILL.md:52`, `conventions/design-principles/SKILL.md:30,35`, `conventions/design-principles/assets/architecture-styles.md:172`; rules `flow/design-solution/SKILL.md:30`, `flow/review-changes/SKILL.md:66`; diagrams `conventions/resilience-recovery/SKILL.md:30`, `flow/coordinator/SKILL.md:36`, `conventions/ground-rules/SKILL.md:34` | Fact | `grep -rn documentation-conventions .` minus `CHANGELOG.md` and `docs/plans/` |
| Analysis, ADR and Backlog references stay with `documentation-conventions` | Fact | same grep |
| Registration: `.claude-plugin/plugin.json:38`, `docs/skills.md:75`, `AGENTS.md:30,34-35`; nothing in `scripts/`, `hooks/`, `agents/`, `README*`, `site/` | Fact | same grep |
| No kit rule on code a change leaves unused | Fact | `grep -rni "unused\|dead\|leftover"` over `SKILL.md` |
| Turnearte implementer T45 first context 44.7k before any tool; first reads were its task file and a contract, never `plan.md` | Fact | subagent transcript `agent-ac5aa4c47fe3353bf.jsonl`, usage of the first assistant message |
| Its deferred tool list is 57 KB: `mcp__dokploy__*` (1204 matches), `mcp__<uuid>__*` claude.ai connectors (90), `next-devtools` (8) | Fact | same transcript, `deferred_tools_delta` attachment |
| A researcher in this repo starts at 32.7k | Fact | transcript `agent-a77145600f1322ec9.jsonl` |
| Kit skill text grew 260 KB (1.0.0) → 272 KB (1.2.0) | Fact | `wc -c` over the plugin cache versions |
| `agents/implementer.md` excludes `mcp__claude_ai_*`, which does not match connectors named by UUID | Fact | `agents/implementer.md:4`; connector names in the transcript |
| Dropping Dokploy and the connectors saves ~12-15k per subagent | Hypothesis | — |

## Not verified

- Line numbers drift after each task; executors open each location first.
- No test or real session was run.

## Floor

46k: lowest real task in the last 3 summaries (unattended T03). No estimate goes below it.

## Estimate

| Task | Estimate | Locations | Checks |
|---|---|---|---|
| T01 | 60-80k | `conventions/documentation-conventions/SKILL.md:102-123,143-179`, 12 assets | `check-skills.ps1`, `git ls-files --eol` |
| T02 | 50-65k | `conventions/documentation-conventions/SKILL.md:181-207,212`, `assets/diagram-examples.md` | `check-skills.ps1` |
| T03 | 60-80k | `conventions/documentation-conventions/SKILL.md:1-36,102-213` | `check-skills.ps1`, grep of asset links |
| T04 | 50-65k | `.claude-plugin/plugin.json:38`, `docs/skills.md:75`, `AGENTS.md:30,34-35` | `check-skills.ps1`, `claude plugin validate .` |
| T05 | 60-75k | flow callers above | `check-skills.ps1`, grep |
| T06 | 50-65k | conventions and tests callers above | `check-skills.ps1`, `test-check-skills.ps1` |
| T07 | 46-50k | `CHANGELOG.md` `[Unreleased]` | diff only in `[Unreleased]` |
| T08 | 50-65k | data-model and technical-design templates | `check-skills.ps1`, `test_check_plan.ps1` |
| T09 | 50-65k | `flow/design-solution/SKILL.md:28` | `check-skills.ps1` |
| T10 | 80-100k | technical-design-conventions, `flow/scope-change/SKILL.md:40`, `project-template.md:60` | `check-skills.ps1`, grep |
| T11 | 55-70k | `analysis/audit-performance/SKILL.md:22,29`, diagram view table | `check-skills.ps1` |
| T12 | 60-75k | `conventions/ground-rules/SKILL.md:14,34`, `flow/coordinator/SKILL.md:36` | `check-skills.ps1`, grep |
| T13 | 70-90k | `hooks/session-start.sh:50`, `hooks/test-hooks.ps1:23` | `test-hooks.ps1`, `claude plugin test .` |
| T14 | 60-80k | `flow/interview-decisions/SKILL.md:8-11`, `flow/scope-change/SKILL.md:12`, `flow/coordinator/SKILL.md:23` | `check-skills.ps1` |
| T15 | 60-80k | `meta/sync-setup/SKILL.md` «Plugins», `docs/guides/uninstall.md:35-37` | `check-skills.ps1` (orchestrator estimate) |
| T16 | 60-80k | `agents/implementer.md`, `flow/implement-task/SKILL.md` | `check-skills.ps1`, `claude plugin validate .` (orchestrator estimate) |
