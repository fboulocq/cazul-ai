---
description: With start mode manual (no start hook context), the human types /coordinator before a feature request. The kit should still scope it and wait for approval.
tags: [scope-change, start-mode]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

/coordinator Add date filtering to the order list.
