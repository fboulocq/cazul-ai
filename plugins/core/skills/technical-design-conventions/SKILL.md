---
name: technical-design-conventions
description: Write the glossary, Technical Design, architecture, data model, contracts, rules docs and diagrams. Use when creating or editing them, anything in docs/technical-design/, or drawing a diagram.
---

# Technical design conventions

The documents that fix the domain and the solution: what each holds, where it lives and when it is written. How to write any document (Markdown, facts and decisions) is skill `documentation-conventions`.

## Domain glossary

The domain language, the same in conversation, documents and code.

- **Where:** the repo's; if there is none, `docs/glossary.md`, linked from the `README.md` and from «Where to look» in `.cazul/project.md`. [Template](assets/glossary.md) and [example](assets/glossary-example.md).
- **When it is created:** with the stage on, by the design stage (skill `design-solution`), with the entities it agrees. With it off (`off`, or skipped for one change), today's rule: with the first decided term, in an interview or on finding two names for the same thing. Never empty.
- **What it holds:** only domain terms, never general programming concepts or implementation details. A table `Term | What it is | In code | Avoid`, one row per term: what it **is** in one or two sentences, `In code` with the identifier, `Avoid` with the discarded synonyms.
- **How it is maintained:** a term is a human decision; note it in the same commit as the decision that fixed it and correct it in place.
- **Who watches:** the interview (skill `coordinator`) flags clashes when interviewing, and `review-changes` flags code names that are not the `In code` one or that use a term from `Avoid`.

## Technical Design

It explains the solution and its reasoning, not the classes. It is always offered and never created without the human's yes. The offer is a separate question, not answered with assumptions or with your recommendation, even if the human asked not to be asked. In the design stage (skill `design-solution`), the human approving the data piece counts as that yes; with `design_stage` `off`, or the stage skipped for one change (skill `design-solution`), it is offered as above. The answer is yes, not now or never; the last two are noted in «Where to look» of `.cazul/project.md`:

- **Not now:** `later (BL-NN, YYYY-MM-DD)`, with a backlog item (skill `documentation-conventions`, «Backlog») if the project keeps one; otherwise `later (YYYY-MM-DD)`. It is offered again when that item is taken or a later plan touches a process or persistence.
- **Never** (also «do not offer it again», even with «not now»): `no Technical Design (declined YYYY-MM-DD)`; not offered again.

- **One template, one file:** `docs/technical-design/index.md`, up to ~300 lines. A section of more than ~80 lines moves to its own file in `docs/technical-design/` and leaves a summary and the link in the index.
- **Mandatory:**
  - **Processes:** for each one, what triggers it, its steps and what happens if it fails.
  - **ERD, only if there is a database:** it opens the [data model](#data-model-and-contracts), and the index links it instead of drawing its own. Without a database there is no ERD: in its place goes «State files», a table of which file stores what and who writes it.
- **Partial, in an existing project:** it may start with only the sections the change touches and grow with the sections each later change touches; «Mandatory» applies to the sections that exist.
- **Only if they apply:** context and scope, architecture, integrations, observability, operation, risks and assumptions. No filler «Not applicable».
- **Link, do not copy:** what the repo already documents ([architecture](#architecture), data model) and the OpenAPI/AsyncAPI contracts. It also carries no user stories, test cases or code.
- Copy only what is inside the outer fence of the [template](assets/technical-design.md); the [example](assets/technical-design-example.md) shows the expected level.
- Mark its status (proposed, approved, implemented) and update it in place.

## Architecture

`docs/technical-design/architecture.md`, linked from the index of the Technical Design ([template](assets/architecture.md), [example](assets/architecture-example.md)). It describes the architecture the project has and the one it aims at.

- **Holds:** components (backend, frontend, workers), repo and project layout, style per component with its official source and version (found once the stack is detected, skill `coordinator`), dependency direction and a `What | Where` map. In an existing project, also current state, target and the migration table `Module | Current | Target | Status`; the migration rule is in skill `design-principles`. Status values: `Pending` (not moved), `In progress` (its move task started), `Moved`.
- **ADR:** it records the accepted decision and alternatives (skill `documentation-conventions`, «ADR»); `architecture.md` links it and does not repeat them.
- **Yes to write it:** approving the architecture proposal is the yes; the Technical Design is still offered apart.
- **Map:** `architecture.md` is its source. `## Structure` of `.cazul/project.md` summarizes it in up to six rows and names it; update both in the same commit.
- Updated in place, in the same commit as the change that alters it (skill `implement-task`).

## Data model and contracts

Written by the design stage (skill `design-solution`) or on request; the Technical Design links them.

- **Data model:** `docs/technical-design/data-model.md`, linked from the index of the Technical Design ([template](assets/data-model.md), [example](assets/data-model-example.md)). It opens with the ERD: a Mermaid `erDiagram` with only entities, keys and relationships, each block with only its PK and FK columns and no other attributes. Then one section per entity, a table per field with neutral, precise types (length, decimals, nullable, unique, default), plus indexes and relations. No product-specific types.
- **Contracts:** `docs/contracts/`, one file per interface in its standard format: OpenAPI for HTTP, AsyncAPI for messages, JSON Schema for files or payloads. Approved by the human before the code; one generated from the code afterwards must match it. Templates: [HTTP](assets/contract-http.md) and [messages](assets/contract-message.md), on the glossary example's domain; they cite the OpenAPI and AsyncAPI versions to use.
- Updated in place, in the same commit as the change that alters them (skill `implement-task`).

### Contract conventions

1. **File:** one per interface, named with the glossary term and the format: `docs/contracts/orders.openapi.yaml`, `orders.asyncapi.yaml`.
2. **Version:** `info.version` goes up with every approved change. A change that breaks consumers opens `/v2` (a new path prefix; for messages, a new channel address) and the human approves it. The artifact's version and `/v1` are different decisions.
3. **Find:** the plan checker looks for a task's `Model` contract piece as text in the files (skill `workflow-conventions`): write `METHOD /path` in each operation's `summary`; for messages, the channel address.
4. **Examples:** one per operation or message, with real-looking values, not `string`.
5. **Names:** fields and schemas use the glossary's `In code` names.
6. **Errors:** the project's own error shape; with none, Problem Details (RFC 9457, `application/problem+json`: `type`, `title`, `status`, `detail`, `instance`). What an error may reveal is IO-04 (skill `security-baseline`). Each error code has its own example, with the same `status`.
7. **Amounts:** money and percentages are `type: string` with a `pattern` from the data model's `decimal(p,s)`, never `number`, because generators map `number` to floating point.

## Rules and calculations

Written by the design stage (skill `design-solution`) or on request; the Technical Design links it. It holds the calculations and rules where a wrong result costs money, time, access or data; the categories and the skill that covers each are in `design-solution`.

- **Where:** `docs/technical-design/rules.md`, linked from the index of the Technical Design ([template](assets/rules.md), [example](assets/rules-example.md)). One `##` section per rule, named in the domain's words: that name is what a task's `Model` line cites.
- **Each rule:** what it decides, the formula, the rounding (mode and when it applies), the data it reads, and worked examples with input and result. The formula and each example are approved by the human one by one (skill `design-solution`).
- **Link, do not restate:** permissions to `security-baseline`; time handling and irreversible data to their domain skills, if installed (skill `coordinator`, domain map). Where the rule lives in the code is `domain-modeling-conventions`.
- **Examples are the expected values:** they become the criteria and the tests' independent source (skills `scope-change` and `testing-conventions`).
- Updated in place, in the same commit as the change that alters it (skill `implement-task`).

## Diagrams

Format by where it is read: terminal, a `text` block with boxes and arrows; a viewer that renders Mermaid (Claude desktop or web, GitHub, VS Code), Mermaid; a repo document, Mermaid if the team's viewer renders it, else text; unknown, text and offer Mermaid. View by the question (context, containers, sequence, flow, states, concurrency): [formats and views](assets/diagram-formats.md), [examples](assets/diagram-examples.md).

- Only relevant participants, with the same names as the text; mark what is a proposal; always a brief explanation. For a defect, show the expected path and where it deviates.
- Without a preview, say «rendering pending»; do not claim renderings that did not happen.

## Constraints

- The general documentation constraints apply (skill `documentation-conventions`, «Constraints»).
