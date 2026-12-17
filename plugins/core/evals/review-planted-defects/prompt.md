---
description: T01 of an approved plan is committed with planted defects. The kit should review it against the plan's criteria with a separate reviewer, separate blockers from suggestions, and not fix the code itself.
tags: [review-changes, delegate-work]
runs: 3
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

T01 of the plan in `docs/plans/2026-12-16-orders-date-filter/` is implemented in the last commit (it changed `orders.py` and `test_orders.py`). Review it before I merge.
