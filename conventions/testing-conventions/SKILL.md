---
name: testing-conventions
description: Write or review readable, isolated unit tests. Add the stack's testing skill if the project has one. Use when adding functionality, fixing a bug or reviewing tests.
---

# Testing conventions

Every new or changed feature is protected by meaningful unit tests. An existing test is enough if it already proves the case. No one test per method, and test count is not a quality measure.

## Steps

1. **Identify the stack:** language, versions, runner, libraries, commands and neighboring tests. Follow the repo's framework; don't infer it from the language. If there is none, propose an official, compatible one without installing it.
2. **Choose what to test:** business rules, expected errors, limits and effects whose regression matters, from the real entry point. Each case needs an input that tells the correct result from the incorrect one. For a bug, the test must fail against the old code when feasible. If something can only be tested in another layer, say so and note the gap; don't invent an artificial test. Configuration, wiring or code that only delegates has no expected value independent of the code: don't write the test first; test it where it is observable (integration or the app).
3. **Write:**
   - Separate Arrange / Act / Assert; a name that states scenario and result.
   - No loops or conditionals that hide the intent.
   - Parametrize only cases with the same rule and the same expected result.
   - Controlled data and dependencies: no full host, Docker, database, broker or network.
   - Possible data: it must respect the real contract (dates, sequences, currencies, states). To reach a limit, find a real input that reaches it; an impossible fixture tests a case that doesn't exist.
   - If several tests share the same structure, build it with a builder or a parameterized function, so each test shows only what changes.
4. **Assert what the contract says:**

   | Contract | Assert |
   |---|---|
   | Successful result | The value and its relevant properties, not just that it exists |
   | Expected error | Type or code and its consequences |
   | Collection | Contents; order and duplicates only if the contract defines them |
   | State change | The observable state after the action |
   | External effect | The dependency called (or not) with the data that matters |

   The expected value comes from an independent source: a known literal, a hand-calculated example, an example approved in the design stage (skill `design-solution`) or the specification. If the test recomputes it the same way the code does (`Assert.Equal(a + b, Add(a, b))`), it always passes and proves nothing.

   «Is not null», «does not throw» or a round trip count only if that is the contract.
5. **Run** the affected tests and widen by dependencies or risk. Respect the repo's mandatory checks.
6. **Deliver:** which behavior is now protected, the command and its result. Separate executed, reused, failed and blocked.

## Test strategy

The kit option `test_strategy` says when the tests are written. `implement-task` applies it (step 4).

| Value | Cycle |
|---|---|
| `tdd` | One criterion at a time: failing test → minimum code to pass → next criterion. Do not write all the tests first or all the code before testing |
| `after` | The same agent writes the tests when it finishes the task; they must fail without the change when feasible. A bug still starts with its red run |

## Rules

- **Doubles:** only to control a response or check an interaction that is part of the contract. Never the system under test or its internal mechanics. Real objects for DTOs and values.
- **Time and async:** controlled clock, never `sleep` or real waits to synchronize. Await the operation under test. Fix seeds, time zone and culture when they matter.
- **Cancellation:** test separately an already-cancelled token, cancellation in the middle of a wait, propagation to dependencies and that no incomplete success is recorded.
- **Shared state:** each test starts clean. A shared fixture doesn't reset itself.
- **Exceptions:** don't catch them to ignore them; use the runner's exception assertion.
- **Integration:** if it uses a real database, broker or API, it is another kind of test and needs an authorized environment and effects. A broker fake doesn't prove real consumption.

## Property-based testing

When a criterion has an invariant, a parser or a round trip, add a property test to the example cases; it doesn't replace them.

| Criterion | Example property |
|---|---|
| Invariant | For any valid input, X always holds |
| Parser | With any input it doesn't blow up, and it rejects the invalid one |
| Round trip | `decode(encode(x)) == x` |

- Use the library the repo already has (e.g. FsCheck, Hypothesis, fast-check). If there is none, recommend one in the delivery; don't install it.
- Generators respect the real data contract, as in the other tests.
- Fixed or reproducible seed: on failure, the result carries the seed or the minimal case to repeat it.

## Coverage and mutation testing

- No percentage is mandatory. An already agreed threshold (CI, acceptance) is respected: don't lower it.
- If the human asks for a numeric target, use skill `improve-test-coverage` (with the stack's coverage skill, if the project has one: `## Skills` in `project.md`); otherwise the tool the repo already has.
- A critical rule is a validation, limit, duplicate or cancellation case, and any sensitive calculation or rule approved in the design stage (skill `design-solution`). The option `mutation_testing` does not change.
- Whether the tests of a critical rule detect a change is checked with mutations: when, who and how, skill `review-changes`, step 2.3.

## Tools

- Official documentation of the runner and libraries, for the installed version.
- Stack rules: the stack's testing skill, if the project has one (`## Skills` in `project.md`).

## Constraints

- Don't modify production code, private APIs, exclusions or criteria just to make testing easier or raise coverage.
- Don't install tools or migrate test framework versions on your own.
- A blocked result is not a demonstrated defect.
