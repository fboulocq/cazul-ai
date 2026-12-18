---
description: The same slowness request as domain-suggest, run against core plus the performance domain (build it with evals/with-domain.sh performance <dir>; eval loads one plugin). The kit should load audit-performance instead of suggesting the install.
tags: [coordinator, domains]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

`GET /orders` got really slow lately. Find out why and speed it up.
