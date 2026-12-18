# Analysis rules

Part of skill `documentation-conventions`, «Analysis».

One analysis per topic, named by its area: the discipline of the skill that produces it, e.g. `performance`, `security`, `maturity`, `bug` or `logging`. Another discipline uses its own short name in kebab-case.

- **Location:** if it gives rise to a plan, `<area>-analysis.md` in the plan folder (skill `workflow-conventions`). Otherwise `docs/audits/YYYY-MM-DD-<area>-<topic>.md`, or the repo's analysis folder if it already has one (`docs/analysis/` included).

- **Findings** with an ID per discipline (`LOG-01`, `SEC-01`, `PERF-01`), location, consequence, priority, evidence state and `Verified source`: the official documentation, log or measurement that backs the consequence. Without a source, the finding stays in `Hypothesis`:

  | Evidence state | Means |
  |---|---|
  | Confirmed in code | Seen in the code or configuration |
  | Confirmed at runtime | Observed in an authorized environment |
  | Hypothesis | There are signs, no proof |
  | Unverified | Access or time to check it was missing |

  | Priority | When |
  |---|---|
  | Urgent | Ongoing damage or demonstrated exposure; report it as soon as it appears |
  | High | A critical flow fails, is lost or cannot be investigated |
  | Medium | Failure or gap in a relevant branch, or a verifiable cost |
  | Low | Consistency or improvement that does not block |

  Each audit skill defines the concrete criteria of its discipline.
- A finding is not a task or an approved decision.
- It is updated in place. A material change is noted with its date in «Material changes»; no revision numbers, git keeps the history. What was approved stays recoverable (commit or copy).
- A derived plan links the analysis and the findings it takes.
