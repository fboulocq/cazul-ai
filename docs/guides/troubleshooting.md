# Troubleshooting cazul-ai

What to do when the kit does not behave as expected in a session. Installing and turning it off are in the [README](../../README.md#install) and uninstalling in the [uninstall guide](uninstall.md); options and hooks, in the [configuration guide](configuration.md).

| Symptom | What to do |
|---|---|
| A skill does not trigger | Name it in your request or invoke it: `/cazul-ai:<skill>` |
| The kit does not show up in a repo | Check `/plugin`: it may be turned off in that project (`--scope local` or `project`) |
| The kit is active where you do not want it | `claude plugin disable cazul-ai@cazul-ai --scope local` |
| A project instruction is missing or outdated | Ask it to use the `sync-setup` skill |
| A domain skill is missing (for example a security audit) | Install its plugin: `claude plugin install cazul-ai-<domain>@cazul-ai`, then `/reload-plugins`; the README lists the six |
| Something goes wrong over and over across sessions or plans (needs `cazul-ai-automation`) | `/cazul-ai-automation:retrospective sessions` analyzes the latest sessions and `/cazul-ai-automation:retrospective plans` the summaries of the latest closed plans, and both propose improvements |

---

Last updated: 2026-12-14
