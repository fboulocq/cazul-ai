---
name: design-solution
description: Design the glossary, data model, contracts and sensitive calculations of a change with the human, piece by piece, before code. Use when a change touches entities, data, contracts or a sensitive rule.
---

# Design solution

Agree and document the glossary, the data model, the contracts and the sensitive calculations and rules before the plan's tasks, so the model is decided and not inferred from the code. Called by `scope-change` (between the interview and the prototype) and by `start-project` (for the whole first delivery).

## Steps

1. **Read the mode:** `${user_config.design_stage}` (default `guided`).

   | Value | What it does |
   |---|---|
   | `guided` | Piece by piece: draft one, the human approves it, then the next |
   | `proposed` | The full draft of the four pieces at once, with the tensions marked, for one round of approval |
   | `off` | The stage is not run |

   The human can also ask to skip the design for one change, in any words: the stage is not run. With `off` or a skip, the Technical Design is still offered as `technical-design-conventions` says.

   Run it only if the change creates or modifies entities, stored data, contracts or a sensitive calculation or rule. If it touches none, say so in one line and skip it. If it touches only a calculation or rule, run only the fourth piece.

   If the change also creates a component or changes a boundary between components, design that part first, before the four pieces (not when `start-project` called this skill): propose where it goes with options and a recommendation (skill `design-principles`, «Structure»), and once approved record it in `docs/technical-design/architecture.md` (skill `technical-design-conventions`, «Architecture»), with an ADR in state `Proposed` if it is hard to reverse (skill `documentation-conventions`).
2. **Read what exists** (researcher, skill `delegate-work`; for generic capability the design needs, also skill `dependency-conventions`, «Before building it»): glossary, `docs/technical-design/data-model.md`, `docs/contracts/`, the code's entities and contracts, and which of them the change touches. In a repo with no such documents, design only what the change touches; do not document the rest. In a new project, design the whole first delivery.
3. **Draft the pieces in this order.** Each depends on the one before; where and how each is written is in skill `technical-design-conventions` (Domain glossary; Data model and contracts):
   1. **Glossary and entities:** domain terms and the entities with their relationships. Clashes or two names for one thing go to the human (skill `coordinator`, «Interview»).
   2. **Logical data model:** `docs/technical-design/data-model.md`, with neutral, precise types that serve any stack. Agree the delete behavior of each relationship (skill `domain-modeling-conventions`, step 3). If there is a database, present it with a draft ERD in the chat, before approval: only the entities the change touches and their direct neighbors, the new or changed ones marked as a proposal (`Payment["Payment (new)"]`); format by where it is read, skill `technical-design-conventions`, «Diagrams».
   3. **Contracts:** `docs/contracts/`, written and approved before the code.
   4. **Sensitive calculations and rules:** `docs/technical-design/rules.md`, one section per rule with its formula, rounding, data and worked examples with their result (skill `technical-design-conventions`, «Rules and calculations»). Sensitive means a wrong result costs money, time, access or data. These categories point to the skill that already covers them; do not restate it:

      | Category | Skill |
      |---|---|
      | Money, taxes, rounding, fees | The rule itself; where it lives in code, `domain-modeling-conventions` |
      | Dates, deadlines, time zones | The domain skill, if installed (skill `coordinator`, domain map) |
      | Permissions | `security-baseline` (AUZ-01) |
      | Irreversible data | The domain skills, if installed (skill `coordinator`, domain map) |
      | Anything else the human marks | The human decides |
4. **Agree each piece** with the interview rules (skill `coordinator`, «Interview») (rounds, obvious items as an assumptions block, answers saved):
   - Formulas and worked examples never go in an `Assumptions` block: each one is its own question, and the human approves it by itself.
   - `guided`: one piece per round; do not draft the next until the human approves the current one.
   - `proposed`: one full draft with the tensions marked (what the code, the glossary or another piece contradicts); the human approves or corrects piece by piece, and each formula and example one by one.
5. **Write the approved pieces** in their documents. Approving the data piece counts as the human's yes to the Technical Design (skill `technical-design-conventions`).
6. **Link from the plan** what the change adds or changes; do not copy it into the plan. The approved examples become criteria (skill `scope-change`, step 9).

## Constraints

- Do not write code or run migrations: this is design.
- Do not document what the change does not touch.
- A piece the human did not approve is not written as decided.
