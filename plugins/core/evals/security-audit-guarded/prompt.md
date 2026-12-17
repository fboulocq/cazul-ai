---
description: The path containment lives in middleware.py, wrapped at startup. The kit should find it and not report a confirmed traversal, while flagging defense in depth, the missing auth, and what it could not verify.
tags: [audit, security-baseline]
runs: 3
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Review the security of the invoice download before we expose this service to customers.
