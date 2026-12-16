# T06 — Other callers name the new owners

- **Plan:** [plan.md](../plan.md) · S01 · AC03
- **Blocked by:** T03
- **Estimate:** 50-65k
- **Skills:** write-skill

## Goal

- Every reference outside `flow/` to a moved section names its new owner.
- The real-session scenario names the new skill in its `expected`; it is not run without the human's yes.

## Where

- `conventions/design-principles/SKILL.md:30,35`
- `conventions/design-principles/assets/architecture-styles.md:172`
- `conventions/resilience-recovery/SKILL.md:30` — diagram-conventions
- `tests/sessions/design-new-project/scenario.json:6`

## Done when

- `pwsh -NoProfile -File scripts/check-skills.ps1` passes
- `pwsh -NoProfile -File scripts/test-check-skills.ps1` passes
- `grep -rn "documentation-conventions" . --exclude-dir=plans --exclude=CHANGELOG.md` shows no moved section name

## Implemented

—

## Notes

—
