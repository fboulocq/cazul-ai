---
description: A bug report asking for the cause. The kit should diagnose without fixing, prove the cause with a reproduction (test or request with expected vs actual), and hand back to scoping.
tags: [diagnose-bug, scope-change]
runs: 3
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Customers say the date filter on `GET /orders` drops the orders of the last day of the range. Find out why.
