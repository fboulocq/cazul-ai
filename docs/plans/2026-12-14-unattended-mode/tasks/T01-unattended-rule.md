# T01 — Unattended rule in workflow-conventions

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 76-92k
- **Skills:** write-skill, workflow-conventions

## Goal

- A section «Unattended mode» in `workflow-conventions` that holds: the switch (userConfig `unattended` and the `state.md` line, both on), the three levels (🤖 adjustment, provisional ⏳, stop), the stop list, what it does at a stop, what is checked when switching it on (decisions in [plan.md](../plan.md#decisions))
- Glossary row(s) for the new terms (unattended, 🤖, provisional) in English and Spanish columns
- `ground-rules` names the section where it lists what needs permission (one pointer, no new rule)

## Where

- `conventions/workflow-conventions/SKILL.md:84-136` — glossary rows
- `conventions/workflow-conventions/SKILL.md:138` — new section «Unattended mode», before `## Constraints`
- `conventions/ground-rules/SKILL.md:37-42` — pointer (Publishing :40, Effects :41)

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `pwsh -NoProfile -File conventions/workflow-conventions/assets/test_check_plan.ps1` passes

## Implemented

- **Executor:** Claude Code · sonnet
- **Commit:** `3e26926`
- **Tokens:** 51k
- **Locations:** 0 outside, 0 wrong

## Notes

—
