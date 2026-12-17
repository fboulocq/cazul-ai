---
name: close-task
description: Close a stage or plan with current evidence and a blocker-free review, and update the plan. Does not publish. Use when the review is done or closing is requested.
---

# Close task

Without a plan there is nothing to close: a low-risk change ends with the delivery of `implement-task`.

## Steps

1. **Check** the plan. Close only if all of this holds:

   | What | Must be |
   |---|---|
   | Criteria | All `[x]` with `Evidence` that proves them: read each criterion against the code and its test; a case it names that the code breaks or no test asserts leaves it unmet. None with `Pending` |
   | Review | If the risk requires it (skill `workflow-conventions`), each stage without blockers (`no blockers`). With `Review: at the end`, the required one is the last stage's, without blockers; earlier stages do not need one separately |
   | Decisions | None ⏳; a provisional `⏳` (skill `workflow-conventions`, «Unattended mode») blocks the close until the human answers: ✅ keeps it, a refusal reverts its commit and the dependent tasks are redone |
   | Agreed tests | The human or external ones already agreed, done. A 200 or a message in a queue does not prove the final effect |

   If something is missing, leave the matching `Status` (skill `workflow-conventions`), note what is missing and warn.
2. **Check that the evidence is still valid.** Compare the tested and reviewed SHA with `HEAD` (`git diff <sha> HEAD` and `git status --short`):

   | Changed since that SHA | Do |
   |---|---|
   | Nothing | Reuse the evidence; do not repeat tests |
   | Only documentation | `git diff --check` and links |
   | Tests | Run the changed tests |
   | Code, contracts, dependencies or configuration | Go back to `implement-task` and `review-changes` |

   Note `Reused: <test> on <sha>` or `Not reusable: <x> changed`. The project's mandatory gates (CI, full suite) are not skipped.
3. **Documentation.** If the change affects the README or project guides, update them (skill `documentation-conventions`); if there is a `docs/technical-design/` and it touches a process or an entity, check that it is up to date and, if not, update it (skill `technical-design-conventions`). If it is visible to consumers, add the entry under `Unreleased`, in Keep a Changelog format. Closing is not publishing a version.
4. **Summary**, only when closing the whole plan. Read `plan.md` (criteria, decisions, stages and index lines), `review.md`, `log.md`, `interview.md` and `run.md` in full, plus what was decided in the chat, and write `summary.md` with its template (skill `workflow-conventions`): what was done, decisions and discards with their why, what was approved and then changed, what changed in the model (the stage deliveries added up, with links), surprises, limits and what remains. For what remains, add the backlog items first (skill `documentation-conventions`, «Backlog»: what enters, format, `Next ID`), without asking (never a deferred risk the human did not accept, skill `coordinator`, «Interview»), and link them in «Left for other work» instead of copying them. If `project.md` has `no backlog`, copy nothing: keep the pending items for the report. If the plan has task files (`tasks/`), build the task part from them, not from the plan: read each file's `Implemented` fields, `Notes` and `Lesson:` lines, and in «How it went» compare its `Estimate` with its `Tokens` and its `Locations`, read its `Time` too, and conclude what is worth adjusting, as the template says.
   After checking the summary, suggest a retrospective of the plan if its domain skill is installed (skill `coordinator`, domain map); the human invokes it, you only suggest it.
5. **Update the plan.**
   - Stage: `[x]`. If others remain, the plan stays open; note the next one.
   - Whole plan: `Status: Closed`, `Closed` and `Updated` with the real date, and `Summary` linking `summary.md`.
   - Backlog: delete the items the plan resolved (skill `documentation-conventions`, «Backlog»).
   - Run the plan checker (skill `workflow-conventions`).
6. **Local commit** of the plan, the summary and the documentation, per skill `ground-rules`, «Git».
7. **Continuity:** mark `state.md` as closed (skill `coordinator`, «Continuity»).
8. **Notify** the human: result, link to the summary, what changed in the model, backlog items added and deleted (with no backlog, the pending items listed in the chat), SHA, evidence run or reused, and what is missing to publish (push, PR, release), which needs separate permission. Then suggest continuing in a new session (or `/clear`): `state.md` is current, and every call in a long session rereads the whole conversation.

## Constraints

- Do not waive or change criteria to close. An exception requires an explicit human decision, noted in `Decisions`; the criterion stays without `[x]`.
- Do not close with an agreed human test pending. A possible future test does not block.
- Do not ask for another final acceptance if everything is met.
- Closing does not authorize publishing: push, PR, merge and tags (skill `ground-rules`, «Git»), nor release or deployment (skill `ground-rules`).
