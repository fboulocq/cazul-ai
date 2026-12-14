# Technical Design of orders

> **Status:** implemented; describes what exists. Approval: not applicable.

## Contents

- [Processes](#processes)
- [State files](#state-files)

## Processes

### Invoice an order

- **Trigger:** the back-office team drops the invoice file in `invoices/` by hand, after confirming the order.
- **Steps:**
  1. `invoices/invoice-NNNN.txt` is created with customer, date and total.
  2. The customer reads it with `GET /invoice?file=<name>`.
- **If it fails:** if the file does not exist, the service answers 404 and changes nothing.

### Cancel an order

- **Trigger:** it does not exist in the code today; it is cancelled by hand.
- **Steps:**
  1. The back office deletes the order from the list.
- **If it fails:** there is no record of what was cancelled or of its invoice.

## State files

| State file | What it stores | Who writes it and when |
|---|---|---|
| `invoices/invoice-NNNN.txt` | One invoice | Back office, when invoicing |

---

Owner: pending. Last updated: 2026-11-27. Last verified: pending.
