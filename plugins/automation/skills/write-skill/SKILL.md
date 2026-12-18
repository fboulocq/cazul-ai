---
name: write-skill
description: Create a skill, add or change a rule in one, or simplify it so it stays short and modular. Use when asked to create, update, improve or simplify a skill.
---

# Write skill

If you orchestrate and an implementer is configured, delegate the edits (writing or changing skill files) to it through `implement-task` (skill `delegate-work`). You keep what is conversational: asking the human for the steps (Create, step 1), agreeing on decisions, and then verifying the delivery, committing and noting the CHANGELOG or plan. If you are the delegated executor, follow the steps below within your assignment.

## Create

1. **Ask for the steps.** If the human did not give them, ask them to teach you the process step by step. Write down only their specific steps; do not add your own.
2. **Generalize.** Replace concrete data (URLs, names, paths) with inputs: «I'll always give you a different page» → the step receives the page.
3. **One activity per skill.** If the steps cover two processes, propose two skills. For a full flow, a separate skill that chains the others. Splitting saves context only if the parts load at different moments: two skills that always load together, or repeat the same step skeleton, are one skill with the variants in `assets/`.
4. **Write** `<category>/<name>/SKILL.md` with the [template](assets/skill-template.md). Name in English and kebab-case: verb-noun for an activity (`scope-change`), noun for a role or a convention (`coordinator`, `testing-conventions`). Categories are in the root `README.md`. If it belongs to a stack, it goes in that stack's plugin (`plugins/<stack>/`, for example `cazul-ai-dotnet`); core and domain skills never depend on a stack.
5. **Tools.** Add the MCPs, subagents or official sites the agent needs for each step.
6. **Templates.** If the skill produces a file (report, HTML, log), create an example in `<name>/assets/`; a reply to the human with fixed parts gets a literal block in `SKILL.md`, not a prose list of its parts.
7. **Constraints.** Add explicit limits: what never to do and what to ask before (push, merge, delete, publish, spend).
8. **Register.** If the repo publishes the skills as a plugin, add the path in `.claude-plugin/plugin.json` (`skills` field). Note the change in `CHANGELOG.md` (skill `changelog-conventions`).

## Update

1. **Start from a clean tree** (`git status`) so the diff shows only this change.
2. **Read all its files** and look for who names or links it: `grep -rn "<name>" --include=*.md .`
   To add or change a rule, first search whether another skill already has it: it goes in the skill that owns the topic, and the others name it. If a term, format or status changes, search where else it is used and report the skills left out of line.
3. **Simplify:** keep the steps; delete the obvious, the repeated, and clarifications of clarifications. Prose → numbered lists; comparisons and criteria → tables.
4. **Fold** short references into `SKILL.md` and delete them as separate files.
5. **Split out** content shared with other skills (conventions, contracts) into its own skill when it is needed at a different moment (otherwise into the skill already loaded at that step), and stack-specific content inside a stack-agnostic skill into the stack's own skill. Update the links.
6. **Convert** prose guides on «how to write X» into real templates in `assets/`.
7. **Verify** with the repo's evals for the skill, if any (read the judge's fails yourself), and with the repo's validator, if it has one (in this kit, the kit validator `scripts/check-skills.ps1`: frontmatter, names, `plugin.json`, links and old terms), and look for terms out of line with other skills. Read it as a newcomer: it must make sense on its own. Report lines before/after.
8. **If you rename or move it,** update its path in `.claude-plugin/plugin.json` (if present) and note it in `CHANGELOG.md`. Renaming it breaks its users; moving it without changing the name does not (MINOR).

## Criteria

- Language: write the skill in English, including «Use when…» in the `description`. What people read follows `Docs language` (docs) and `Language` (messages to the human) (skill `ground-rules`, «Language»).
- `description`: what it does and **when to use it** («Use when…»), in one or two sentences, at most 200 characters. It decides whether the skill activates. No double quotes and never `: ` inside the text (they break the YAML).
- Imperative and direct. Nothing the agent already does by default.
- Same vocabulary as the rest of the kit: each term (states, priorities, IDs) is defined in one skill and the others name it.
- `SKILL.md` has no table of contents and stays under about 6,000 characters; a section used only sometimes goes to `assets/`, with one line in `SKILL.md` saying when to read it.
- A single `assets/` folder per skill for everything that is not `SKILL.md` (templates, examples, long references, scripts). A separate file only if it is long and used sometimes; otherwise it goes in `SKILL.md`.
- Link to another skill by name (skill `x`), not to its internal files. A rule needed at a fixed step lives in a skill already loaded at that step (in this kit, `ground-rules` and `coordinator` load every session); do not copy it into another skill.

## Constraints

- Do not invent steps the human did not ask for.
- Do not delete or move files linked from other skills without updating those links.
- Ask before changing skills other than the one being worked on.
- Do not commit, push or merge without asking permission.
