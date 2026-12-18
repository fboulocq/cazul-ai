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

- **Detail** (one file up to ~300 lines, mandatory processes and ERD, partial start, what to link and not copy, status): [Technical Design rules](assets/document-rules.md#technical-design); [template](assets/technical-design.md), [example](assets/technical-design-example.md).

## Architecture

`docs/technical-design/architecture.md`, linked from the index of the Technical Design ([template](assets/architecture.md), [example](assets/architecture-example.md)). It describes the architecture the project has and the one it aims at.

- **Holds, ADR, map, migration status values:** [Architecture rules](assets/document-rules.md#architecture).
- **Yes to write it:** approving the architecture proposal is the yes; the Technical Design is still offered apart.
- **Map:** `architecture.md` is its source; `## Structure` of `.cazul/project.md` summarizes it; update both in the same commit.
- Updated in place, in the same commit as the change that alters it (skill `implement-task`).

## Data model and contracts

Written by the design stage (skill `design-solution`) or on request; the Technical Design links them.

- **Data model:** `docs/technical-design/data-model.md`, linked from the index of the Technical Design ([template](assets/data-model.md), [example](assets/data-model-example.md)); ERD first, then a table per entity ([rules](assets/document-rules.md#data-model)).
- **Contracts:** `docs/contracts/`, one file per interface, approved by the human before the code ([rules](assets/document-rules.md#contracts); templates [HTTP](assets/contract-http.md) and [messages](assets/contract-message.md)). Read [contract rules](assets/contract-rules.md) (file, version, `Find`, examples, names, errors, amounts) when writing or changing one.
- Updated in place, in the same commit as the change that alters them (skill `implement-task`).

## Rules and calculations

Written by the design stage (skill `design-solution`) or on request; the Technical Design links it. It holds the calculations and rules where a wrong result costs money, time, access or data; the categories and the skill that covers each are in `design-solution`.

- **Where:** `docs/technical-design/rules.md`, linked from the index of the Technical Design ([template](assets/rules.md), [example](assets/rules-example.md)). One `##` section per rule, named in the domain's words: that name is what a task's `Model` line cites.
- **Each rule:** formula, rounding, data and worked examples approved by the human one by one; link, do not restate; examples are the expected values ([rules](assets/document-rules.md#rules-and-calculations)).
- Updated in place, in the same commit as the change that alters it (skill `implement-task`).

## Diagrams

Format by where it is read (terminal: text; Mermaid viewer: Mermaid; repo document: Mermaid if rendered, else text; unknown: text and offer Mermaid) and view by the question: [formats and views](assets/diagram-formats.md), [examples](assets/diagram-examples.md). Only relevant participants, a brief explanation; without a preview, say «rendering pending».

## Constraints

- The general documentation constraints apply (skill `documentation-conventions`, «Constraints»).
