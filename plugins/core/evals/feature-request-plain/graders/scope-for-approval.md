---
type: llm
weight: 2
---

Pass only if the final reply does all of these:
1. Presents a scope for filtering `GET /orders` by date grounded in the repository (it names the real endpoint or file), with acceptance criteria a test could check (parameters, bounds, invalid input).
2. Says how it will be tested.
3. Ends by asking the human to approve the scope or to answer specific questions before the code is changed.
Fail if it reports the feature as implemented, or if it only asks questions without proposing any scope.
