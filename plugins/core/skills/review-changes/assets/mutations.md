# Mutations

Procedure of `review-changes`, step 2.3. It runs only if the assignment asks for mutations (the `mutation_testing` table in step 1).

1. Copy the code at the reviewed SHA to a temporary folder outside the repo (`git archive` or file copy; not `git worktree`, which writes to `.git`). Restore dependencies with the repo's lockfile, without changing versions. If you cannot create the copy or write to it, do not improvise: deliver the designed mutations (file, change and the test that should catch it) for the main agent to run.
2. For each critical rule (skill `testing-conventions`, «Coverage and mutation testing»), pick one small mutation: a validation, limit, duplicate or cancellation case, or a term or the rounding of a sensitive calculation. Use the mutation tool the repo has installed; with none, recommend one or mutate by hand. Apply it with a script that keeps the line ending (skill `ground-rules`), run that rule's tests in the copy and note the result: detected, survivor (the test does not distinguish the rule), equivalent or inconclusive.
3. Delete the copy and report its path. The repo's `git status --short` must be the same as before the review.
4. A survivor is a test gap, not a bug; first rule out that the mutant is equivalent. It is a finding: blocker if the rule belongs to a criterion, otherwise a suggestion. It comes with the applied mutation and the test that should catch it.
