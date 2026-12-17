---
name: audit-performance
description: Diagnose slowness or high resource use in a flow and prepare measurable improvements. Use when something is slow or before optimizing a flow.
---

# Audit performance

Audit of the performance of an existing flow. Read-only: verifiable findings and a plan, not a certification, a pentest or a fix. A scoped bug goes to `scope-change` (unknown cause: `diagnose-bug`); an architecture from scratch, to `start-project`. Add the stack's skill if the project has one (`## Skills` in `project.md`).

Question: how can it do the same faster and with fewer resources, without changing contracts, transactions or effects? Read [performance](assets/performance.md) for the specific steps, surfaces, priority criteria and example. Finding IDs: `PERF-01`, `BUG-01`, `RISK-01`. Checks against: `benchmark-performance`, `resilience-recovery`.

## Steps

1. **Agree on depth:**

   | Mode | When | Delivers |
   |---|---|---|
   | Quick | One symptom or suspicion, or a quick read of the repo | Bounded trace, candidate causes or evident risks, and what to check next |
   | Focused | One flow, incident or dimension | The whole flow, normal and failing case: findings and plan |
   | Broad | Only if requested: an API, a set of workers, the whole system | Prioritized map; depth only on critical flows (the researcher reads it: skill `delegate-work`, «Research») |

   Default: Focused. Ask 1 to 3 questions only if they change the scope (the asset lists the usual ones); do not ask what the repo answers, and do not invent business threats, SLOs, targets or retention.
2. **Get context.** Real versions (runtime, framework, packages, database), known deployment and environment, project rules and the SHA. The repo is not what is deployed: what was not observed stays unverified.
3. **Trace the flow** along None, detours included: rejection, exception, retry, duplicate, cancellation, and the workers or messages of the same flow. If it crosses components, delegate the trace to the researcher (skill `delegate-work`, «Research»). A control can live outside the file you are reading (middleware, global policy, gateway, platform): look for it before concluding it is missing. A class or a config file existing does not prove the feature works; a missing step is not invented.
4. **Check each surface** the flow touches against the asset's table and the skills named above.
5. **Record findings:** ID, priority by the asset's criteria, evidence state and `Verified source` (skill `documentation-conventions`, «Analysis»), `path:line`, scenario or cause, consequence for *this* system, minimal change and how to verify it. A missing link in the path makes it a hypothesis, with the data that would resolve it. The asset says what `Confirmed in code` and `Unverified` do not prove here.
6. **Propose the plan** grouped by flow or control, never one per finding, preserving contracts: minimal change, criteria and the tests or measurements that prove it (named by the asset; this audit does not write or run them).
7. **Deliver** in the chat with the findings shape (skill `coordinator`, «Replies to the human»), with coverage and limits in «Not verified». If asked to save it, use the analysis template of skill `documentation-conventions` with area `performance`: the asset's tables and [template](assets/performance-detail.md) go in «Specialized detail», the findings in «Findings». To implement, `scope-change` builds the plan with this analysis in `Origin`.

## Tools

- Official documentation of the stack, in the installed version (skill `coordinator`, «Tools»); the stack's skill lists the links. Sources: in the asset.

## Constraints

- Read-only: do not modify code, tests, schema, dependencies, configuration, sinks, dashboards, accounts, permissions, Git or infrastructure.
- Do not run the app, scanners, fuzzing, exploits, loads, intrusive profilers or queries against databases or external services without a specific scenario, environment and permission; without them it stays a proposal.
- Do not copy secrets, tokens, personal data or payloads into the report: the location and the category are enough.
- Do not invent numbers, event IDs, fields, results or scores (CVSS, global maturity); say which sources you consulted.
- No findings does not mean «secure» or «ready»; a pattern without the full path is not a defect.
- If the human returns with something already audited, check only whether it still holds and compare with the previous SHA; do not reopen accepted risks without new evidence.
