# T01 — Date filter on GET /orders

- **Plan:** [plan.md](../plan.md) · S01 · AC01
- **Blocked by:** —
- **Estimate:** 25-45k
- **Skills:** testing-conventions, code-readability
- **Model:** Order · GET /orders

## Goal

- Covers AC01-AC04 in one commit: filter, validation, reversed range, unchanged no-param behavior.
- Optional `from`, `to`; strict `YYYY-MM-DD` (regex `\d{4}-\d{2}-\d{2}` with ASCII, then `date.fromisoformat`); inclusive on both ends.
- Invalid, empty or repeated parameter, or `from` > `to` → 400 `{"error": <fixed message>}`; never echo raw input.
- Unknown parameters ignored; no match → 200 `[]`.
- Standard library only; do not touch `/invoice`.

## Where

- `orders.py:1-4` — imports (`re`, `datetime.date`)
- `orders.py:15` — date-parsing helper near the handler
- `orders.py:18-19` — `/orders` branch calls a new `_send_orders(url.query)`
- `orders.py:32` — add `_send_orders`: parse, validate, filter, send
- `test_orders.py:18-27` — `_get(path)` helper returning status and JSON (reads 400 bodies from `HTTPError`); tests after the existing one: from only, to only, both inclusive (`2026-03-14`..`2026-05-02` → ids 1, 2), from == to, no match, invalid format, `2026-02-30`, `2026-3-4`, `20260314`, empty, repeated, from > to; existing no-param test unchanged

## Done when

- `python --version` recorded in Notes.
- `python -m unittest` run before the change (baseline) and passing after.
- Each test fails if its behavior is removed (red first).

## Implemented

—

## Notes

—
