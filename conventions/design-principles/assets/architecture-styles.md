# Architecture styles

Vocabulary to recognize a project's style, compare options and name them (skill `start-project`), and to write the `## Structure` map of `.cazul/project.md`. It is not the source: once the stack is detected, consult its official documentation for the real version first (skill `coordinator`, «Tools»), and use these styles to compare and name what you find. Folder names are examples: what the repo already uses rules.

Rules common to all:

- Inside each domain, one folder per operation (`create/`, `archive/`, `restore/`), with its ports in `interfaces/`. Settings and validators shared by the domain go in `settings/` and `validators/`. Nothing loose at the domain root.
- Tests mirror the path of what they test.
- The namespace or module follows the folder.
- Casing and spelling of names follow the language and the repo.

## Choose

Pick one style per component (backend, frontend, worker) and the [layout](#layout) of the repo.

Backend:

| Style | Fits when | Costs |
|---|---|---|
| [Simple service with use cases](#simple-service-with-use-cases) | A small or medium service, one team, few integrations | As it grows, logic spreads across per-layer folders |
| [Hexagonal](#hexagonal-ports-and-adapters) | Several integrations (database, queues, HTTP) tested or changed separately | A project or module per adapter; more wiring |
| [Clean](#clean-architecture) | A domain with its own rules that outlive the technology | Four layers; with little domain they are pass-throughs |
| [Vertical slice / feature folders](#vertical-slice--feature-folders) | Many independent requests that change separately | Requires noticing when a slice does too much and extracting it to the domain |

Frontend:

| Style | Fits when | Costs |
|---|---|---|
| [Layered by type](#frontend-layered-by-type) | A small app, one or two people, few screens | A feature spreads across every folder; it stops scaling past a few dozen screens |
| [Feature folders](#frontend-feature-folders) | Several screens or flows that change separately | Needs a rule for what is shared and a check that features do not import each other |
| [Shared core plus features](#frontend-shared-core-plus-features) | A larger app or several teams, with a common design system and data access | A shared core that grows without an owner; more discipline to keep dependencies one way |

## Simple service with use cases

A single project; responsibilities are separated by folders.

- **Dependencies:** endpoints → use cases → interfaces; repositories and clients implement those interfaces. An endpoint does not use the database directly.
- **Example map:**

  | What | Where |
  |---|---|
  | Endpoints | `api/v1/` |
  | Use case | `use-cases/<domain>/<operation>/` |
  | Use case port | `use-cases/<domain>/<operation>/interfaces/` |
  | Persistence | `data/repositories/`, `data/config/` |
  | External clients | `clients/` |
  | Tests | the test project or folder, with the same path |

- **Drift:** business logic in endpoints or repositories; `helpers/` or `services/` that grow without an owner; a domain with loose files.
- **Source:** the stack's official documentation (see the top of this file).

## Hexagonal (ports and adapters)

The core exposes ports; each technology comes in or goes out through an adapter.

- **Dependencies:** adapters depend on the core, never the other way around. Inbound adapters (API, jobs, consumers) call the use cases; outbound ones (database, queues, HTTP) implement the ports the core defines. Only the composition root knows the implementations.
- **Example map:**

  | What | Where |
  |---|---|
  | Use case | `core/use-cases/<domain>/<operation>/` |
  | Port | `core/use-cases/<domain>/<operation>/interfaces/` or `core/interfaces/` if several domains share it |
  | Adapter | `adapter-<technology>/<domain>/` |
  | Wiring | `composition-root/` |
  | Tests | mirrored: core with doubles, adapters with integration |

- **Drift:** an adapter type (database session, HTTP client) used in the core; an adapter that calls another; a repository that mixes several operations.
- **Source:** [Alistair Cockburn, Hexagonal Architecture](https://alistair.cockburn.us/hexagonal-architecture/).

## Clean architecture

Concentric layers: entities, use cases, interface adapters and frameworks.

- **Dependencies:** only inward: nothing in an inner layer knows an outer one. Inner layers define the interfaces; outer ones implement them. Simple structures (DTOs) cross between layers, never entities or database rows.
- **Example map:**

  | What | Where |
  |---|---|
  | Entities and business rules | `domain/<aggregate>/` |
  | Use case | `application/<domain>/<operation>/` |
  | Infrastructure interfaces | `application/<domain>/<operation>/interfaces/` or `application/abstractions/` |
  | Persistence and external services | `infrastructure/<technology>/` |
  | Endpoints and wiring | `api/` |
  | Tests | one per layer, mirrored |

- **Drift:** `domain` references the database layer, HTTP or the UI; a persisted entity goes out through the API as is; layers that only pass data without rules (a sign of overengineering, see the skill).
- **Source:** [Robert C. Martin, The Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html).

## Vertical slice / feature folders

One folder per request or feature with everything it needs: endpoint, validation, logic and data access.

- **Dependencies:** little coupling between slices and a lot within each. Shared things move down to `domain/` or `common/` only when repeated for the same reason (skill, DRY rule).
- **Example map:**

  | What | Where |
  |---|---|
  | Feature | `features/<domain>/<operation>/` (endpoint, request and response `Dto`, handler, validator) |
  | Shared rules | `domain/` |
  | Common infrastructure | `infrastructure/` |
  | Tests | `features/<domain>/<operation>/` in the test project |

- **Drift:** a slice that calls another; a handler that grows without moving rules to the domain; `common/` as a catch-all.
- **Source:** [Jimmy Bogard, Vertical Slice Architecture](https://www.jimmybogard.com/vertical-slice-architecture/).

## Frontend layered by type

One folder per kind of file, shared by every screen.

- **Dependencies:** screens use components, state and data access; components do not know screens; data access knows nothing of the UI.
- **Example map:**

  | What | Where |
  |---|---|
  | Screens | `screens/` |
  | Reusable pieces | `components/` |
  | State | `state/` |
  | Calls to the backend | `api/` |
  | Tests | next to what they test or mirrored |

- **Drift:** a screen that calls the backend directly and also formats the data; `components/` with pieces used by one screen only; a type folder with hundreds of files.
- **Source:** the stack's official documentation (see the top of this file).

## Frontend feature folders

One folder per feature or flow with its screens, components, state and data access.

- **Dependencies:** a feature depends on the shared folder, never on another feature; what two features need moves to shared when repeated for the same reason.
- **Example map:**

  | What | Where |
  |---|---|
  | Feature | `features/<feature>/` (screens, components, state, calls) |
  | Shared pieces | `shared/` |
  | Routing and bootstrap | `app/` |
  | Tests | inside each feature |

- **Drift:** a feature importing another; `shared/` as a catch-all; a feature that keeps backend rules instead of calling the backend.
- **Source:** the stack's official documentation (see the top of this file).

## Frontend shared core plus features

Feature folders over a core that holds the design system, data access and cross-cutting concerns.

- **Dependencies:** features → core; core knows no feature. The core exposes a small public surface and features use only that.
- **Example map:**

  | What | Where |
  |---|---|
  | Design system | `core/ui/` |
  | Data access and session | `core/data/` |
  | Cross-cutting (errors, i18n, telemetry) | `core/<concern>/` |
  | Feature | `features/<feature>/` |
  | Routing and bootstrap | `app/` |
  | Tests | the core with its own, each feature with its own |

- **Drift:** a feature reaching into the core's internals; the core importing a feature; a core with business rules of one feature.
- **Source:** the stack's official documentation (see the top of this file).

## Layout

Decide where the code lives before choosing styles: the layout bounds how components share code and change together. It is an expensive decision (skill `design-principles`, step 1).

| Layout | Fits when | Costs |
|---|---|---|
| One repo, one project per component | Backend and frontend change together, one team, one release | One release pipeline for everything; a boundary that nobody enforces drifts |
| One repo, several projects per component | A component has parts with their own dependencies or tests (domain, application, adapters) | More files and wiring; do not split before a second implementation or boundary asks for it |
| Monorepo, several components | Components share a contract or code and a change touches both | Tooling to build and test only what changed; permissions are per repo, not per component |
| Separate repos per component | Different teams, release rhythms or access rules | Contract changes need versioning and coordination across repos; shared code needs a package |

- Backend and frontend together when one team ships them and a feature touches both; apart when they have different owners, release cadence or access.
- Write the choice and its reason in `architecture.md` (skill `technical-design-conventions`, «Architecture»); an ADR records it if it is hard to reverse.
