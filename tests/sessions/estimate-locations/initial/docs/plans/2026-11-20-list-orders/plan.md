# List orders with pagination

## Status

- **Status:** Closed
- **Type:** FEATURE
- **Risk:** Moderate
- **Mode:** Minimal plan
- **Orchestrator:** Claude · opus · medium
- **Created:** 2026-11-20
- **Approved:** 2026-11-20 — chat («approved»)
- **Closed:** 2026-11-20
- **Updated:** 2026-11-20
- **Origin:** direct request
- **Summary:** [summary.md](summary.md)

## Problem

`GET /orders` returns every order at once and the response grows without limit.

## Acceptance criteria

- [x] **AC01 — Page of orders**
  - **When:** `GET /orders` is called with `page` and `per_page`
  - **The system must:** return only the orders of that page
  - **Tested in:** `GET /orders`
  - **Evidence:** `test_orders.py::test_list_paginated` · commit `a1b2c3d`

## Stages

- [x] **S01 — Paginated list**
  - **Covers:** AC01
  - **Review:** round 1 · `a1b2c3d` · no blockers · Claude · sonnet · medium
  - [x] **T01 — Page parameters in `GET /orders`**
    - **Covers:** AC01
    - **Estimate:** 40-60k · `orders.py`:30 reads `page` and `per_page` and slices the list
    - **Implemented:** Claude · sonnet · medium · `a1b2c3d` · 1 h · 95k · locations: 0 outside, 0 wrong
