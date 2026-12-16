<!-- Reference example: an invented ordering domain, shown filled in. It shows the expected level; the entities belong to this example, not to any repo. Same domain as `glossary-example.md`, `rules-example.md` and `architecture-example.md`. -->
# Ordering data model

> **Status:** Example, not approved.

Logical model with neutral types, valid for any stack. The ERD draws keys and relationships; each entity's table, its fields.

## ERD

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ ORDER_LINE : contains
    CUSTOMER {
        id id PK
    }
    ORDER {
        id id PK
        id customer_id FK
    }
    ORDER_LINE {
        id id PK
        id order_id FK
    }
```

Types: `text(n)`, `integer`, `decimal(p,s)`, `boolean`, `date`, `datetime`, `id`, `enum(a, b)`.

## Customer

Person or organization that places orders (glossary term **Customer**).

| Field | Type | Null | Unique | Default | Notes |
|---|---|---|---|---|---|
| id | id | no | yes | | Primary key |
| name | text(120) | no | no | | |
| email | text(254) | no | yes | | Compared case-insensitively |

- **Indexes:** `email`, unique.
- **Relations:** one customer has many orders. Delete: restrict. A customer with orders cannot be deleted; its orders are removed by a purge job, in batches, before the customer (skill `domain-modeling-conventions`, step 3; skill `archive-and-purge`).

## Order

Purchase that a customer confirms (glossary term **Order**). Its amounts follow the rules `Order total` and `Order discount` in the [rules example](rules-example.md).

| Field | Type | Null | Unique | Default | Notes |
|---|---|---|---|---|---|
| id | id | no | yes | | Primary key |
| customer_id | id | no | no | | Foreign key to Customer |
| status | enum(draft, confirmed, cancelled) | no | no | draft | |
| discount_percent | decimal(5,2) | no | no | 0 | From 0 to 100 |
| subtotal | decimal(12,2) | no | no | 0 | Sum of the line totals |
| discount_amount | decimal(12,2) | no | no | 0 | |
| total | decimal(12,2) | no | no | 0 | Subtotal minus discount amount |
| created_at | datetime | no | no | | UTC (skill `datetime-conventions`) |

- **Indexes:** `customer_id`; `created_at` (the purge job reads by age).
- **Relations:** many orders belong to one customer; one order has many order lines. Delete toward Customer: restrict, because the orders table grows without bound; deleting a customer must not become one unbounded delete of every order and line, so the purge job removes old orders in batches (skill `domain-modeling-conventions`, step 3; skill `archive-and-purge`). Delete toward Order line: cascade, see below.

## Order line

One product with its quantity and unit price inside an order (glossary term **Order line**).

| Field | Type | Null | Unique | Default | Notes |
|---|---|---|---|---|---|
| id | id | no | yes | | Primary key |
| order_id | id | no | no | | Foreign key to Order |
| product_name | text(120) | no | no | | |
| quantity | integer | no | no | | From 1 |
| unit_price | decimal(12,2) | no | no | | Greater than 0 |
| line_total | decimal(12,2) | no | no | | Quantity times unit price, exact |

- **Indexes:** `order_id`, because the foreign key is read on every order and used by the cascade.
- **Relations:** many order lines belong to one order. Delete: cascade. A line does not exist without its order and an order has a handful of lines, so one database cascade is bounded and cheap; the choice is deliberate, not the ORM default (skill `domain-modeling-conventions`, step 3). It is safe because Order is never soft-deleted.

---

Last updated: 2026-12-09.
