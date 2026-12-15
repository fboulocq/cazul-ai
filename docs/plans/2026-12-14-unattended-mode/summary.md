# Summary — Unattended mode: the kit keeps working while the human is away

- **Plan:** [plan.md](plan.md)
- **Closed:** 2026-12-14
- **Type · Risk:** FEATURE · Moderate

## What was done

With the human away, the orchestrator keeps working the approved plans: it decides adjustments (`🤖`), makes provisional changes (`⏳`, own commit, confirmed later) and stops only where a human must decide, leaving the task `Blocked` and moving on. It is on only when the userConfig `unattended` and the `state.md` line are both on and equal; `branch` also pushes the plan branch and opens a PR, never `main`. The SessionStart hook warns when the two differ.

## Decisions

| Decision | Why | Source |
|---|---|---|
| Rule owner `workflow-conventions`, formats in `plan-conventions` | one rule lives in one skill | orchestrator, 2026-12-14 |
| At a stop: `Blocked`, `Needs from human` or `⏳`, one `🔴` line, keep working independent tasks | the human finds everything possible done | [round 1](interview.md#round-1) · human |
| Two switches, `branch` exception in `git-conventions`, this repo stays `local` | userConfig is per install; a work repo must not inherit it | [round 1](interview.md#round-1) · human |
| Three levels: `🤖` adjustment, provisional `⏳` change, stop | always advance, never approve its own contract changes | [round 2](interview.md#round-2) · human |
| One pass recommended with unattended on | a stage round approves criteria | [round 2](interview.md#round-2) · human |
| Off when the switches differ | safest reading; matches the hook | [review F01](review.md#s03--round-1) · human, 2026-12-14 |

## Discarded

| What | Why | Source |
|---|---|---|
| The lower value wins when the switches differ | the human chose off | [review F01](review.md#s03--round-1) |
| A token budget per unattended run | later, if quota becomes a problem | [plan](plan.md#out-of-scope) |
| Real unattended sessions to prove it | they spend quota | [plan](plan.md#out-of-scope) |

## Contract changes

- **S03:** T11 (F01 fix) and T12 (polish F02-F04) added after the final review; `Size` Tasks 782-944k → 892-1089k · orchestrator, 2026-12-14
- **Decisions:** off when the switches differ · human, 2026-12-14

## What changed in the model

- **Unattended mode (`unattended`), `Unattended:` line, `🤖` adjustment, provisional change (`⏳`):** new terms — [glossary](../../../conventions/workflow-conventions/SKILL.md#glossary)

## Surprises and lessons

| What happened | What it teaches | About |
|---|---|---|
| An orchestrator wording edit to the hook broke `test-hooks.ps1` (unescaped backticks, exact-text test) | wording inside code or tests goes back to the implementer, or run the tests before committing | the process |
| The `test-hooks.ps1` 1.0 s limit flakes on this machine | re-run once on a time trip | a tool |
| The Skill tool serves the old 1.0.0 cache | executors must read the repo copies | a tool |

## Accepted limits

- No real unattended run was made; the behavior is proven by skill text, the plan checker and the hook tests.

## Left for other work

- None.

## How it went

| Task | Estimate | Tokens | Locations |
|---|---|---|---|
| T01 | 76-92k | 51k | 0 / 0 |
| T02 | 76-92k | 50k | 0 / 0 |
| T03 | 76-92k | 46k | 0 / 0 |
| T04 | 76-92k | 50k | 0 / 0 |
| T05 | 76-92k | 51k | 0 / 0 |
| T06 | 76-92k | 53k | 0 / 0 |
| T07 | 76-92k | 55k | 0 / 0 |
| T08 | 65-80k | 49k | 0 / 0 |
| T09 | 130-150k | 70k | 0 / 0 |
| T10 | 55-70k | 62k | 0 / 2 |
| T11 | 50-65k | 44k | 0 / 0 |
| T12 | 60-80k | 66k | 0 / 0 |

- Tasks 647k against 892-1089k (782-944k for T01-T10: 537k, 31 % under the floor). Reviews 83k (73k + 10k resumed) against 150-170k.
- Skill-pointer tasks cost 44-55k again: the 50-65k factor in «Learnings» holds; T01-T08 were estimated before it was written.
- A hook with tests (T09) cost 70k against 130-150k: estimate such tasks at 70-90k.
