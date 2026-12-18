<!--
Rules (delete this comment when saving):
- The researcher returns the report in this shape; the orchestrator saves it (skill delegate-work, step 6) as research/<topic>.md in the plan folder, or .cazul/research/<topic>.md with no plan.
- The ## headings are fixed and go in this order; Tensions only when the research lists them (skill scope-change, step 4); Estimate only when it is a task estimate (step 8). A section with nothing: «None.».
- Evidence: one row per claim, Kind is Fact (with its source: file:line, command or page consulted), Hypothesis (no evidence yet) or Suggested solution (a proposal, never a finding; its source is the rows it rests on). A fact without a source is a hypothesis.
- Not verified: what you could not check and why.
- Floor: as skill scope-change, step 8, says; with no history, say so.
- Estimate table: one row per task, Estimate is the worst-case range (<lo>-<hi>k; a task with its own review adds `· correction <lo>-<hi>k`), Locations the file:line to touch and what changes there, Checks the commands to run.
- Write the content in `Docs language`; the labels stay as they are here.
-->

# Research — <Topic>

- **Plan:** [plan.md](../plan.md) | no plan
- **Source:** <researcher · model · date>

## Question

<The question as assigned, and its limits (repo, documentation, logs).>

## Conclusion

<The answer, first. Assumptions you made, if any.>

## Evidence

| Claim | Kind | Source |
|---|---|---|
| <…> | Fact | <file:line, command or page> |
| <…> | Hypothesis | — |
| <…> | Suggested solution | <the fact or hypothesis rows it rests on> |

## Tensions

- <Only when the research feeds an interview (skill scope-change, step 4, which lists the kinds). One line per tension, with its source.>

## Not verified

- <What you could not check, and why.>

## Estimate

- **Floor:** <k per assignment, and where it comes from>
- **Factors:** <the «Learnings» factors applied and to which tasks, or «none»>

| Task | Estimate | Locations | Checks |
|---|---|---|---|
| <T01> | <lo>-<hi>k | <file:line, what changes> | <command> |
