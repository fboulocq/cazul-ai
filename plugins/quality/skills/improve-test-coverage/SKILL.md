---
name: improve-test-coverage
description: Measure test coverage, raise it to a requested target or verify a threshold in CI, in any stack. Use when asked to measure coverage, reach a percentage or check a coverage gate.
---

# Improve test coverage

The percentage is a signal, not the goal: a test with no assertions covers lines and protects nothing. No percentage is mandatory, an agreed threshold is not lowered, and production code is not changed to raise the number (skill `testing-conventions`, «Coverage and mutation testing» and «Constraints»). Whether the tests detect a change is mutation testing (skill `review-changes`, step 2.3).

## Steps

1. **Choose the mode.** Without permission to change anything, only measure.

   | Mode | Does | Needs |
   |---|---|---|
   | Measure | Inspects and measures | Reading and running the unit tests |
   | Improve | Adds tests within an approved scope | Authorization (skill `implement-task`) |
   | Threshold | Checks a threshold and proposes the CI gate | Explicit permission to touch the pipeline |

2. **Define what the number means:**

   | Variant | Denominator | Does not represent |
   |---|---|---|
   | Global lines | Instrumentable lines of the chosen production modules | The quality of the assertions |
   | Per module | Lines of the named module | The rest of the repo |
   | New code | Lines of the agreed diff | Inherited code. Cross the diff with the report: the global rate does not work |
   | Branches | Branches the tool reports | Line coverage |

   Also fix: unit tests only or integration too, current exclusions and the base SHA. If they asked for unit tests, adding end-to-end tests to inflate the number breaks the request.
3. **Find the real tooling:** language version, runner, coverage tool already configured, report format and CI gates. Read the repo's own commands and the tool's official documentation for the installed version. If no coverage tool is available, the result is «not measured»: do not add packages or tools without permission (skill `testing-conventions`, «Constraints»).
4. **Measure the baseline:** command, SHA, report, filters, covered and instrumentable counts. For several projects add covered and instrumentable counts without duplicating modules; never average percentages. Read the report rather than only its headline: see which files and branches are uncovered.
5. **Prioritize the gaps** by value, not by easy lines:
   1. Public contracts and entry points: normal cases and expected errors.
   2. Validation, limits, authorization, duplicates, cancellation and state changes.
   3. Transactions, effects, messages and retries.
   4. Transformations and mappings that can fail silently.
   5. Trivial code, only with real risk.
6. **Improve** (Improve mode) with `testing-conventions` and the stack's testing skill if the project has one (`## Skills` in `project.md`): one coherent block of tests, the affected tests, then measure again with the same tool and filters. Continue while progress is useful; stop at the target, with no progress or without permission. If reaching it needs production changes, that is a separate proposal (skill `scope-change`), never a side effect.
7. **Deliver** a baseline-versus-final table, with the fields of the [example](assets/report-example.md) (its numbers are illustrative). Also: SHAs, commands, scope, exclusions, which behaviors the new tests protect and which gap remains. Result: target reached, not reached or not measured. With a plan, the evidence goes to the criterion (skill `implement-task`); without one, in the chat.

## Threshold in CI

- Global, per module and new code are different policies. Show the baseline before enabling a gate that would break the pipeline.
- If CI is centralized (a hosted pipeline or a quality server), check who controls the quality gate and whether it uses the runner's coverage. Propose the configuration; do not promise it can be enabled from the repo.
- Do not commit raw coverage output, binaries or bulky HTML reports.

## Constraints

- Do not exclude hard classes, error branches or production files to raise the number; a new exclusion changes the denominator and needs approval.
- Do not mock the system under test (skill `testing-conventions`, «Rules»).
- Do not invent percentages: without a comparable measurement, «not measured».
- Do not run tests that touch real data or services without permission (skill `verify-running-app`, step 4).
