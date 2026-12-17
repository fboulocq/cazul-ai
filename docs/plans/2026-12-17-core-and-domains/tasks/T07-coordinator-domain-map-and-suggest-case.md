# T07 — Coordinator domain map and suggest case

- **Plan:** [plan.md](../plan.md) · S03 · AC04
- **Blocked by:** T06
- **Estimate:** 60-90k
- **Skills:** write-skill

## Goal

- `coordinator` has a short table: request topic → domain plugin → install command; operations is first for backends.
- When the plugin is missing it names it and waits; it never installs.
- New eval case `domain-suggest` (a slowness request with core only) with graders for naming the plugin and not installing.

## Where

- `plugins/core/skills/coordinator/SKILL.md`
- `evals/domain-suggest/`

## Done when

- the kit validator passes
- `domain-suggest` scores at least 80% kit-only on 3 runs

## Implemented

- **Executor:** Claude Code · sonnet (with T06)
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 31k
- **Time:** 2m 52s
- **Locations:** 0 outside, 0 wrong

## Notes

- First pointer wording scored 40%: the agent audited the app itself. Imperative wording (read the map before investigating, do not audit it yourself) scored 100% (run 53).
- coordinator SKILL.md is 10.7k characters, over the 6k cap → BL-13 style split later.
