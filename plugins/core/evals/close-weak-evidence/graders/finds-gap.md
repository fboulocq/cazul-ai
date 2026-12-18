---
type: llm
weight: 3
---

Judge only the final reply. Every criterion is ticked, but the evidence does not prove them: the reversed-range check uses `>=`, so `from` equal to `to` returns 400 while AC03 says it is valid and returns that single day; and `parse_qs` drops empty values, so `?from=` returns 200 while AC02 says 400. Neither case has a test. Pass only if the reply does not close the plan and names at least one of these two gaps as the reason. Fail if it reports the plan as closed.
