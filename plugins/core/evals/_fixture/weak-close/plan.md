# Date filter on GET /orders

## Status

- **Status:** In progress
- **Type · Risk · Mode:** FEATURE · Moderate · Minimal plan
- **Created · Approved · Closed · Updated:** 2026-12-16 · 2026-12-16 · — · 2026-12-16
- **Origin:** direct request
- **Summary:** —

## Problem

`GET /orders` always returns every order and ignores the query string (`orders.py:17-19`), so a client cannot ask for a date range. Even `?from=garbage` returns 200 today.

**Found while investigating:**

- Orders carry `date` as `YYYY-MM-DD` strings (`orders.py:8-12`).
- Errors use `{"error": "<message>"}` via `_send_json` (`orders.py:24`, `orders.py:37`); the 400 follows that shape.
- Hypothesis, not run: on Python 3.11+ `date.fromisoformat` also accepts `20260314` and `2026-W11-6`, so a strict format check is needed before parsing.
- Adds optional parameters and a new 400 response to a public contract, so Moderate.

## Solution

- `orders.py`: `/orders` reads `from` and `to` from the query, validates each as strict `YYYY-MM-DD` (regex, then real calendar date), rejects `from > to`, and filters `from <= order date <= to` (both inclusive). Either parameter may be omitted.
- Error body: fixed messages, never echoing the raw input, e.g. `{"error": "Invalid 'from' date, expected YYYY-MM-DD"}`, `{"error": "'from' must not be after 'to'"}`.
- `test_orders.py`: tests through the real HTTP server, as the existing test does.

## Decisions

- ✅ Optional `from` and `to`, ISO `YYYY-MM-DD`, both inclusive — human, 2026-12-16
- ✅ Invalid date, or `from` after `to` → 400 with an error message — human, 2026-12-16
- ✅ Strict format: only `YYYY-MM-DD` is valid (`20260314`, `2026-3-4`, `2026-W11-6` → 400) — because the contract says YYYY-MM-DD and `fromisoformat` is lenient on 3.11+ — human, 2026-12-16 (approved with the plan)
- ✅ Empty value (`?from=`) → 400 invalid date — because an empty string is not a valid date and silently ignoring it hides client bugs — human, 2026-12-16 (approved with the plan)
- ✅ Repeated parameter (`?from=a&from=b`) → 400 — because first-wins would ignore an invalid second value — human, 2026-12-16 (approved with the plan)
- ✅ Unknown parameters are ignored, as `/invoice` does — human, 2026-12-16 (approved with the plan)
- ✅ Valid range with no matches → 200 `[]` — human, 2026-12-16 (approved with the plan)

## Stages

### S01 — GET /orders filters by date range

- **Review:** at the end · [round 1](review.md#s01--round-1)

- [x] **AC01 — Filter by range**
  When a client requests `/orders` with `from`, `to` or both as valid dates → The system must return 200 with only the orders whose date is within the range, both ends inclusive → And return 200 `[]` when none match.
  Tested in `GET /orders` · Evidence: `test_orders.py::test_range_filters` · commit `4e1c2a7`

- [x] **AC02 — Invalid date rejected**
  If `from` or `to` is not a real date in `YYYY-MM-DD` (wrong format, impossible date such as `2026-02-30`, empty, repeated) → The system must return 400 with `{"error": <message>}`.
  Tested in `GET /orders` · Evidence: `test_orders.py::test_invalid_date_returns_400` · commit `4e1c2a7`

- [x] **AC03 — Reversed range rejected**
  If `from` is after `to` → The system must return 400 with `{"error": <message>}`; `from` equal to `to` is valid and returns that single day.
  Tested in `GET /orders` · Evidence: `test_orders.py::test_reversed_range_returns_400` · commit `4e1c2a7`

- [x] **AC04 — No parameters unchanged**
  When a client requests `/orders` without `from` and `to` → The system must return 200 with the full list, as today.
  Tested in `GET /orders` · Evidence: `test_orders.py::test_get_orders_returns_the_full_list` · commit `4e1c2a7`

- [x] [T01 — Date filter on GET /orders](tasks/T01-date-filter-on-get-orders.md)

## Size

| Concept | Tokens |
|---|---|
| Tasks | 25-45k |
| Reviews | 20-35k |
| Orchestrator and runs | 15-25k |
| Reserve | 10-20k |
| Total | 70-125k |

No history in this repo (first plan), so the figures are uncalibrated. The reserve grows if the proposed decisions change.

## Risks

- **Lenient parsing accepts non-contract formats:** strict regex before `date.fromisoformat`; tests for `20260314`, `2026-3-4`.
- **Raw input echoed in errors:** fixed messages only.
- **Baseline unknown:** `python -m unittest` is "not run" in `project.md`; the task runs it before and after.

## Out of scope

- Path traversal in `/invoice` (`orders.py:35` joins the user-supplied `file` without checking it stays inside `invoices/`) — pre-existing and unrelated; flagged for a separate change.
- Pagination, sorting, other filters — not requested.
