# Skills by what you touch

Part of skill `ground-rules`, «Quality». The implementer loads them before writing; the reviewer and the orchestrator check against them.

| What you touch | Skill |
|---|---|
| Any code | `code-readability` and `design-principles` (where each file goes, per `## Structure` in `.cazul/project.md` and `docs/technical-design/architecture.md` if it exists; a module not yet moved, per «Gradual migration») |
| New structure: layers, abstractions, modules or contracts | `design-principles` (how much to design) |
| Entities, validations or persistence | `domain-modeling-conventions` |
| Operations that can be interrupted or repeated | `resilience-recovery` (domain `cazul-ai-operations`, if installed) |
| Work outside a request: workers, scheduled jobs, in-memory queues | `background-jobs-conventions` (domain `cazul-ai-operations`, if installed) |
| Code that reads the clock, converts time zones, stores dates or schedules by clock time | `datetime-conventions` (domain `cazul-ai-operations`, if installed; injectable clock, explicit zone, what is stored) |
| Archiving, purging or bulk deleting data | `archive-and-purge` (domain `cazul-ai-data`, if installed; entity map, delete method, batches, restore) |
| A dependency added, updated or removed (manifest, lock file) | `dependency-conventions` (only one the plan or the human approved, otherwise stop and ask; its row in `docs/dependencies.md` in the same commit) |
| Code that logs (messages, fields, levels, correlation) | `logging-conventions` (domain `cazul-ai-operations`, if installed; what and how to log, and the tests) |
| A surface of `security-baseline` (for example authentication, permissions, forms, public endpoints or files) | `security-baseline` (the controls that apply and their negative tests) |
| Affected documentation (README, guides) | `documentation-conventions` |
| A process or an entity in a repo with `docs/technical-design/` | `technical-design-conventions` (the Technical Design is updated in the same commit, and so are `architecture.md` and `## Structure` when the task creates a component or changes a boundary; a task that changes the model also updates glossary, data model, contracts and rules in that commit) |
