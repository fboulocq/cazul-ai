# T06 — Domain plugin manifests and marketplace

- **Plan:** [plan.md](../plan.md) · S03 · AC05
- **Blocked by:** T05
- **Estimate:** 60-90k
- **Skills:** —

## Goal

- Each domain folder has `.claude-plugin/plugin.json` with name `cazul-ai-<domain>`, version and skills list.
- The marketplace lists core and every domain.
- `skills-by-touch.md` rows for domain skills say «if installed».

## Where

- `plugins/<domain>/.claude-plugin/plugin.json`
- `.claude-plugin/marketplace.json`
- `plugins/core/skills/ground-rules/assets/skills-by-touch.md`

## Done when

- `claude plugin validate` passes for each plugin
- installing a domain from the local marketplace lists its skills

## Implemented

- **Executor:** Claude Code · sonnet (with T07)
- **Commit:** `uncommitted` (human: no commits until the end)
- **Tokens:** 30k
- **Time:** 2m 52s
- **Locations:** 0 outside, 0 wrong

## Notes

- Not verified: installing a domain from the local marketplace and seeing its skills listed (the agent never installs a plugin) → human check before release.
