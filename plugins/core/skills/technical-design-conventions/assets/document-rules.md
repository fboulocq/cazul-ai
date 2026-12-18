# Document rules

Detail for each document of the skill; read the section of the document you write or change. Templates and examples are linked from the skill.

## Technical Design

- **One template, one file:** `docs/technical-design/index.md`, up to ~300 lines. A section of more than ~80 lines moves to its own file in `docs/technical-design/` and leaves a summary and the link in the index.
- **Mandatory:**
  - **Processes:** for each one, what triggers it, its steps and what happens if it fails.
  - **ERD, only if there is a database:** it opens the data model (`data-model.md#erd`), and the index links it instead of drawing its own. Without a database there is no ERD: in its place goes «State files», a table of which file stores what and who writes it.
- **Partial, in an existing project:** it may start with only the sections the change touches and grow with the sections each later change touches; «Mandatory» applies to the sections that exist.
- **Only if they apply:** context and scope, architecture, integrations, observability, operation, risks and assumptions. No filler «Not applicable».
- **Link, do not copy:** what the repo already documents (architecture, data model) and the OpenAPI/AsyncAPI contracts. It also carries no user stories, test cases or code.
- Copy only what is inside the outer fence of the [template](technical-design.md); the [example](technical-design-example.md) shows the expected level.
- Mark its status (proposed, approved, implemented) and update it in place.

## Architecture

- **Holds:** components (backend, frontend, workers), repo and project layout, style per component with its official source and version (found once the stack is detected, skill `coordinator`), dependency direction and a `What | Where` map. In an existing project, also current state, target and the migration table `Module | Current | Target | Status`; the migration rule is in skill `design-principles`. Status values: `Pending` (not moved), `In progress` (its move task started), `Moved`.
- **ADR:** it records the accepted decision and alternatives (skill `documentation-conventions`, «ADR»); `architecture.md` links it and does not repeat them.
- **Yes to write it:** approving the architecture proposal is the yes; the Technical Design is still offered apart.
- **Map:** `architecture.md` is its source. `## Structure` of `.cazul/project.md` summarizes it in up to six rows and names it; update both in the same commit.

## Data model

- Opens with the ERD: a Mermaid `erDiagram` with only entities, keys and relationships, each block with only its PK and FK columns and no other attributes.
- Then one section per entity, a table per field with neutral, precise types (length, decimals, nullable, unique, default), plus indexes and relations. No product-specific types.

## Contracts

- One file per interface in its standard format: OpenAPI for HTTP, AsyncAPI for messages, JSON Schema for files or payloads. Approved by the human before the code; one generated from the code afterwards must match it.
- Templates cite the OpenAPI and AsyncAPI versions to use. Writing rules: [contract rules](contract-rules.md).

## Rules and calculations

- **Each rule:** what it decides, the formula, the rounding (mode and when it applies), the data it reads, and worked examples with input and result. The formula and each example are approved by the human one by one (skill `design-solution`).
- **Link, do not restate:** permissions to `security-baseline`; time handling and irreversible data to their domain skills, if installed (skill `coordinator`, domain map). Where the rule lives in the code is `domain-modeling-conventions`.
- **Examples are the expected values:** they become the criteria and the tests' independent source (skills `scope-change` and `testing-conventions`).
