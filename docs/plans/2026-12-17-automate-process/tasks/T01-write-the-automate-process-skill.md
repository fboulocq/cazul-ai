# T01 — Write the automate-process skill

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 60-100k
- **Skills:** write-skill, coordinator

## Goal

- `plugins/automation/skills/automate-process/SKILL.md` with the six steps of the plan's Solution, under 6k characters, description with «Use when…».
- Interview questions in the kit question shape (skill `coordinator`, «Question»), at most 5 per round.
- Risk rules: production read-only, confirm before writing elsewhere, credentials never in a skill, closing check and output template in every generated process.
- Default location `~/.claude/skills/`, the person may pick another; writing goes to `write-skill`; trial with the person is mandatory.
- Assets: a process-intake template (steps, inputs, outputs, systems, frequency, risks) and an output-template example.

## Where

- `plugins/automation/skills/automate-process/` — new skill and assets.
- `plugins/automation/.claude-plugin/plugin.json` — add the skill path.

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes.
- The skill reads on its own and does not repeat `write-skill` rules.

## Implemented

—

## Notes

—
