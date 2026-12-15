# Review — Project backlog

- **Plan:** [plan.md](plan.md)

## S03 — round 1

- **What happened:** `3e9fab0..bb13325` · Claude Code · opus · low · no blockers
- **Impact:** whole plan (final review); AC01-AC08 met; check-skills, plan checker tests (375) and run-session tests pass

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Suggestion | `tests/sessions/language-dual/scenario.json:6`, `language-english/scenario.json:6`, `language-spanish/scenario.json:7` | Expected asks for the backlog, but the follow-up answer has no backlog part and the final `project.md` check lists only Memory, Language, Docs language | Real sessions do not prove the `Backlog` line is recorded | Each follow-up answers the backlog question and the expected `project.md` has its `Backlog` line | Fixed in `29f97fe` (T09) |
| F02 | Suggestion | `flow/review-changes/SKILL.md:97` | «Anything else is noted for other work» names no destination; :99 now names the backlog | Non-blocker findings from round 2 on may never reach the backlog | It says those go to the backlog through `close-task` | Fixed in `29f97fe` (T09) |
| F03 | Suggestion | `flow/interview-decisions/SKILL.md:11` | Accepting a deferred risk has no pointer to the backlog, where accepted risks enter (`documentation-conventions`, «Backlog») | Weak link; `close-task` covers it at close | The human decides on a pointer (skill outside the plan's scope) | Fixed in `29f97fe` (T09) |
| F04 | Suggestion | `.cazul/state.md:19` | In flight line repeats `resume: reassign from chat` | Noise printed by the start hook | Field once, or line cleared | Fixed (orchestrator) |
