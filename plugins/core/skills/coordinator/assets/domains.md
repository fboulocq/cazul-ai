# Domain plugins

Part of skill `coordinator`, steps 1 (stack) and 3 (topic). Domain skills live in separate plugins; core names them only here.

| Request or touch | Domain plugin | Skills |
|---|---|---|
| Slow flow, optimize, measure or compare performance | `cazul-ai-performance` | `audit-performance`, `benchmark-performance` |
| Security review, risk in a flow | `cazul-ai-security` | `audit-security` |
| Evaluate logs, observability work, retries and recovery, background jobs, clock and time zones (**first for any backend app**) | `cazul-ai-operations` | `audit-logging`, `logging-conventions`, `resilience-recovery`, `background-jobs-conventions`, `datetime-conventions` |
| Ready for production or what is missing, bug with unknown cause, coverage target, verify in the running app, CHANGELOG or version | `cazul-ai-quality` | `assess-application-maturity`, `diagnose-bug`, `improve-test-coverage`, `verify-running-app`, `changelog-conventions` |
| Archive or purge old data | `cazul-ai-data` | `archive-and-purge` |
| Turn a work process into skills, write or improve a skill, retrospective | `cazul-ai-automation` | `automate-process`, `write-skill`, `retrospective` |
| Stack: `*.csproj`, `*.sln` (.NET) | `cazul-ai-dotnet` | `dotnet-conventions`, `dotnet-testing-conventions` and the `dotnet-*` companion of each domain skill above |

A `Stack:` row is an optional stack plugin: the start hook reads its file patterns, plugin and first skill, and asks to offer it once when the project matches. Keep that shape; a new stack is one more row.

Install: `/plugin install <plugin>@cazul-ai`.

- Skill available in the session: load it.
- Not available: name the plugin and the command once, then wait for the human. Never install it.
- The human declines: continue with the core.
