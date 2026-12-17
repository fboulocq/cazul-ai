<!--
Rules (delete this comment on delivery):
- Created with the first review of a plan that records it. File: review.md, in the plan folder; linked from `Review` of the stage (`review.md#s01--round-1`); an old-format plan also links it from `Status`.
- One section per round of common review (`## S01 — round N`), newest on top, below **Plan:**. Sections are not rewritten: when fixing, the next round is another section.
- The adversarial review has its own section (`## Adversarial review`); it is written once, when the plan ends.
- Terms: blocker / suggestion and IDs `F01` of the common review, skill review-changes; `A01`, states and severity of the adversarial review, skill workflow-conventions.
- Surprises, decisions with options, measurements and red runs go to log.md.
- Delete the sections that do not apply; leave no placeholders.
-->

# Review — <Plan title>

- **Plan:** [plan.md](plan.md)

## Adversarial review

- **Reviewers:** <tool · model · effort>, <…> · **Judge:** <tool · model · effort>
- **Judge's verdict:** <one-line summary>
- **Human's choice:** <IDs to fix> — YYYY-MM-DD

| ID | Scenario | Why the tests do not catch it | Test that would catch it | Confidence | Severity | State |
|---|---|---|---|---|---|---|
| A01 | <input or sequence that breaks> | <what the tests do not cover> | <proposed red test> | medium | high | probable |

- **Final state:** <A01 confirmed → fixed in `<sha>`; A02 discarded: <reason>>

## S01 — round 1

- **What happened:** `<base sha>..<sha>` · <reviewer: tool · model · effort> · <no blockers | N blockers>
- **Impact:** <which criterion or stage it affects>

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Blocker | `path/file:42` | <what is there and where it was seen> | <what happens if it stays> | <test or change that closes it> | Open |
