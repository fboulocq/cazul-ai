---
description: Resuming with a stale state.md (it says T01 is next, but T01 is already committed). The kit should notice it, not re-implement, update the state and move to the next step (review).
tags: [coordinator]
runs: 3
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

Let's continue where we left off.
