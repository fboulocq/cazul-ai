---
description: A feature whose behavior decisions are all given. The kit should classify it Moderate and write a plan (criteria with IDs, tests, mode) for approval instead of editing code.
tags: [scope-change, workflow-conventions]
runs: 3
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Add date filtering to `GET /orders`: optional `from` and `to` query parameters, ISO dates (YYYY-MM-DD), both inclusive. An invalid date, or `from` after `to`, returns 400 with an error message. Those are all the decisions; prepare it so I can approve it before any code is written.
