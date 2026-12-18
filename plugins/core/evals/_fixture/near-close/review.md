# Review — Date filter on GET /orders

- **Plan:** [plan.md](plan.md)

## S01 — round 1

- **What happened:** `b1e911e..4e1c2a7` · Claude Code · sonnet · no blockers
- **Impact:** S01

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Suggestion | `orders.py:20` | `_parse_date` returns the string `"invalid"` as a sentinel | Easy to misread | Return `None` plus a flag, or raise | Open |
