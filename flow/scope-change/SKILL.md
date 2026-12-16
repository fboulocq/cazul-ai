---
name: scope-change
description: Investigate and scope a change in an existing app until it has verifiable scope and a risk level. Use when asked to analyze, scope or plan a change; for the interview, interview-decisions.
---

# Scope change

Types, risk, statuses and plan checker: skill `workflow-conventions`; plan format, estimates and templates: skill `plan-conventions`.

## Steps

1. **Investigate the change.** If the goal is unclear, first the outcome question (skill `interview-decisions`, «Outcome first»). Affected flow, consumers and tests. Separate facts, hypotheses and suggested solutions. If the investigation is broad (criterion in the skill `delegate-work`, «Research»), delegate it to the researcher. If `.cazul/project.md` has a `Backlog` file, read it for items the change overlaps (skill `documentation-conventions`, «Backlog»).
2. **Identify the type** (BUG, FEATURE, CHANGE, REFACTOR…) with the skill `workflow-conventions`. If it is a BUG and the cause is unknown, use the skill `diagnose-bug` first; the fix is scoped from its diagnosis.
3. **Load the skills** from `## Skills` in `.cazul/project.md` whose `When` covers the change. Without `project.md`, those in the session that match by description.
4. **List the tensions, then interview.** Before the first round, the researcher (skill `delegate-work`) lists the tensions in the `Tensions` section of its report: premises the change rests on that the reference code contradicts, kit rules and controls it collides with, new public surfaces and how they can be abused, a mockup against the rules, and risks that would be deferred. Then interview with the skill `interview-decisions`, starting from that list, about what the type calls for and what changes scope, behavior, acceptance or security. Depth depends on risk (step 7): estimate it beforehand and correct it if the answers change it. If the change touches an exposed surface (public, accounts, internal), also ask about its exposure (skill `security-baseline`). If the change needs a new dependency, removes one or moves one to a new major version, that is an interview question (skill `dependency-conventions`). If it needs generic capability a package may already solve, the researcher also looks for one (skill `dependency-conventions`, «Before building it»).
5. **Design the solution if the data, contracts or a sensitive rule change.** If the change creates or modifies entities, stored data, contracts or a sensitive calculation or rule, use the skill `design-solution`, which reads the mode and decides whether the stage runs (its step 1). What it agrees goes into the plan's `Solution` as links. If the change creates a component or changes a boundary, it derives that part to `start-project` (existing-app path).
6. **Prototype if the look or use changes.** If the change defines or changes how the app looks or how a screen is used (visual direction, new screens, a redesign of a flow), a cheap prototype is built and approved before classifying the risk or estimating, since it changes the scope. A minor tweak to an existing screen needs none.
   - Static and throwaway: it does not touch the app's code and lives in the plan folder (e.g. `docs/plans/<plan>/prototype/`) as proposal documentation.
   - Small first: one or two key screens, 2-3 directions when the look is open, checked at mobile and desktop widths. More screens only if the human asks.
   - The implementer builds it (skill `delegate-work`): you write no code.
   - Record the human's choice as a decision (skill `interview-decisions`). No real screen is implemented until they approve it.
7. **Classify the risk** (Low / Moderate / Critical) with the skill `workflow-conventions`.
8. **Estimate and choose the mode.**
   - With Low risk there is no estimate: the mode is Direct, which does not depend on size.
   - With Moderate or Critical risk, draft the tasks vertical (skill `plan-conventions`, «Plan and log») and delegate the estimate to the researcher (skill `delegate-work`), always, however small the code; you do not estimate it yourself: per task, the `file:line` to touch and what changes there, checks to run and tokens. A task whose result decides the next ones is a discovery: `open (discovery) · budget <N>k`.
   - The researcher first reads «Estimate vs actual» and «Surprises and lessons» of the repo's last 3 closed `summary.md` and «Learnings» in `.cazul/project.md`. From them it sets the floor (skill `plan-conventions`, «Plan and log»); with no history it says so. It also reads the per-kind factors in «Learnings» and applies each one to every task of that kind, not to a stage size line. A task that exceeds the cap in the skill `plan-conventions` is split.
   - With that size, choose the mode using the tree in «Plan and log» of the skill `plan-conventions`. With unattended mode on in the project (skill `workflow-conventions`, «Unattended mode»), recommend One pass: the human approves every stage with its criteria and tasks at once and the plan can run alone. If the change is too uncertain and stays Staged, say it will stop at each stage round.
9. **Write the criteria.** The worked examples approved in the design stage become criteria, each with its result. The controls of `security-baseline` and of `observability-baseline` that apply to the exposure become criteria. When writing each `Tested in`, ask yourself whether that case can be provoked in the test environment and whether it touches the human's configuration. If it cannot be provoked, decide before approval: accepted limit, another environment or a real case. If it touches their configuration, ask for permission or a separate environment before approval (skill `verify-running-app`, step 4).
10. **Deliver according to the mode.**
   - **Direct.** Leave in the chat: need, evidence inspected, scope/exclusions, observable result and tests. No plan.
   - **With a plan (minimal plan, one pass or staged).** Build the plan with the template and rules of the skill `plan-conventions` and declare the `Mode`:
     - For the `Solution`, decide how much design to invest with the skill `design-principles`.
     - Check each technical decision in the `Solution` against the official documentation for the real version (skill `coordinator` identifies the source per component) and cite it.
     - With tasks in One pass or Staged, write one file per task from the task template (skill `plan-conventions`), with the step 8 estimate copied: the range into its `Estimate` and the locations into its `Where`; in `plan.md`, the index line per task and the `Size` table. A minimal plan's task is a file too.
     - If the repo has `docs/technical-design/` and a task changes a process, an entity, or a component or boundary, that task includes updating the Technical Design and `architecture.md` (same commit, skill `implement-task`, step 3), not a final task.
     - In `Staged`, the criteria of future stages can stay rough; they are scoped with the stage round when you reach it (skill `interview-decisions`, «Stage round»).
     - If the plan takes a backlog item, note its ID in the plan so `close-task` deletes it (skill `documentation-conventions`, «Backlog»).
     - Run the plan checker (skill `workflow-conventions`) and ask for approval of the scope, showing the task list with each task's size (`Estimate`) and the total. Do it only after steps 11 and 12: the same request carries the ADR proposal and the Technical Design offer when they apply.
11. **ADR if applicable.** Propose it when the skill `documentation-conventions` («ADR») calls for one. Present impact and recommendation before writing it. Alternatives and trade-offs live only in the ADR; the plan links it.
12. **Offer the Technical Design.** If the repo has no `docs/technical-design/` nor `declined` noted in `.cazul/project.md`, and the plan touches a process or persistence or takes the backlog item of a `later`, offer it as a separate question in the approval request, following the skill `technical-design-conventions` («Technical Design»): it says when the design stage's approval counts as the yes, that it is always offered otherwise, and how «not now» (`later`) and «never» (`declined`) are noted. If they accept, creating it is a task in the plan.

## Constraints

- During discovery do not modify code, tests, dependencies, configuration or Git; only the proposal documentation (the step 6 prototype is one) and the temporary probes of the skill `diagnose-bug`.
- Do not rewrite an accepted ADR; if the change contradicts it, propose a superseding one.
