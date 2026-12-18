# Maturity assessment

What the app lacks for what it really has to do: no universal checklist, no trendy features.

## Specific steps

- **Context:** application type (API, worker, job, library), users, data, availability, load, integrations and who operates it. Do not invent SLOs, required coverage or retention.
- **Evidence:** `AGENTS.md`, ADRs, code, tests, pipeline and declared configuration. With several components, delegate the evidence per component to the researcher (skill `delegate-work`, «Research»).
- **Path:** pick 2 to 5 critical paths (HTTP entry, database, messages, jobs, files) and trace success, error, cancellation and external effects.
- **Assess only the relevant dimensions** with the [matrix](maturity-detail.md):

  | Dimension | What to look for |
  |---|---|
  | Reliability | Failures, timeouts, idempotency, transactions, retries, recovery |
  | Security | Checklist: `security-baseline`, by the app's exposure; a control missing is a finding |
  | Operations | Checklist: `observability-baseline`, by the app's exposure; a control missing is a finding. Also deployment, backups |
  | Performance | Limits, queries, asynchrony, contention, measured targets |
  | Costs | Avoidable complexity, resources, storage, maintenance |
  | Architecture | Coupling, module boundaries, dependency direction (skill `design-principles`); `docs/technical-design/architecture.md` against the code, if it exists |
  | Tests and quality | Meaningful tests on critical branches, static analysis and guards: formatter, linter, build and tests in a hook or in CI. A repo with no guard at all is a finding (skill `testing-conventions`) |
  | Data | Integrity, migrations, restore; retention or purge only if there is an obligation or growth (skill `archive-and-purge`) |

  Each one gets **relevance** (Required / Recommended / Optional / Not applicable) and **result** (With evidence / Partial / Insufficient evidence / Not applicable). «Insufficient evidence» means unverified, not absent.
- **Finding:** an accepted ADR with its trade-off is respected unless there is new evidence; to change it, propose another ADR. Do not impose microservices, cache, queues, archiving or a coverage percentage without a requirement that asks for it; a worker with no HTTP does not need Swagger or HTTP authentication.
- **Deliver:** matrix, 3 to 7 prioritized next steps (fewer in a Quick one; if there are no proven problems, say so), justified `Not applicable` entries and pending decisions. The human chooses what to run.
- **Specialized detail:** the matrix.

## Hand off

No plan of its own: hand off only the gap that needs it, without running every skill.

| Gap | Next |
|---|---|
| Logs that do not allow investigating | `audit-logging` |
| Authorization, inputs, secrets or exposure | `audit-security` (plus the stack's skill, if any) |
| Bottlenecks | `audit-performance` |
| Measured load or comparison | `benchmark-performance` (plus the stack's benchmark skill, if any) |
| Coverage with a numeric target | `improve-test-coverage` (plus the stack's coverage skill, if any) |
| Work lost, repeated or left half done | `resilience-recovery` |
| Signals in the running app | `verify-running-app` |
| A concrete change to implement | `scope-change` |

## Priority

- **Urgent:** concrete ongoing damage to data, security or operations.
- **High:** a relevant failure is likely in a critical flow.
- **Medium:** gap with argued impact.
- **Low:** optional improvement.

Example: **MAT-01 — Order saved without a published event** (High, Hypothesis). If the broker fails after the commit, the order is left unpublished. Recommendation: assess that flow with skill `resilience-recovery`.
