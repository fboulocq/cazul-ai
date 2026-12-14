---
name: domain-modeling-conventions
description: Place business rules and invariants in the owning model and keep model, validation and persistence consistent. Use when creating or reviewing entities, validations or data mappings.
---

# Domain modeling conventions

Express the business with the least complexity that protects its rules.

## Steps

1. **Identify what each object is.** Read the affected model, its validators, mappings and tests, and compare it with similar entities in the repo:

   | Object | How to model it |
   |---|---|
   | Entity with rules | Behavior and invariants in the entity |
   | Value object | Immutable, compared by value; only if the repo already uses them or the rule asks for it |
   | DTO, message, projection | Data only |
   | CRUD without rules | Simple; add behavior when a real rule appears |

2. **Place each rule:**

   | Rule | Where |
   |---|---|
   | About a single entity (states, quantities, retries) | Entity methods with business intent |
   | Across entities or with external data | Domain service |
   | Data access, transactions, effects | Use case: orchestrates and delegates to the model |

3. **Protect the invariants.**
   - Validate before mutating: a rejection leaves no partial changes.
   - Restrict setters and collections if they let a rule be skipped. Exposing a mutable list as read-only doesn't protect it.
   - Constructor, factory or private setters, depending on what the repo uses and what its persistence allows.
   - Time comes from the injected clock (skill `datetime-conventions`); external data is received or injected, following the existing pattern.
   - **Delete behavior of each relationship:** the human decides it (skill `interview-decisions`) and the plan records it; never leave the ORM or engine default.
     - Recommended: a database cascade only for small, bounded children that do not exist without the parent (the lines of a document). On tables that grow, restrict the delete and let an explicit batched job do it (skill `archive-and-purge`). Never a database cascade together with soft delete.
     - Why: deleting one parent becomes an unbounded delete of all its descendants in one statement and transaction (locks, log, no batches), and a parent deleted by mistake takes the tree.
     - If the human still chooses cascade, apply it with the risks written in the decision and the engine or framework guidance: index on the foreign key, no cycles or multiple cascade paths, the behavior declared on each relationship.
     - In a small project or on tables that do not grow it barely matters, but it is still decided.
4. **Define each restriction once.** A domain length or range is a named constant in the owning model (`SkuMaxLength`). The model enforces it on create and on change; the input validator and the mapping reuse it. If an outer layer has its own limit (transport, security), that is another restriction with its own owner.
5. **Decide each new or changed persisted text:**
   - Bounded or variable size? Look it up in the contract, the rules and equivalent fields. The maximum seen in the data is not the allowed one.
   - If it can't be demonstrated, ask only about that difference; don't invent a length or choose «unlimited» to avoid investigating.
   - Unlimited is valid for documents or payloads, with the reason written down.
   - Characters, code units and bytes are not the same; check which one the language and the database count.
6. **Check each layer separately:**

   | Layer | Protects | Test |
   |---|---|---|
   | Model | Invariants from any entry point | Creation, allowed and rejected transitions, and that a failure keeps the state |
   | Input | Useful errors for the caller | Limit and excess |
   | Persistence | The storage | Mapping or schema, with the real database if the criterion depends on it |

   A mapping doesn't validate by itself, and neither does a constant.
7. **Deliver** in the plan or the chat: rules protected, where each restriction lives, who reuses it and what is still pending.

## Tools

- Official documentation of the real ORM and database, for the installed version. Don't assume another ORM behaves the same.
- Stack-specific rules: the stack's conventions skill, if the project has one (`## Skills` in `project.md`).

## Constraints

- Don't impose DDD, aggregates, repositories, events or `Result` by routine.
- Don't refactor legacy outside the scope: note the gap if it affects the task.
- Don't truncate, normalize or reject data by silently changing the contract.
- Already generated migrations keep their literals; don't replace them with current constants.
- Before shrinking a column, check the existing data. Don't run migrations on a real environment without permission.
- In a review, flag concrete consequences, not your preferred architecture.
