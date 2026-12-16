# Summary — Diagrams, a smaller documentation skill and leaner subagents

- **Plan:** [plan.md](plan.md)
- **Closed:** 2026-12-16
- **Type · Risk:** CHANGE · Moderate

## What was done

`documentation-conventions` was split into three skills, keeping its name: `technical-design-conventions` (glossary, Technical Design, architecture, data model, contracts, rules) and `diagram-conventions` (format and view). The keys-only ERD opens `data-model.md`, and `design-solution` draws it as a draft in the chat before the human approves the model. The Technical Design offer accepts «not now» (`later`, with a backlog item) and may grow progressively in an existing project. `audit-performance` lists what runs at the same time on the same data. `ground-rules` owns when to draw and the rule on code a change leaves unused; the start hook's brevity line names the trigger. `interview-decisions` asks for the outcome first when the goal is unclear. `sync-setup` proposes turning off rarely used project MCP servers and unused claude.ai connectors.

## Decisions

| Decision | Why | Source |
|---|---|---|
| Split keeping the name `documentation-conventions` | Renaming breaks its users (MAJOR) | [plan](plan.md#decisions) · human, 2026-12-16 |
| ERD at the top of `data-model.md`; draft ERD in `design-solution` | The human must see the model before approving it | [plan](plan.md#decisions) · human, 2026-12-16 |
| «Not now» is `later (BL-NN, YYYY-MM-DD)` with a backlog item | A user who does not know the Technical Design would lose it for good | [plan](plan.md#decisions) · human, 2026-12-16 |
| Diagram trigger owned by `ground-rules`, named in the hook line | The hook line is the only text every session carries | [plan](plan.md#decisions) · human, 2026-12-16 |
| Outcome question is open, an explicit exception | Options would presume the goal | [plan](plan.md#decisions) · human, 2026-12-16 |
| T16 (implementer preload) to the backlog | Low saving against its cost | [plan](plan.md#decisions) · human, 2026-12-16 |
| `disableClaudeAiConnectors` instead of `ENABLE_CLAUDEAI_MCP_SERVERS` | The documented setting for a settings file; the env var is a shell override | [review](review.md#s06--round-1) F04 · orchestrator, 2026-12-16 |
| No second review round for S01 | No blockers, two one-line fixes | [review](review.md#s01--round-1) · orchestrator, 2026-12-16 |

## Discarded

| What | Why | Source |
|---|---|---|
| «Enable it again in `/mcp`» for a server in `disabledMcpjsonServers` | `/mcp` writes other keys; the entry keeps rejecting it | [review](review.md#s06--round-1) F03 · orchestrator, 2026-12-16 |
| Dropping «or it replaces longer text» from «Brevity» | It narrowed when to draw | [review](review.md#s06--round-1) F06 · orchestrator, 2026-12-16 |

## Contract changes

- **S06:** T16 dropped to the backlog (BL-08) at approval; AC12 removed — human, 2026-12-16
- **S06:** AC11's «Tested in» names the docs check instead of the `sync-setup` scenario, which does not exercise it (F08) — orchestrator, 2026-12-16

## What changed in the model

None.

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| T01 could not commit until `docs/skills.md` had the new row (validator rule 10) | Creating a skill includes its catalog row and `plugin.json` entry in the same task | the process |
| An implementer launched without `model` ran on opus, not the routed sonnet | Pass `model` from `agent-routing.json` on every Agent call | a tool |
| The executor wrote the wrong way to re-enable an MCP server; only the reviewer's doc check caught it | A task that writes Claude Code settings must cite the doc page in its assignment | the process |
| Skill-text tasks cost 10-60k against 46-100k estimated | The floor and the «pure skill-text» factor still overestimate moves and pointer edits | the process |
| Implementers wrote `~75k` and `this commit` in «Implemented»; the plan checker rejects `~` | Assignments must give the exact field format | the process |

## Accepted limits

- No real session was run (`design-new-project`, `design-decline`, `sync-setup`) and the diagram trigger was not tried in a chat: quota (BL-09).
- `disableClaudeAiConnectors` may not apply in the desktop app's local sessions; `sync-setup` checks `/mcp` and reports.

## Left for other work

- [BL-08](../../backlog.md) The implementer preloads only the executor part of `implement-task`
- [BL-09](../../backlog.md) Real sessions and a chat test of the diagram trigger

## How it went

- **Stages:** 6, 5 implementer assignments (3 sonnet, 2 opus by mistake) and 2 reviews (opus)
- **Interview:** in chat, 6 decisions approved plus 4 at plan approval
- **Review:** S01 round 1, 0 blockers, 2 Suggestions; final round 1, 1 blocker and 6 Suggestions, all fixed by the orchestrator
- **Tests:** `check-skills.ps1`, `test-check-skills.ps1`, `test_check_plan.ps1` (385), `hooks/test-hooks.ps1` (99), `claude plugin validate .`, `claude plugin test .` (17)
- **Orchestrator:** Claude Code · opus
- **Count:** tasks 423k + reviews 237k = 660k (orchestrator not counted)
- **Estimate vs actual:**

  | Task | Estimate | Actual | Deviation | Locations |
  |---|---|---|---|---|
  | T01 create technical-design-conventions | 60-80k | 60k | 0 | 2 outside (T03 and T04 work pulled in for the validator) |
  | T02 create diagram-conventions | 50-65k | 25k | -25k (-50 %) | 2 outside (same reason) |
  | T03 trim documentation-conventions | 60-80k | 15k | -45k (-75 %) | 0 outside |
  | T04 register | 50-65k | 21k | -29k (-58 %) | 0 outside |
  | T05 flow callers | 60-75k | 21k | -39k (-65 %) | 0 outside |
  | T06 other callers | 50-65k | 21k | -29k (-58 %) | 0 outside |
  | T07 CHANGELOG | 46-50k | 20k | -26k (-57 %) | 0 outside |
  | T08 ERD on top | 50-65k | 45k | -5k (-10 %) | 0 outside |
  | T09 draft ERD | 50-65k | 10k | -40k (-80 %) | 0 outside |
  | T10 TD later | 80-100k | 25k | -55k (-69 %) | 1 outside (Backlog follow-up by the orchestrator) |
  | T11 concurrency | 55-70k | 10k | -45k (-82 %) | 0 outside |
  | T12 ground-rules | 60-75k | 40k | -20k (-33 %) | 0 outside |
  | T13 hook line | 70-90k | 30k | -40k (-57 %) | 0 outside |
  | T14 outcome question | 60-80k | 40k | -20k (-33 %) | 0 outside |
  | T15 sync-setup MCP | 60-80k | 40k | -20k (-33 %) | 0 outside |

  Actuals are per-assignment totals split by the executors, so single tasks are approximate; tasks run in batches of 3-4 per assignment share the start cost, which is why many fall under the floor. Batching small text tasks in one assignment roughly halves their cost.
