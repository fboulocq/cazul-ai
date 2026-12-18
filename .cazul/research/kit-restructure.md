# Kit restructure (2026-12-17)

Four read-only researchers (flow, conventions, analysis/meta, cross-cutting load) plus evals runs 43-44.

## Finding

- Splitting saves context only for skills that load conditionally. On the main paths it does not:
  - base, every session: hook + coordinator + ground-rules + continuity ≈ 16k chars;
  - change request, first turn: + scope-change + delegate-work + workflow-conventions ≈ 48k chars;
  - Moderate+: ≈ 84k chars.
- A skill named by another is loaded 1-2 times in 6 (run 43). A rule needed at a fixed step must live in a skill already loaded at that step (run 44: question shape in `ground-rules`, interview 83% vs 38%, design 100% vs 62%).
- Principle: a small core that is always loaded, one skill per activity that loads on its trigger, and `assets/` for whatever an activity uses only sometimes.

## Proposals

### Phase 1: no renames (MINOR)

| ID | Change | Source |
|---|---|---|
| R1 | Delete repeated lines whose owner is `ground-rules`: official docs (8 conventions), test only your own app (5), the `${user_config}` fallback (6 places → one rule) | conventions, cross |
| R2 | Literal reply blocks next to «Questions to the human»: findings report (audits, diagnose, benchmark, resilience), delivery/notify (close, implement, changelog), classification line (type, risk, mode, reason) | cross, analysis |
| R3 | Move sometimes-used sections to `assets/`: delegate-work (14k, loaded on every change for one research call), workflow-conventions checker and unattended, documentation «Analysis» and «Backlog», testing property-based and coverage | conventions, cross |
| R4 | Fix rules missing where they are needed: estimate rules for the researcher (now in `scope-change` step 8); the «skills by what you touch» table for the reviewer (now in `implement-task`); `design-solution` rounds named after `interview-decisions` | flow |
| R5 | `write-skill`: a merge criterion (always loaded together or same step skeleton → one skill, variants in assets), size cap in characters (~6k), «required at a step → in a skill loaded there» | analysis/meta |
| R6 | Where questions and reply formats live: `coordinator` (orchestrator only), not `ground-rules`, which delegated executors load but which forbids them to ask the human. Re-measure | conventions |

### Phase 2: merges (MAJOR)

| ID | Merge | Why |
|---|---|---|
| M1 | `continuity` → `coordinator` (state.md rules into the template) | coordinator loads it on every session |
| M2 | `interview-decisions` → `coordinator` (rounds) + plan rules (saving, template) | needed at fixed steps, loaded 1-2 of 6 |
| M3 | `plan-conventions` → `workflow-conventions` | descriptions point at each other; same callers |
| M4 | `audit-security`, `audit-logging`, `audit-performance`, `assess-application-maturity` → `audit`, one asset per discipline | same skeleton, ~15-20 lines copied in each; one finding contract |
| M5 | `design-solution` owns the architecture piece; `start-project` only for new apps | removes the scope-change → design → start-project bounce |

Keep apart: documentation / technical-design / diagram, logging / observability, domain-modeling, executor skills (research, implement, review, verify), benchmark, diagnose.

### Phase 3

Re-measure the whole suite on Sonnet, then freeze and run Opus.

## Not verified

- How a merged `audit` description triggers compared with four specific ones (needs evals).
- `dotnet-*` user skills that name `plan-conventions`, `design-principles` or the audits.
