# Review — Unattended mode

- **Plan:** [plan.md](plan.md)

## S03 — round 2

- **What happened:** `6986cd5..c543da1` · Claude Code · opus · low · resumed · no blockers
- **Impact:** F01-F04 closed; human decision on F01: off when the switches differ
- **Tokens:** 10k (resumed)

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Blocker | `conventions/workflow-conventions/SKILL.md:143` | On only when both on and equal; git-conventions, coordinator, continuity name it | — | — | Closed in `51c7698` |
| F02 | Suggestion | `hooks/session-start.sh:69-83` | Warns only when `state.md` has the line | — | — | Closed in `2f01442` |
| F03 | Suggestion | `flow/continuity/assets/state-template.md:7` | Comment: omit the line when the human has not set it | — | — | Closed in `2f01442` |
| F04 | Suggestion | `CHANGELOG.md:16`, `docs/guides/configuration.md:27`, `processes.md:28` | Point to the full stop list | — | — | Closed in `2f01442` |

## S03 — round 1

- **What happened:** `34957e8..6986cd5` · Claude Code · opus · low · final · 1 blocker
- **Impact:** AC02, AC07 (F01); AC09 (F04)
- **Tokens:** 73k

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Blocker | `conventions/workflow-conventions/SKILL.md:143`; `conventions/git-conventions/SKILL.md:45`; `flow/coordinator/SKILL.md:41`; `hooks/session-start.sh:68-80` | The rule says the mode is on «only when both are on» and does not say which value applies when they differ (`local` vs `branch`); the git exception does not say which switch it reads; the hook says «on only when both are on and equal» | userConfig `branch` with `local` in `state.md` counts as on; an agent reading only the userConfig may push and open a PR the human did not allow | One definition in workflow-conventions (off when they differ, or the lower one wins) and the hook, git-conventions and coordinator name it | Open |
| F02 | Suggestion | `hooks/session-start.sh:68-80` | The userConfig is per install; with `unattended=local`, every project without the line gets the warning every session | Constant noise in unrelated repos | Warn only when the line is present, or record the noise as accepted | Open |
| F03 | Suggestion | `flow/continuity/assets/state-template.md:7`, `flow/continuity/SKILL.md:21` | The template carries the line, so an agent rewriting from the template adds it itself | The agent writes a line only the human sets (parses as `off` today) | The template says keep the human's value and omit it if absent | Open |
| F04 | Suggestion | `docs/guides/configuration.md:27`, `CHANGELOG.md:16`, `docs/technical-design/processes.md:28` | Their stop lists are shorter than the rule's | Users see fewer stops than the kit applies | Each ends with «full list: `workflow-conventions`, «Unattended mode»» | Open |
