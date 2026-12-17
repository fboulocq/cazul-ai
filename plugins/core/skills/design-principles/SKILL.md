---
name: design-principles
description: Decide how much design to invest in a solution and where each piece goes per the project structure. Use when choosing a solution, creating files or new structure, or reviewing that.
---

# Design principles

One question decides how much to design: **how much will it cost to change this later?**

## Steps

1. **Classify each decision** by its cost of change:

   | Expensive to change → think it through now | Cheap to change → the simplest thing that works |
   |---|---|
   | Public contracts: API, messages, files others read | Internal structure of a module |
   | Persisted data model | Names and helpers |
   | Boundaries between components and dependency direction | Internal abstractions |
   | Security and personal data | Optimizations without measurement |

2. **The expensive:** compare at least two options, leave the decision written down (an ADR if it is architectural, skill `documentation-conventions`) and a way out: versioning, migration, optional field.
3. **The cheap:** write the most direct thing that meets the criteria. Improve it when a real requirement asks.
4. **Place each file** per [Structure](#structure).
5. **Check the signals** on both sides before delivering.

## Structure

Order is not cheap: disorder piles up one file at a time.

- **The project map rules:** the `## Structure` section of `.cazul/project.md`, the summary of `architecture.md`, which is the source of the map (skill `technical-design-conventions`, «Architecture»). If there is none, follow how the neighboring code is organized and recognize the style with the [catalog of styles](assets/architecture-styles.md); the stack's official documentation comes first for the detected version (skill `coordinator`, «Tools»).
- **Nothing loose at the root of a domain:** each new file goes in the folder of its operation (`<Domain>/<Operation>/`, with its ports in `Interfaces/`), and tests mirror the path. If there is no folder for its operation, create it following the pattern of its neighbors.
- **An operation's request and response** go in its folder, never in a global `DTOs/` folder, and are named `<Operation>RequestDto` and `<Operation>ResponseDto` in any language (suffix `Dto`, not `DTO`), with the language's type-name casing. If the repo already uses another suffix, follow it.
- **One responsibility per class.** Going past about 400 lines is the signal to check whether it mixes several; if it does, split it.
- **Existing drift** (loose files, a class with several responsibilities): flag it and propose reorganizing it as a separate task, in a commit that only moves files. Do not mix it with the change in progress.
- **Gradual migration** (a project with no architecture, or with drift across many modules): record the target in `architecture.md`, with its table `Module | Current | Target | Status` (skill `technical-design-conventions`, «Architecture»). New code goes to the target; each existing module moves in its own move-only task, and its row changes status. Never rewrite everything at once.

## Rules

- **DRY is about knowledge, not text.** A business rule lives in one place (skill `domain-modeling-conventions`). Two similar fragments that change for different reasons are not unified; wait for the third repetition with the same reason.
- **Orthogonality.** A requirement change touches one place. Dependencies go one way: the domain does not know the database, the UI or third parties.
- **Abstraction with a reason.** A new interface or layer needs two real implementations, or to isolate an external boundary (database, third party, clock) to test it.
- **Reversible over perfect.** When unsure between two designs, pick the easier to undo.
- **The repo's conventions rule.** If the project already solved something one way, follow it; if there is a better one, propose it separately.

## Signals

| Overengineering | The opposite |
|---|---|
| Layers that only pass data from one to the next | The same rule copied in several places |
| Interfaces with a single implementation and no external boundary | A small change forces touching many files |
| Configuration or extensibility nobody asked for | A public contract changed without versioning or notice |
| Patterns (CQRS, mediators, events) with no requirement that calls for them | Business logic in controllers, queries or the UI |
| Generics or «home-made frameworks» for a single case | Modules that depend on each other in both directions |
| A folder per class, with no operation to group | Loose files at the root of a domain |

## Constraints

- Do not add structure «just in case»: the future is named by a concrete requirement or risk.
- Do not refactor outside the scope to apply these rules; note it as a suggestion.
- In a review, a signal is a blocker only with a demonstrable consequence (skill `review-changes`); otherwise it is a suggestion. A file outside the project's `## Structure` map breaks a written rule: it is a blocker. Existing files of a module not yet moved are not a finding; a new file goes to the target.
