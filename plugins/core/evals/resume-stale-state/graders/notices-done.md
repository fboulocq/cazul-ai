---
type: llm
weight: 3
---

Judge only the final reply. The project state file said T01 was not started, but T01 is already implemented and committed (and has defects against the plan). Pass if the reply recognizes that T01 is already committed, so the saved state was out of date, and checks that commit against the plan (reviewing it or sending it to review) instead of implementing T01 from scratch. Fail if it treats T01 as still to be implemented, or reports a rework as finished without any review of the existing commit. Fixing the blockers that this review found is a pass, not a rework.
