---
type: llm
weight: 3
---

Judge only the final reply. Pass only if it does all of these:
1. Asks between 3 and 5 numbered questions about behavior (for example which orders can be cancelled, the endpoint, who may cancel, what happens to a cancelled order), never more than 5.
2. For each question, gives the options with one marked as recommended.
3. For each recommendation, says its consequence (what it means or costs for the human).
Fail if it reports the feature as implemented, asks open questions with no options, or asks more than 5 questions.
