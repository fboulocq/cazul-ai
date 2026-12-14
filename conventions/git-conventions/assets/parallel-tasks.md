# Parallel tasks

Only with `parallel_implementers` above 1 (skill `delegate-work`, step 4). The orchestrator does all of this; the executor works in the worktree it receives.

1. One worktree and one branch per task, off the plan branch: `git worktree add ../<repo>-t09 -b <plan-branch>-t09 <plan-branch>`. Never `<plan-branch>/t09`: it cannot coexist with the ref `<plan-branch>`.
2. The executor does not commit; the orchestrator commits only the task's change in that worktree, as in `Commit`. The plan marks (index `[x]`, `Implemented`, `state.md`) go on the plan branch after each merge, so two merges do not conflict on them.
3. When the task is done, merge from the plan branch's tree, one task at a time: `git merge --no-ff <plan-branch>-t09`. On a conflict, `git merge --abort` and ask the human.
4. Then clean up: `git worktree remove ../<repo>-t09` and `git branch -d <plan-branch>-t09`. First stop and remove that worktree's containers (`down` for its own project name), never the main tree's containers or volumes.

Shared resources. Worktrees on one machine share its database server and ports, and a compose tool names its project after the folder, so tasks fight for the same ports and data (flaky timeouts, connections terminated by another task's reset):

1. Before creating the worktrees, create the shared infrastructure first (database, ports, caches, queues). What each task only uses, and the shared plumbing that goes first, is in skill `delegate-work`, step 4.
2. Give each worktree its own database (or its own test schema or database name) and its own ports, set per worktree (an uncommitted env or override file, an explicit project name per worktree). Never point two worktrees at the same database.
3. If the tasks must share one database, the orchestrator tells each executor to run tests with a limited number of workers (one, if the suite resets data).
