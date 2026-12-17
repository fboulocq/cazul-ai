---
name: documentation-conventions
description: Write and maintain docs (README, analysis, ADR, guides, backlog). Use when creating or editing docs or saving an analysis; design docs are technical-design-conventions, diagrams too.
---

# Documentation conventions

Every document has a reader and a purpose. A topic lives in one document; the others link to it.

## Steps

1. **Recognize.** Read the repo's conventions and paths and where the document will be read (GitHub, Azure DevOps, VS Code). Respect what already exists and works; do not migrate or duplicate it.
2. **Choose the document** by what the reader needs:

   | Need | Document | How |
   |---|---|---|
   | Understand and start the project | Root `README.md` | [Template](assets/readme.md) and [example](assets/readme-example.md) |
   | Keep an investigation, audit or measurement | Analysis | [Template](assets/analysis.md), [example](assets/analysis-example.md) and section [Analysis](#analysis) |
   | A lasting or hard-to-reverse architecture decision | ADR | [Template](assets/adr.md), [example](assets/adr-example.md) and section [ADR](#adr) |
   | Explain the solution to several roles (development, operations, QA, security) | Technical Design | Skill `technical-design-conventions`, «Technical Design» |
   | Learn or operate something | Guide | Markdown basics, chapters by reader and [example](assets/guide-example.md) |
   | Show relationships, order, decisions or failures | Diagram | Skill `technical-design-conventions`, «Diagrams» |
   | Fix the domain vocabulary | Domain glossary | Skill `technical-design-conventions`, «Domain glossary» |
   | Fix fields, types and relations of the stored data | Data model | Skill `technical-design-conventions`, «Data model and contracts» |
   | Fix the components, the repo layout and the style of each | Architecture | Skill `technical-design-conventions`, «Architecture» |
   | Fix an interface (HTTP, messages, files) before the code | Contract | Skill `technical-design-conventions`, «Data model and contracts» |
   | Fix a sensitive calculation or rule (formula, rounding, examples) | Rules | Skill `technical-design-conventions`, «Rules and calculations» |
   | Know what the project uses from outside and why | Dependency register (`docs/dependencies.md`) | Skill `dependency-conventions` |
   | Keep work left for later across plans | Backlog (`docs/backlog.md`) | [Template](assets/backlog.md) and section [Backlog](#backlog) |
   | Track work with scope and acceptance | Plan | Skill `workflow-conventions` |
   | Tell consumers about changes | `CHANGELOG.md` | Its own convention (Keep a Changelog) |

   For a new document, explain to the human what the reader will be able to understand or decide, and propose the minimum that is enough. If the term is new to the human (ADR, Technical Design), explain it.
3. **Write** with the [Markdown basics](#markdown-basics). If the document has an example, read it first: the template gives the structure and the example, the expected level. Before stating a command, a path, a contract or a result, look at it in the source.
4. **Verify:** links and anchors, fences, commands tested if the environment allows it, and no secrets. If there is a Markdown linter or preview, run it.
5. **Deliver:** files touched, what was checked and what was not, and what needs human approval.

## Markdown basics

- One H1 and descriptive headings, no emojis or bold in running text (template field labels and status marks excepted).
- `## Index` after the H1 if there are more than three `##` sections or the document leads to several others. Only links to sections that exist, with anchors checked.
- Relative links from the file, with text that describes the destination. Never absolute local paths.
- One physical line per paragraph or item, unless the repo uses hard-wrap.
- Complete fences with a language (`bash`, `powershell`, `csharp`, `sql`, `text`). One command per line.
- Code and configuration examples in vertical form: one argument, condition or property per line (skill `code-readability`).
- Resource by content:

  | Content | Resource |
  |---|---|
  | Steps where order matters | Numbered list |
  | Independent items | Bullets |
  | Short, comparable rows | Table; if a cell needs paragraphs, use a subsection |
  | Acceptance condition | Checkbox `- [ ]` |
  | Reasoning | Short paragraphs |
  | Notice | `> **Note:**` or `> **Warning:**` |
  | Maturity of the document or of what it describes, below the H1 | `> **Status:**`, with a link to the plan if something is half done |

- Visual header (banner, badges and links centered with HTML): optional and only in the root `README.md`, if it is read on GitHub or in a preview with HTML. The other documents are plain Markdown.
- Tables, checkboxes, Mermaid, `<details>` and `> [!NOTE]` alerts depend on the viewer: use them if it supports them. Never hide a decision, a permission or a blocker in a collapsible.
- At the bottom, `Last updated` with a real date. Editing is not verifying the whole document.
- Never secrets, tokens, personal data or real credentials, not even in examples.

## Facts, decisions and proposals

- Keep separate what is verified, what the human decided, what is proposed and what is pending.
- The code shows what the system does, not why. If the reason is not in an ADR and the human did not confirm it, it stays pending.
- Do not invent owners, dates or approvals. An approved proposal is not implemented until there is evidence.

## Analysis

One analysis per topic, named by its area (`security`, `performance`, `logging`, `maturity`, `bug`). Location, finding fields, evidence states and priorities: [analysis rules](assets/analysis-rules.md); document shape: [template](assets/analysis.md). Read them when recording findings or saving an analysis.

## ADR

- Propose one if the decision affects the structure or a quality attribute, or is hard to reverse; not one per change.
- Location: the repo's; if there is none, `docs/decisions/ADR-NNNN-<topic>.md`.
- States: `Proposed`, `Accepted`, `Rejected`, `Superseded`. Only the human accepts, with source and date.
- An accepted ADR is not rewritten: a change of position is another ADR that supersedes it.

## Backlog

Work worth doing that no plan carries, in `docs/backlog.md` ([template](assets/backlog.md)), items `BL-01`. When to offer it, what enters and never enters, and who writes it: [backlog rules](assets/backlog-rules.md). Read them before adding, offering or deleting an item.

## Tools

- [CommonMark](https://spec.commonmark.org/current/) and [GitHub Flavored Markdown](https://github.github.com/gfm/).
- [Microsoft Learn: ADR](https://learn.microsoft.com/en-us/azure/well-architected/architect-role/architecture-decision-record).

## Constraints

- Do not reformat documents or paragraphs outside the scope.
- Suggesting a missing document does not authorize creating it; ask.
- Do not migrate, rename or delete existing documentation without approval.
- Do not claim tests, queries or renderings that did not happen.
- A documentation-only change does not justify running test suites; the repo's mandatory gates still apply.
