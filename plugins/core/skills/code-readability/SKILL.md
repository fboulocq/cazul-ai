---
name: code-readability
description: Apply readability and language criteria when writing or reviewing code, tests, queries, templates and config. Use when writing or reviewing a diff; for base quality and safety, ground-rules.
---

# Code readability

## Steps

1. **Before writing:** read `.editorconfig`, the formatter, the linter and the component's neighboring code. The project's current conventions rule.
   - If neighboring code contradicts a written convention (this skill, `AGENTS.md`, `.cazul/project.md`), follow the convention, do not copy the example, and note it in the delivery.
2. **While writing:** apply the criteria below.
3. **Before delivering or when reviewing:** go through the whole diff with the checklist, tests and test data included. Fix what you find within scope.

## Criteria

- Names that explain intent and units. No cryptic abbreviations.
- **Vertical:** method chains with several operations, long arguments, compound conditions and an object's properties (also in embedded JSON or YAML), one per line. A simple call goes on one line.
- Extract an expression into a named variable when it saves deciphering it. Do not create helpers or layers just to shorten.
- **Comments:** only for what the code does not say (a decision, a constraint). Short: what it does and why, in one to three lines; they do not narrate the flow.
  - They make sense without the plan: they never carry plan, review, criterion, stage or ticket IDs (`P-11`, `AC04`, `F01`, `S03`, `Plan 1` or any other format). Those IDs repeat across plans and mean nothing in the code.
- Embedded content (SQL, JSON, HTML, regex): use the language's most readable representation (raw strings, multiline) and format it by its own structure. Keep the needed parameterization and escapes.

Example:

```kotlin
val activeNames = people
    .filter { person -> person.isActive }
    .map { person -> person.name }
    .sorted()

val bookInDollars = """
    {
      "description": "Libro",
      "totalAmount": 40,
      "currency": "Usd"
    }
""".trimIndent()
```

## Language

- Code and test identifiers: English.
- Comments: in the `Docs language` (skill `ground-rules`, «Language»), technical and natural.
- User-visible text: the product's language.
- A current project convention or an external contract overrides this rule.

## Diff checklist

- Does it read top to bottom without reconstructing the meaning?
- Are there avoidable escapes, concatenations or compaction, also in fixtures and test JSON?
- Do identifiers follow the language of the Language section?
- Does any comment carry a plan or review ID, or say more than the code needs?
- Does anything copied from neighboring code contradict a written convention?
- Are indentation and structure consistent, also in embedded content?
- Was behavior preserved?

## Tools

- The language's official style guide for the version in use, for example [PEP 8](https://peps.python.org/pep-0008/) (Python), [Effective Go](https://go.dev/doc/effective_go) or [Kotlin coding conventions](https://kotlinlang.org/docs/coding-conventions.html).

## Constraints

- Do not reformat code outside the scope.
- Do not install formatters or linters or suppress checks.
- Do not carry rules from one language to another (e.g. Go's capitalized names for exported symbols to Python, where a leading underscore marks private).
- In a review, cosmetic issues are suggestions, never blockers (skill `review-changes`).
