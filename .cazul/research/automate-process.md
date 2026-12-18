# Idea: `automate-process` (automation domain)

- **Status:** idea kept for a later plan (human, 2026-12-17). Backlog: BL-10.
- **Origin:** the human automates repetitive work processes at their job with `write-skill` and wants the kit to help anyone do it.

## The problem

Teams are moving repetitive processes to automation. Today the human does it by hand with `write-skill`: they explain the process, then shape one or several skills with assets.

Real example (generalized): «move orders from production to development».

1. Connect to the production database.
2. Find the extraction for that moment.
3. Copy it to development with the SQL scripts.
4. Run the automatic process (a job).
5. Check the database.

It became several chained skills. The human is now automating a colleague's process the same way.

## What the skill would do

1. **Understand the process.** Interview the person on the steps as done today, inputs and outputs, systems touched, frequency, and who asks for it.
2. **Mark the risky steps.** Production read-only, confirm before writing elsewhere, credentials never inside the skill, and the check that proves it worked.
3. **See what exists.** Look at the user's skills, MCPs and scripts, then decide between one skill, several chained ones, or one that orchestrates others.
4. **Write them with `write-skill`.** Include assets: SQL scripts, templates, a verification checklist.
5. **Try them once with the person.** Dry run or in development, then adjust.

## Why it matters

No other kit surveyed (`.cazul/research/kit-rethink.md`) helps turn a person's work process into skills. It is useful beyond software teams.

## Where it goes

- Domain plugin `cazul-ai-automation`, with `write-skill` and `retrospective`. It replaces «authoring» in the [core and domains plan](../../docs/plans/2026-12-17-core-and-domains/plan.md).
- It needs its own plan:
  - an interview with the human on how they automate today;
  - the skill design;
  - an eval case (a described process → proposes the skill split, marks the risky steps, writes nothing before agreement).
