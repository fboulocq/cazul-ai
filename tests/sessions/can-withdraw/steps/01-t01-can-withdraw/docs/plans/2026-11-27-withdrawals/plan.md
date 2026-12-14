# Allow withdrawing up to the full balance

## Status

- **Status:** Pending review
- **Type:** FEATURE
- **Risk:** Critical
- **Mode:** Minimal plan
- **Orchestrator:** Claude Code · sonnet · medium
- **Created:** 2026-11-27
- **Approved:** 2026-11-27 — chat with the human
- **Closed:** —
- **Updated:** 2026-11-27
- **Origin:** direct request

## Problem

We need to know whether a withdrawal can be made. A mistake at the limit lets someone withdraw too much or blocks withdrawing the full balance, and it touches money.

## Acceptance criteria

- [x] **AC01 — Withdrawal within the balance**
  - **When:** `can_withdraw(balance, amount)` is asked with an amount greater than zero and less than or equal to the balance, the full balance included
  - **The system must:** return `True`
  - **And:** return `False` if the amount is zero or negative, or greater than the balance
  - **Tested in:** `can_withdraw` in `withdrawals.py`, with `python -m unittest`
  - **Evidence:** `python -m unittest` (3 tests) · T01 commit (`git log` gives the SHA)

## Stages

- [ ] **S01 — Available withdrawal check**
  - **Covers:** AC01
  - **Review:** pending
  - [x] **T01 — `can_withdraw` with its tests**
    - **Covers:** AC01
    - **Estimate:** 20-30k · `withdrawals.py` and `test_withdrawals.py`
    - **Implemented:** Claude Code · sonnet · medium · T01 commit
