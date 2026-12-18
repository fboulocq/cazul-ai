# Summary — Split the kit into a core plugin and domain plugins

- **Plan:** [plan.md](plan.md)
- **Closed:** 2026-12-18
- **Type · Risk:** CHANGE · Moderate

## What was done

The kit ships as one marketplace with a core plugin (`cazul-ai`, the flow and the by-touch quality rules) and six domain plugins installed on demand (operations, data, performance, security, quality, automation), plus the optional stack plugin `cazul-ai-dotnet`. `coordinator` names a missing domain with its install command and never installs it. Released as 2.0.0 (PR fboulocq/cazul-ai#6, tag `v2.0.0`).

## Decisions

| Decision | Why | Source |
|---|---|---|
| Core plus installable domains, not one «extras» plugin | Each domain answers a different need and the agent can suggest it | [plan](plan.md#decisions) · human, 2026-12-17 |
| Build and measure the core before the domains | The core must prove it holds the value first | [plan](plan.md#decisions) · human, 2026-12-17 |
| `security-baseline` and `observability-baseline` stay in core | Every app needs them | [plan](plan.md#decisions) · human, 2026-12-17 |
| `audit` split again, one per domain | Each audit lives in its domain plugin | [plan](plan.md#decisions) · human, 2026-12-17 |
| The agent never installs a plugin | Installing changes the human's setup | [plan](plan.md#decisions) · orchestrator, 2026-12-17 |
| Stack plugins read from the domain map (`Stack:` rows), not hard-coded in the hook | The core stays agnostic and the map can grow | chat · human, 2026-12-18 |
| Option `start_mode` (auto / manual) and install scopes in the README | A less invasive start for people who load `coordinator` themselves | chat · human, 2026-12-18 |

## Discarded

| What | Why | Source |
|---|---|---|
| A single «extras» plugin for everything outside the core | Domains answer different needs; one blob cannot be suggested by topic | [plan](plan.md#decisions) |
| Naming `cazul-ai-dotnet` inside the hook text | The core must stay agnostic | chat · human, 2026-12-18 |

## Contract changes

- **Scope:** added during the plan, with the human's approval: `cazul-ai-dotnet` (2026-12-18), `start_mode` and install scopes (2026-12-18). Both measured (runs 66-67).
- **AC05:** accepted with `claude plugin validate` per domain; install-and-list was not run, because the agent never installs a plugin · orchestrator, 2026-12-17.

## What changed in the model

None. The kit has no data model; the shared formats (plan, statuses, IDs) did not change.

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| The core alone kept the suite near 90% (run 52) | The measured value sits in the flow, as the hypothesis said | the process |
| The start hook used bash syntax and broke under dash on Linux CI after the merge | Hooks must be parsed with dash locally; Git Bash's `sh` is bash. `test-hooks.ps1` now checks it | a tool |
| The stack-plugin offer lands only 3 of 6 runs (BL-18) | A one-time notice competes with the task; it needs a stronger trigger | the process |

## Accepted limits

- The stack-plugin offer is not reliable (BL-18); the work is done either way.
- The plan's estimates are for implementer tasks; eval spend (runs 52-67) was tracked apart in [RUNS.md](../../../plugins/core/evals/RUNS.md).

## Left for other work

- [BL-11](../../backlog.md) cheaper eval protocol
- [BL-16](../../backlog.md) `coordinator` over its size cap
- [BL-18](../../backlog.md) reliable stack-plugin offer
- [BL-19](../../backlog.md) shrink the by-touch loads in implementers
- [automate-process](../2026-12-17-automate-process/plan.md) stays open: AC02 needs a trial with the person

## How it went

- **Stages:** 4, all delegated to the implementer (sonnet)
- **Interview:** no formal rounds; decisions agreed in chat
- **Review:** S01+S03 one round, 2 blockers fixed; S04 one round, no blockers
- **Tests:** validator, hook and plan-checker tests; evals runs 52-67 on Sonnet (plus 55-56 on Opus)
- **Orchestrator:** Claude Code · opus
- **Count:** 441k tokens over 8 tasks; time 27m 44s over 7 tasks (T04 has none)
- **Estimate vs actual:**

  | Task | Estimate | Actual | Time | Deviation | Locations |
  |---|---|---|---|---|---|
  | T01 move the core | 90-130k | 109k | 8m 37s | 0 | 0 outside, 0 wrong |
  | T02 fold conventions | 60-90k | 46k | 4m 54s | -23% | 0 outside, 0 wrong |
  | T03 validator and tests | 70-100k | 46k | 4m 54s | -34% | 0 outside, 0 wrong |
  | T04 measure the core | 40-60k | 30k | - | -25% | 0 outside, 0 wrong |
  | T05 split audit | 80-120k | 67k | 1m 15s | -16% | 0 outside, 0 wrong |
  | T06 manifests and marketplace | 60-90k | 30k | 2m 52s | -50% | 0 outside, 0 wrong |
  | T07 domain map and case | 60-90k | 31k | 2m 52s | -48% | 0 outside, 0 wrong |
  | T08 docs and version | 80-120k | 82k | 2m 00s | 0 | 0 outside, 0 wrong |

  Six of eight tasks came in under range: mechanical moves and manifests are overestimated by about 30-50%; a `Factor:` line for that kind is worth considering. The researcher's locations were exact.
