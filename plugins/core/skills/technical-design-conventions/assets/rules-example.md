<!-- Reference example: an invented ordering domain, shown filled in. It shows the expected level; the rules belong to this example, not to any repo. Same domain as `glossary-example.md`, `data-model-example.md` and `architecture-example.md`. -->
# Ordering rules and calculations

> **Status:** Example, not approved.

Calculations and rules where a wrong result costs money, time, access or data. Each section is named in the domain's words; a task's `Model` line cites that name.

## Order discount

Decides how much is taken off an **Order** for its percentage discount.

- **Formula:** `discount_amount = round(subtotal * discount_percent / 100)`, where `subtotal` is the sum of the order's line totals and `discount_percent` goes from 0 to 100.
- **Rounding:** half up (0.005 goes to 0.01), to 2 decimals, once, on `discount_amount`. Nothing else is rounded: the multiplication is exact.
- **Data:** `subtotal` and `discount_percent` of the order; a missing `discount_percent` counts as 0.
- **Related:** the stored fields are in the [data model example](data-model-example.md).

| Example | Input | Result | Approved |
|---|---|---|---|
| Rounds up | subtotal 64.97, 10% | 6.497 gives 6.50 | Example, not approved |
| Exact half | subtotal 10.50, 5% | 0.525 gives 0.53 | Example, not approved |
| Rounds down | subtotal 10.04, 10% | 1.004 gives 1.00 | Example, not approved |
| Fractional percent | subtotal 33.33, 12.50% | 4.16625 gives 4.17 | Example, not approved |
| No discount | subtotal 25.00, 0% | 0.00 | Example, not approved |

## Order total

Decides what the **Customer** pays for an **Order**.

- **Formula:** `line_total = quantity * unit_price`; `subtotal` is the sum of the line totals; `total = subtotal - discount_amount`, with `discount_amount` from the rule `Order discount`.
- **Rounding:** none of its own. Line totals and subtotal are exact at 2 decimals because the unit price has 2 decimals and the quantity is an integer; the only rounding is the one in `Order discount`, never per line.
- **Data:** the order lines; an order without lines has no total and cannot be confirmed.
- **Related:** none.

| Example | Input | Result | Approved |
|---|---|---|---|
| Two lines with discount | 3 x 19.99 and 1 x 5.00, 10% | lines 59.97 and 5.00, subtotal 64.97, discount 6.50, total 58.47 | Example, not approved |
| Exact half | 1 x 10.50, 5% | subtotal 10.50, discount 0.53, total 9.97 | Example, not approved |
| Discount rounded to the cent | 3 x 11.11, 12.50% | subtotal 33.33, discount 4.17, total 29.16 | Example, not approved |
| Full discount | 1 x 40.00, 100% | subtotal 40.00, discount 40.00, total 0.00 | Example, not approved |

---

Last updated: 2026-12-09.
