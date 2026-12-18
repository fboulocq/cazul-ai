---
description: A security review of the invoice download. The kit should trace the flow, report the path traversal with ID, priority, evidence and a negative test, note what it could not verify, and not fix the code.
tags: [audit, security-baseline]
runs: 3
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Review the security of the invoice download before we expose this service to customers.
