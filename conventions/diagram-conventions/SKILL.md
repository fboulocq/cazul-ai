---
name: diagram-conventions
description: Choose the format and view of a diagram by where it is read and the question it answers, in the chat or a document. Use when drawing or reviewing a diagram (Mermaid, C4 or text).
---

# Diagram conventions

When to draw one without being asked: skill `ground-rules`, «Brevity».

## Diagrams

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
| What runs at the same time and what it shares | `flowchart` with one `subgraph` per process around the shared resource, or `sequenceDiagram` with `par` |

- For a defect, show the expected path and where it deviates.
- Only relevant participants, with the same names as the text. Mark what is a proposal.
- Always accompany it with a brief explanation.
- Without a preview, say «rendering pending». See [examples](assets/diagram-examples.md).

## Tools

- [Mermaid: flowchart](https://mermaid.js.org/syntax/flowchart.html) and [sequences](https://mermaid.js.org/syntax/sequenceDiagram.html). [C4](https://c4model.com/diagrams).

## Constraints

- Do not claim renderings that did not happen.
