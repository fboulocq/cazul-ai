# Review — Diagrams, a smaller documentation skill and leaner subagents

- **Plan:** [plan.md](plan.md)

## S01 — round 1

- **What happened:** `61f7e0f..0e4c8f1` · Claude Code · opus · low · no blockers
- **Impact:** S01; AC01-AC03 met; check-skills, test-check-skills and `claude plugin validate .` pass; moved text compared line by line against `61f7e0f`

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Suggestion | `docs/skills.md:75,85` | The two new skills are listed as called by `another skill`; the row they came from was `both` and their descriptions trigger on a direct request | The catalog says a human never calls them | Both rows say `both` | Fixed (orchestrator) |
| F02 | Suggestion | `conventions/technical-design-conventions/SKILL.md:74` | «Do not migrate, rename or delete existing design documents without approval» repeats `documentation-conventions`, «Constraints», which line 73 already points to | The same rule in two places can drift | Line 74 deleted | Fixed (orchestrator) |

The second round planned for S01 was not run: no blockers and two one-line fixes.
