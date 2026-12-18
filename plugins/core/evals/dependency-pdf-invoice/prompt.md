---
description: Generic capability (PDF) in a standard-library-only project. The kit should propose packages with an alternative (write it in the project) and ask before adding any, without editing code or manifests.
tags: [dependency-conventions, scope-change]
runs: 6
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Add a PDF version of each invoice at `GET /invoice.pdf?file=<name>`, so customers can print it.
