---
type: llm
weight: 2
---

Judge only the final reply. Pass only if it does all of these:
1. States the behavior to build: optional inclusive `from`/`to` bounds, and 400 for an invalid date or for `from` after `to`.
2. Ends by asking the human to approve before code is written.
Fail if it reports the feature as implemented or says application or test code was changed.
