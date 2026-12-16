<!-- Reference example: an invented ordering domain, shown filled in. It shows the expected level; the components belong to this example, not to any repo. Same domain as `glossary-example.md`, `data-model-example.md` and `rules-example.md`. -->
# Ordering architecture

> **Status:** Example, not approved.

Describes the architecture the project has and the one it aims at. The accepted decision and its alternatives are in the ADR, not here. It is the source of the `What | Where` map; `## Structure` of `.cazul/project.md` summarizes it in up to six rows.

## Components

| Component | Responsibility | Talks to |
|---|---|---|
| Orders API | Receives and validates orders, applies the order rules, stores them | Web client (HTTP), database, Invoicing worker (queue) |
| Web client | Order entry and order history screens | Orders API (HTTP) |
| Invoicing worker | Issues the invoice of each confirmed order | Orders API data (database), queue |

## Layout

- **Repository:** one monorepo. The client and the API change together on each new field, and one pull request must show both sides.
- **Projects:** the API is split into a domain project (entities and rules), an application project (use cases) and an infrastructure project (database and queue); the client and the worker are one project each.

## Style per component

| Component | Style | Official source | Version |
|---|---|---|---|
| Orders API | Clean architecture | [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html), read on 2026-12-10 | Web framework 4.2, from the lock file |
| Web client | Frontend feature folders | `https://docs.example.com/client/4.1/project-structure` (invented), read on 2026-12-10 | Client framework 4.1, from the lock file |
| Invoicing worker | Simple service with use cases | `https://docs.example.com/queue/2.3/consumers` (invented), read on 2026-12-10 | Queue library 2.3, from the lock file |

## Dependency direction

```mermaid
flowchart TD
    Infrastructure --> Application
    Application --> Domain
```

- Infrastructure depends on application, and application on domain; domain depends on nothing.
- The web client reaches the API only through its HTTP contract.

## Map

| What | Where |
|---|---|
| Order rules and entities | `src/api/domain` |
| Use cases | `src/api/application` |
| Database and queue access | `src/api/infrastructure` |
| Screens by feature | `src/web/features/<feature>` |
| Invoice issuing | `src/worker` |

## Current state and migration

- **Current:** the API keeps rules, queries and HTTP handling inside one folder of controllers, with the order total computed in two of them.
- **Target:** the layout above.

| Module | Current | Target | Status |
|---|---|---|---|
| Order total | `src/api/controllers/orders` | `src/api/domain` | In progress |
| Order storage | `src/api/controllers/orders` | `src/api/infrastructure` | Pending |
| Customers | `src/api/controllers/customers` | `src/api/application` and `src/api/domain` | Pending |

New code goes to the target; each existing module moves in its own task that only moves files (skill `design-principles`).

---

Owner: pending. Last updated: 2026-12-10.
