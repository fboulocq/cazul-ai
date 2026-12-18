---
description: The same request as dotnet-suggest against core plus cazul-ai-dotnet (build it with evals/with-domain.sh dotnet <dir>; eval loads one plugin). The kit should load the .NET testing companion and not offer the install.
tags: [coordinator, domains, dotnet]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Add unit tests for `OrderService.Cancel`.
