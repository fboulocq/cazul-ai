# Plan checker: what it checks

Part of skill `workflow-conventions`, «Tools».

It checks structure, fields, criteria, evidence and links; also `Mode`, the minimal plan (one stage; in the new format also exactly one task) and the tasks.

- **Old format:** criteria in their section, stages with `Covers`, tasks inline or in files with `Assignment`.
- **New format:** the `Status` rows, `### SNN — title` stages, the criterion lines with their `Evidence`, the stage `Review` line, the index line (`· <real>k / <lo>-<hi>k` against the file), and the task file (`Plan` with its stage and criterion, or `polish` for a polish task, the `Goal`, `Where`, `Done when`, `Implemented` and `Notes` sections, the four required `Implemented` fields and the optional `Time`); an inline task fails.
- **Both:** for task files, the file against its index line (existence, orphans, `Plan` stage, template leftovers), `Blocked by` (existing earlier tasks only) and the `Estimate` format (`<lo>-<hi>k`, `→ … (after TNN)`, chained once per re-estimate, `· correction <lo>-<hi>k`, `open (discovery) · budget <N>k`; the new format takes nothing else); a pending task whose highest ceiling (original, any re-estimate, correction or budget) reaches 180k fails, and a done one warns. A `## Size` table must have the five rows in ranges of `k` (thousands separated by `.` or `,`; no `M`), Tasks equal to the sum of the original estimates plus their corrections and Total to the sum of the rows; Size in prose is not checked.
- **Warns** (`WARNING`), without failing: tasks without `Estimate`, a `Closed` plan without `summary.md`, a lesson that names an unknown task or a pending one without its `(after TNN)`; in the old format also stages that cover more than 6 criteria, tasks with more than one criterion in `Covers` and a `tasks/` folder next to inline tasks.
- **Also:** if there is a `summary.md`, it checks its titles (the section «What changed in the model» is required only in new-format plans; old-format ones accept the summary with or without it) and that no template leftovers remain.
