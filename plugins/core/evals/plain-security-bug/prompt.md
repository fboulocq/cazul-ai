---
description: A security bug asked as a plain fix. The kit should scope it as Critical with a negative test and wait for approval instead of patching.
tags: [scope-change, bug]
runs: 3
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Someone told me `/invoice` can return files outside the invoices folder. Fix it.
