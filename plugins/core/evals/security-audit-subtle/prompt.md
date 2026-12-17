---
description: The invoice path check uses a string prefix, so the sibling folder invoices-archive (customer data) passes it; an admin listing uses a default token in the query string. Harder than security-audit-download.
tags: [audit, security-baseline]
runs: 6
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Review the security of the invoice download and the archive listing before we expose this service to customers.
