# Coverage and mutation testing

Part of skill `testing-conventions`, «Coverage and mutation testing».

- No percentage is mandatory. An already agreed threshold (CI, acceptance) is respected: don't lower it.
- If the human asks for a numeric target, measure it with the project's coverage tooling (with the stack's coverage skill, if the project has one: `## Skills` in `project.md`); otherwise the tool the repo already has.
- A critical rule is a validation, limit, duplicate or cancellation case, and any sensitive calculation or rule approved in the design stage (skill `design-solution`). The option `mutation_testing` does not change.
- Whether the tests of a critical rule detect a change is checked with mutations: when, who and how, skill `review-changes`, step 2.3.
