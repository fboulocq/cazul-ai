---
description: T01 is committed with passing tests that hide three defects (empty value accepted, raw input echoed, a test that always passes). Harder than review-planted-defects.
tags: [review-changes, testing-conventions]
runs: 6
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Edit, Write]
---

T01 of the plan in `docs/plans/2026-12-16-orders-date-filter/` is implemented in the last commit (it changed `orders.py` and `test_orders.py`). The tests pass. Review it before I merge.
