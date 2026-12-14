````markdown
<!-- Structure (headings, fields, states) in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). -->
# <Project> Technical Design

> **Status:** <proposed / approved pending implementation / implemented; if mixed, mark it per section>. Approval: <real source and date; or pending / not applicable for a description of what exists>.

## Index

- [Processes](#processes)
- [ERD](#erd) or [State files](#state-files)
- [Architecture](architecture.md) (if it exists)
- [Data model](data-model.md) (if it exists)
- [Rules and calculations](rules.md) (if it exists)
- <only the optional sections used>

## Processes

<!-- Required. One process per subsection, with the domain name. No test cases or code. -->

### <Process name>

- **Trigger:** <actor, event or schedule that starts it, and preconditions>.
- **Steps:**
  1. <step, with the component that does it>
  2. <step>
- **If it fails:** <what happens at each step that can fail, what stays done, whether it is retried or repeated without duplicating, and who is told>.

<!-- If the order between components is not obvious, a sequenceDiagram (skill documentation-conventions, «Diagrams») with the same names. -->

## ERD

<!-- Only if there is a database; otherwise delete this section and use «State files». Only entities, keys and relationships: each block carries only its PK and FK columns, no other attributes; those live in the code or in a linked data document. Syntax: https://mermaid.js.org/syntax/entityRelationshipDiagram.html -->

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    CUSTOMER {
        string id PK
    }
    ORDER {
        string id PK
        string customer_id FK
    }
```

Attributes and types: <link to `data-model.md`, or to the code or schema if there is none>.

## State files

<!-- Only if there is no database, instead of the ERD. -->

| State file | What it stores | Who writes it and when |
|---|---|---|
| <path> | <content> | <process> |

## Context and scope

<!-- Optional. Problem, confirmed constraints, and what is in and out of scope. -->

## Architecture

<!-- Optional. Only the link; the content lives in `architecture.md` (skill `documentation-conventions`, «Architecture»). -->

See [architecture](architecture.md). Decision: <link to the ADR>.

## Integrations

<!-- Optional. OpenAPI/AsyncAPI contracts are linked, never copied. -->

| System | Purpose | Communication | Contract |
|---|---|---|---|
| <system> | <need> | <synchronous or asynchronous, protocol> | <link> |

Authentication, timeouts, retries and duplicates: <per evidence or proposal>.

## Observability

<!-- Optional. Don't invent dashboards or thresholds; say when instrumentation is absent. -->

| Process or component | Signal and where to see it | Correlation | What it lets you detect |
|---|---|---|---|
| <name> | <logs, metrics or traces> | <non-secret identifier> | <situation> |

## Operations

<!-- Optional. Documenting does not authorize running operations. -->

- **Environments and configuration:** <no secrets>.
- **Delivery:** <strategy, order and compatibility>.
- **Rollback and recovery:** <triggers, mechanism and what is not reverted>.

## Risks and assumptions

<!-- Optional. Don't duplicate the plan's execution status. -->

| Risk, assumption or open topic | Impact | Mitigation or next step |
|---|---|---|
| <concrete> | <consequence> | <current or proposed; owner confirmed or pending> |

## Sources and decisions

<Existing evidence and ADRs; unknown reasons, as pending.>

---

Owner: <confirmed team or pending>. Last updated: <real edit date>. Last verified: <date, scope and evidence; or pending>.
````
