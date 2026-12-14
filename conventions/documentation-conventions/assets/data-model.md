````markdown
<!-- Structure in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). -->
# <Project> data model

> **Status:** <proposed / approved / implemented>. Approval: <real source and date>.

Logical model with neutral types, valid for any stack. Keys and relationships are drawn in the [ERD](index.md#erd).

Types: `text(n)`, `integer`, `decimal(p,s)`, `boolean`, `date`, `datetime`, `id`, `enum(a, b)`.

## <Entity>

<What it is, in one sentence, with the glossary term.>

| Field | Type | Null | Unique | Default | Notes |
|---|---|---|---|---|---|
| id | id | no | yes | | Primary key |
| name | text(120) | no | no | | |
| total | decimal(12,2) | no | no | 0 | |
| customer_id | id | no | no | | Foreign key to Customer |

- **Indexes:** <fields, and whether unique>.
- **Relations:** <cardinality and the delete rule of each relationship: cascade, restrict or other, as the human decided it (skill `domain-modeling-conventions`, step 3)>.

---

Last updated: <real edit date>.
````
