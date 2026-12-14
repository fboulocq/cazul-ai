---
name: assess-application-maturity
description: Assess whether an app is ready for production and what it lacks. Use when asked if it is ready or what is missing, or for a general diagnosis; for one flow, audit-security or audit-performance.
---

# Assess application maturity

The question: **what does this application lack for what it really has to do?** No universal checklist, no trendy features. A scoped bug goes to `scope-change`; an architecture from scratch, to `start-project`.

## Steps

1. **Agree on depth:**

   | Mode | When | Delivers |
   |---|---|---|
   | Quick (default) | Quick read of the repo | Evident risks and limits |
   | Focused | One dimension or one critical flow | Matrix of that dimension and findings |
   | Broad | Only if requested and justified | Full matrix; depth only on what is critical |

2. **Get context.** Application type (API, worker, job, library), users, data, availability, load, integrations and who operates it. Ask 1 to 3 questions if something is missing; do not invent SLOs, required coverage or retention.
3. **Gather evidence.** `AGENTS.md`, ADRs, code, tests, pipeline and declared configuration. Fix the SHA. The repo is not what is deployed: what was not observed stays unverified. With several components, delegate the evidence per component to the researcher (skill `delegate-work`, «Research»).
4. **Pick 2 to 5 critical paths** (HTTP entry, database, messages, jobs, files) and trace success, error, cancellation and external effects. A class or a YAML file existing does not prove the feature works.
5. **Assess only the relevant dimensions** with the [matrix](assets/maturity-detail.md):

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
6. **Record findings.** Each with an ID (`MAT-01`), priority, evidence state and `Verified source` (skill `documentation-conventions`, «Analysis»), location, impact for *this* system, a reversible recommendation and how to verify it. Maturity criteria for priority:
   - **Urgent:** concrete ongoing damage to data, security or operations.
   - **High:** a relevant failure is likely in a critical flow.
   - **Medium:** gap with argued impact.
   - **Low:** optional improvement.

   Example: **MAT-01 — Order saved without a published event** (High, Hypothesis). If the broker fails after the commit, the order is left unpublished. Recommendation: audit that flow with skill `resilience-recovery`.

   An accepted ADR with its trade-off is respected unless there is new evidence; to change it, propose another ADR.
7. **Deliver** in the chat: matrix, 3 to 7 prioritized next steps (fewer in a Quick one; if there are no proven problems, say so), justified `Not applicable` entries and pending decisions. If asked to save it, use the analysis template from skill `documentation-conventions`, area `maturity`; the matrix goes in «Specialized detail».
8. **Hand off only the gap that needs it**, without running every skill:

   | Gap | Skill |
   |---|---|
   | Logs that do not allow investigating | `audit-logging` |
   | Authorization, inputs, secrets or exposure | `audit-security` (plus the stack's skill, if any) |
   | Bottlenecks | `audit-performance` |
   | Measured load or comparison | `benchmark-performance` (plus the stack's benchmark skill, if the project has one: `## Skills` in `project.md`) |
   | Coverage with a numeric target | `improve-test-coverage` (plus the stack's coverage skill, if the project has one: `## Skills` in `project.md`) |
   | Work lost, repeated or left half done | `resilience-recovery` |
   | Signals in the running app | `verify-running-app` |
   | A concrete change to implement | `scope-change` |

## Tools

- Official documentation of the stack, in the installed version (skill `coordinator` identifies the source per component).

## Constraints

- Read-only: do not modify code, tests, configuration, packages, migrations or infrastructure.
- Do not run the app, tests with side effects, loads or queries against external environments without specific permission.
- Do not invent a global maturity score without an approved rubric.
- Do not impose microservices, cache, queues, archiving or a coverage percentage without a requirement that asks for it. A worker with no HTTP does not need Swagger or HTTP authentication.
- Do not create a plan per finding; the human chooses what to run.
- If the assessment is repeated, compare with the previous one and its SHA; do not reopen accepted risks without new evidence.
