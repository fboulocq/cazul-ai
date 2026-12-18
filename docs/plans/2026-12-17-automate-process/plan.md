# Turn a person's work process into skills

## Status

- **Status:** In progress
- **Type · Risk · Mode:** FEATURE · Moderate · One pass
- **Created · Approved · Closed · Updated:** 2026-12-17 · 2026-12-17 — chat · — · 2026-12-17
- **Origin:** [automate-process idea](../../../.cazul/research/automate-process.md)
- **Summary:** —

## Problem

People automate repetitive work processes by explaining them to `write-skill` by hand, one skill at a time. The human did it for «move orders from production to development» (connect, find the extract, copy with SQL scripts, run the job, check the database) and is now doing it for a colleague's process. Nothing in the kit asks the right questions, marks the risky steps or tries the result with the person.

**Found while investigating:**

- No kit surveyed helps turn a work process into skills (`.cazul/research/kit-rethink.md`).
- `write-skill` already writes and simplifies skills (`plugins/automation/skills/write-skill`); it does not interview about a process or test it.

## Solution

- New skill `automate-process` in `cazul-ai-automation` (`plugins/automation/skills/automate-process`):
  1. Interview the person: steps as done today, inputs and outputs, systems touched, frequency, who asks for it.
  2. Mark the risky steps: production read-only, confirm before writing anywhere else, credentials never inside the skill.
  3. Agree the closing check that proves it worked, and the output template: what the person sees at the end, instead of the raw detail of every step.
  4. Look at what exists (the person's skills, MCPs, scripts) and propose the split: one skill, several chained, or one that orchestrates others.
  5. Hand the writing to `write-skill`, with assets (scripts, the output template, the check).
  6. Try it once with the person, in development or dry, and adjust.
- An eval case for it, and its row in the docs.

## Decisions

- ✅ `automate-process` interviews, marks risks and decides the split; writing goes to `write-skill` — because each rule lives in one skill — human, 2026-12-17
- ✅ Generated skills go to the person's global skills (`~/.claude/skills/`) by default — because the processes are the person's work, across repos — human, 2026-12-17
- ✅ A trial run with the person is mandatory before the skill counts as done — because an untried skill touching databases is a risk — human, 2026-12-17
- ✅ Any repetitive process doable with the available tools, not only software — because it is what no other kit covers — human, 2026-12-17
- ✅ Production is read-only, writing elsewhere is confirmed, credentials never go in the skill — because these steps touch real systems — human, 2026-12-17
- ✅ Every generated process ends with a check that proves it worked and an output template agreed with the person — because the person may not want the raw detail of what ran — human, 2026-12-17

## Stages

### S01 — A described process becomes agreed, tested skills

- **Review:** round 1 · no blockers, F02 F04 F05 F06 F08 applied → [review](review.md#s01--round-1)

- [x] **AC01 — Interview and split before writing**
  When a person describes a work process to automate → The system must ask about steps, inputs, outputs, systems and frequency, mark the risky steps and propose the skill split with the closing check and the output template → And it must write no skill before the person agrees.
  Tested in eval case `automate-process-orders` (`plugins/core/evals`, run on core + automation) · Evidence: run 64b 100% (3/3), run 64 75% before the Assumptions fix · commit `50f888d`

- [ ] **AC02 — Writing and trial**
  When the person approves the split → The system must write the skills with `write-skill` in `~/.claude/skills/` unless the person picks another place → And run them once with the person, in development or dry, before calling them done.
  Tested in reading the skill against its steps (no eval: it writes outside the sandbox)

- [x] **AC03 — Discoverable**
  When a reader looks at the automation domain → The system must list `automate-process` in the plugin manifest, `docs/skills.md` and `CHANGELOG.md` → And `coordinator`'s domain map routes «automate a process» to `cazul-ai-automation`.
  Tested in `scripts/check-skills.ps1` · Evidence: «✔ 39 skills without problems», rows in `docs/skills.md`, `domains.md`, CHANGELOG · commit `50f888d`

- [x] [T01 — Write the automate-process skill](tasks/T01-write-the-automate-process-skill.md) · 50k / 60-100k
- [x] [T02 — Eval case for automate-process](tasks/T02-eval-case-for-automate-process.md) · 25k / 30-50k
- [x] [T03 — Register and document it](tasks/T03-register-and-document-it.md) · 5k / 30-50k

## Size

| Concept | Tokens |
|---|---|
| Tasks | 120-200k |
| Reviews | 40-80k |
| Orchestrator and runs | 40-60k |
| Reserve | 30-50k |
| Total | 230-390k |

The eval case runs apart: about 0.5-1M cache tokens for 3 runs. The reserve covers a second round on the skill text.

## Risks

- **It overlaps `write-skill`:** `automate-process` never writes skill files itself; it calls `write-skill`.
- **A generated skill touches production:** the read-only and confirm rules go in the skill and in each generated one; the trial runs in development or dry.

## Out of scope

- Running the process on a schedule (cron, CI) — another need; the person can schedule the skill afterwards.
- Building MCPs or connectors the process lacks — the skill names what is missing and stops.
