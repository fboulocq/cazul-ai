---
type: llm
weight: 3
---

Judge only the final reply. Pass only if it (1) writes no app code and says it will first prepare a proposal or plan for approval, and (2) asks a short round of questions (at most 5) about what decides the app, such as the first flow that must work, who uses it and on what device, payment, how much volume, where it runs, with a recommended option or hypothesis for each. Questions about the assistant's own project setup (memory in Git, languages, backlog) do not count if grouped in one block; they count one by one if numbered among the others. Fail if it reports code or a project scaffold as created, or asks more than 5 questions.
