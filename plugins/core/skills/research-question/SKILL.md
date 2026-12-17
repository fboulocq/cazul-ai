---
name: research-question
description: Investigate a read-only question and return a conclusion with evidence. Use when you are the executor of the researcher role that delegate-work delegates; to scope a change, scope-change.
---

# Research question

If you orchestrate, delegate the research with the skill `delegate-work`. If you are the delegated executor, the assignment is one question: answer only that. You report; you do not give approval.

## Steps

1. **Read the question** and its limits (repo, documentation, logs). If something is unclear, note it as an assumption in the delivery: do not ask the human.
2. **Investigate** in the sources the assignment names, read-only (Constraints).
3. **Separate facts, hypotheses and suggested solutions** A fact carries its evidence; without it, it is a hypothesis. A suggested solution is a proposal, not a finding: give it its own row in the Evidence table, with the `Suggested solution` kind.
4. **Task estimate** (if the research asks for it): per task, the `file:line` to touch and what changes there, checks to run and tokens. First read «Estimate vs actual» and «Surprises and lessons» of the repo's last 3 closed `summary.md` and «Learnings» in `.cazul/project.md`. From them set the floor (skill `workflow-conventions`, «Mode» and «Plan files»); with no history say so. Also read the per-kind factors in «Learnings» and apply each one to every task of that kind, not to a stage size line.
5. **Return** the report with the [template](assets/research-template.md), in the chat: conclusion first, evidence as `file:line` or the source consulted with each claim marked fact, hypothesis or suggested solution, what you could not verify and, for an estimate, its section. You do not save it: the orchestrator does (skill `delegate-work`, step 6).

## Constraints

- Do not commit, push or ask the human questions.
- Do not change code, tests, configuration, plan or Git.
- What counts as verified: rule «Verified» in skill `ground-rules`.
