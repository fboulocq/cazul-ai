---
name: documentation-conventions
description: Choose, write and maintain documentation (README, analysis, ADR, Technical Design, guides, diagrams). Use when creating or editing docs, saving an analysis or explaining something with a diagram.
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
   | Fix the domain vocabulary | Domain glossary | Skill `technical-design-conventions`, «Domain glossary» |
   | Fix fields, types and relations of the stored data | Data model | Skill `technical-design-conventions`, «Data model and contracts» |
   | Fix the components, the repo layout and the style of each | Architecture | Skill `technical-design-conventions`, «Architecture» |
   | Fix an interface (HTTP, messages, files) before the code | Contract | Skill `technical-design-conventions`, «Data model and contracts» |
   | Fix a sensitive calculation or rule (formula, rounding, examples) | Rules | Skill `technical-design-conventions`, «Rules and calculations» |
   | Know what the project uses from outside and why | Dependency register (`docs/dependencies.md`) | Skill `dependency-conventions` |
   | Keep work left for later across plans | Backlog (`docs/backlog.md`) | [Template](assets/backlog.md) and section [Backlog](#backlog) |
   | Track work with scope and acceptance | Plan | Skill `plan-conventions` |
   | Tell consumers about changes | `CHANGELOG.md` | Skill `changelog-conventions` |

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

One analysis per topic, named by its area: the discipline of the skill that produces it, e.g. `performance`, `security`, `maturity`, `bug` or `logging`. Another discipline uses its own short name in kebab-case.

- **Location:** if it gives rise to a plan, `<area>-analysis.md` in the plan folder (skill `plan-conventions`). Otherwise `docs/audits/YYYY-MM-DD-<area>-<topic>.md`, or the repo's analysis folder if it already has one (`docs/analysis/` included).

- **Findings** with an ID per discipline (`LOG-01`, `SEC-01`, `PERF-01`), location, consequence, priority, evidence state and `Verified source`: the official documentation, log or measurement that backs the consequence. Without a source, the finding stays in `Hypothesis`:

  | Evidence state | Means |
  |---|---|
  | Confirmed in code | Seen in the code or configuration |
  | Confirmed at runtime | Observed in an authorized environment |
  | Hypothesis | There are signs, no proof |
  | Unverified | Access or time to check it was missing |

  | Priority | When |
  |---|---|
  | Urgent | Ongoing damage or demonstrated exposure; report it as soon as it appears |
  | High | A critical flow fails, is lost or cannot be investigated |
  | Medium | Failure or gap in a relevant branch, or a verifiable cost |
  | Low | Consistency or improvement that does not block |

  Each audit skill defines the concrete criteria of its discipline.
- A finding is not a task or an approved decision.
- It is updated in place. A material change is noted with its date in «Material changes»; no revision numbers, git keeps the history. What was approved stays recoverable (commit or copy).
- A derived plan links the analysis and the findings it takes.

## ADR

- Propose one if the decision affects the structure or a quality attribute, or is hard to reverse; not one per change.
- Location: the repo's; if there is none, `docs/decisions/ADR-NNNN-<topic>.md`.
- States: `Proposed`, `Accepted`, `Rejected`, `Superseded`. Only the human accepts, with source and date.
- An accepted ADR is not rewritten: a change of position is another ADR that supersedes it.

## Backlog

The work worth doing that no plan carries, in one file that outlives the plans. It holds open work, not decisions.

- **Offer:** once, in the same question as the project memory (skill `coordinator`); never created without the human's yes. A refusal is noted with the date in `.cazul/project.md` as `no backlog (declined YYYY-MM-DD)` and not offered again.
- **File:** `docs/backlog.md` ([template](assets/backlog.md)). Content in `Docs language`, labels in English (skill `ground-rules`, «Language»).
- **Counter:** the file opens with `Next ID: BL-NN`. IDs are never reused; the counter survives an empty file.
- **Item:** one line, `- BL-01 — <what> — <why it was left / risk> — origin: <link> — YYYY-MM-DD`. The link points to the plan, review, decision or analysis it came from.
- **Enters:**
  - Out of scope but worth doing.
  - Review Suggestions the human declined.
  - Accepted deferred risks: the decision stays in the plan and the item links it.
  - Baseline controls left for later (skills `security-baseline`, `observability-baseline`).
  - Audit findings worth doing, linked with the analysis path: their IDs restart per analysis.
- **Never enters:** blockers, missing mandatory controls, unconfirmed hypotheses (`Hypothesis` or `Unverified` findings).
- **Done or dropped:** the item is deleted; Git and `CHANGELOG.md` keep the history.
- **Who writes:** `close-task`, which adds items without asking, lists them in the close report and deletes those the plan resolved. **Who reads:** `coordinator` and `scope-change`. Their steps live in those skills.

## Diagrams

Use them without waiting to be asked, in the chat or in a document, when they clarify relationships, order, decisions or failures better than text alone. If the human says they do not understand a flow, draw it.

Choose the format by where it is read:

| Where it is read | Format |
|---|---|
| Terminal (Claude Code CLI) | Text diagram with boxes and arrows, in a `text` block. If it is complex, offer to publish it as a page with Mermaid |
| App or viewer that renders Mermaid (Claude desktop or web, GitHub, VS Code preview) | Mermaid |
| Repo document | Mermaid if the team's viewer renders it; otherwise text |
| You don't know | Text, and offer Mermaid |

Choose the view by the question:

| Question | View |
|---|---|
| Which systems and people are involved | Context (C4 level 1) |
| How responsibilities are split | Containers (C4 level 2) with `flowchart` |
| Who talks to whom and in what order | `sequenceDiagram` |
| Which decisions change the path | `flowchart TD` |
| Which states something goes through | `stateDiagram-v2` |

- For a defect, show the expected path and where it deviates.
- Only relevant participants, with the same names as the text. Mark what is a proposal.
- Always accompany it with a brief explanation.
- Without a preview, say «rendering pending». See [examples](assets/diagram-examples.md).

## Tools

- [CommonMark](https://spec.commonmark.org/current/) and [GitHub Flavored Markdown](https://github.github.com/gfm/).
- [Mermaid: flowchart](https://mermaid.js.org/syntax/flowchart.html) and [sequences](https://mermaid.js.org/syntax/sequenceDiagram.html). [C4](https://c4model.com/diagrams).
- [Microsoft Learn: ADR](https://learn.microsoft.com/en-us/azure/well-architected/architect-role/architecture-decision-record).

## Constraints

- Do not reformat documents or paragraphs outside the scope.
- Suggesting a missing document does not authorize creating it; ask.
- Do not migrate, rename or delete existing documentation without approval.
- Do not claim tests, queries or renderings that did not happen.
- A documentation-only change does not justify running test suites; the repo's mandatory gates still apply.
