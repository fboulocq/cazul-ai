---
name: datetime-conventions
description: Rules for code that depends on the current time, converts zones, stores dates or schedules by clock time. Use when a change reads the clock, converts zones, stores dates or schedules.
---

# Date and time conventions

Stack-agnostic. The stack's own skill says which types and APIs implement each rule. Before choosing, read what the repo already has: its clock, how dates are stored and serialized, and what each field means. Respect existing contracts: this skill does not start a global migration.

## Steps

1. **Read the clock through one injectable boundary.**
   - Logic never reads the system clock directly (current time, "now", "today"). It receives a clock. Reuse the one the repo has; do not add a parallel one. Why the clock is a boundary: skill `design-principles`.
   - Keep three things apart: a business wall-clock time, an instant, and a duration. Measure durations with a monotonic counter; subtracting wall-clock readings breaks when the clock is adjusted.
   - For related decisions, read the instant once and derive everything from it; two reads are not atomic.
   - A frozen clock does not drive timers or waits: inject the same clock wherever timers exist.
2. **Make the business zone explicit.**
   - It comes from configuration or the contract, and can vary per customer. Do not pick one city for everyone.
   - The server's local zone is only a documented fallback, since it is not the user's zone. A configured zone ID that is invalid fails; it does not fall back.
   - Zone IDs differ between operating systems and runtimes: validate the ID on the target system when the app starts.
   - A wall-clock time received without an instant can be nonexistent (clocks skip forward) or ambiguous (clocks repeat). Detect both and apply the policy agreed with the human; do not guess.
3. **Decide what each date stores.**

   | Data | Store |
   |---|---|
   | Technical instant (audit, events, expiry) | The instant, in UTC |
   | Business wall-clock time (appointment, opening hour) | The local time plus the zone, by contract or in another field |
   | Date without time (birthday, due date) | A date-only type, not midnight of some zone |
   | Time of day | A time-only type |
   | Duration | A duration type or a count with its unit in the name |

   - An offset is not a zone: it does not know future rule changes. Keep the offset only when the contract needs it.
   - Creation, update and deletion stamps come from the injected clock. They are instants (UTC); do not infer that from the field name.
4. **Convert deliberately.**
   - Convert from an instant to a zone to display or to decide a business day; convert back only with the zone stated.
   - A conversion result has a type and a label: not every non-UTC value is UTC. Relabeling a value is not converting it; never mark an unknown origin as UTC.
   - Dropping the offset of a value is not the same as converting it to UTC.
5. **Persist and transport with a declared meaning.**
   - Declare for each column and field whether it is UTC or wall-clock time, and its precision. The column type may not keep the offset or the label: when reading, restore UTC only where the contract says the column is UTC.
   - JSON and other formats: an instant carries its UTC marker; a wall-clock time needs its zone by contract or in another field, never a false UTC marker.
   - Do not change existing contracts or stored data in passing.
6. **Schedule by clock time.** Zone, nonexistent or repeated hours, missed turns and having no next occurrence belong to skill `background-jobs-conventions`, step 5. Here, only the shared rule: compute the next run from an instant and an explicit zone.
7. **Test** with skill `testing-conventions` (it fixes the clock). Cover:

   | Case | Why |
   |---|---|
   | Fixed instant | Results do not depend on the real clock |
   | Day change | Midnight in the business zone is not midnight in UTC |
   | Zone different from the host's | The test machine's zone must not matter |
   | Non-UTC input | Conversions are not relabels |
   | Daylight saving changes | The nonexistent and the repeated hour |

   For a database or API, a round trip with the real driver and serializer; an in-memory test does not prove it.

## Tools

The author's official documentation of the stack's date, zone, clock and test-clock APIs in the installed version (skill `coordinator`, «Tools»), and the repo's CRON library for the next occurrence.

## Constraints

- Do not add a package (clock, test clock, date library) without a need and the human's yes (skill `dependency-conventions`).
- Do not claim support for an operating system, database or scheduler you did not check.
- Do not change a stored or published date format without a decision (skill `coordinator`, «Interview»).
