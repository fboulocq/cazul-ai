<!-- Reference example: an invented ordering domain, shown filled in. It shows the expected level; the terms belong to this example, not to any repo. Same domain as `data-model-example.md`, `rules-example.md` and `architecture-example.md`. -->
# Domain glossary

> **Status:** Example, not approved.

Vocabulary of an ordering system: customers place orders made of lines. Read by developers and by whoever reviews the code.

| Term | What it is | In code | Avoid |
|---|---|---|---|
| **Order** | Purchase that a customer confirms and that is prepared as a unit. It has one or more order lines and a total. | `Order` | purchase, transaction |
| **Order line** | One product, with its quantity and unit price, inside an order. It does not exist outside its order. | `OrderLine` | item, detail, row |
| **Customer** | Person or organization that places orders. | `Customer` | user, account, buyer |

---

Last updated: 2026-12-09
