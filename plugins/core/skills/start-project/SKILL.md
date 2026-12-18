---
name: start-project
description: Define a new application, compare architectures, build the plan and create the minimal runnable base. For an existing app, scope-change. Use when the project does not exist or lacks an architecture.
---

# Start project

Two phases: **discover** (no code) and **create the base** (only with approval). The first reply opens, before any question or setup note, with: "first I prepare the proposal and the plan; with your approval I generate the base".

## Phase 1 — Discover

1. **Recognize.** Review the folder: code, contracts, CI, technology already chosen. If an app already exists, this is not a new project: use `scope-change` (a new component or boundary in a change is designed by `design-solution`). One exception: an app with no architecture or with drift. Propose a target and a gradual migration (skill `design-principles`, «Structure»), without regenerating anything, and fill «Current state and migration» in `architecture.md`; run steps 3 and 5 only for that, then the architecture and ADR items of step 6; skip the rest.
2. **Interview** with the interview (skill `coordinator`, «Interview»), at most 5 asks per round, each one decision with options and your recommendation (never an open question bundling several asks); on the first turn the memory-setup line and any settings note count as one ask, so at most 4 numbered questions, and nothing is asked outside them and that line (no trailing «also»; the rest waits for the next round): first the topics the others depend on (usually Value, Users, Data), the rest in later rounds. Topics for a new app:

   | Topic | Question | What it decides |
   |---|---|---|
   | Value | Which flow must work in the first delivery? | Scope of the first stage |
   | Users | Mobile app, web, API between systems, events or scheduled job? | Platform and way of running |
   | Data | What information cannot be lost or duplicated? | Consistency and storage |
   | Load | How much volume do we expect, and how sure are we? | Measure first or size up |
   | Failures | What happens if the database, the queue or a third party does not respond? | Retries and traceability |
   | Team | How many teams maintain and deploy it? | Modules and deployment |
   | Environment | Where is it deployed, with what CI, network and budget? | Infrastructure |
   | Exposure and security | Which parts are public, which need an account, which are internal? How do people sign in, who administers it, does it hold personal data? | Exposure and level of the baseline (skill `security-baseline`) |

   - Ask in the words of the person answering: "which phones does it have to support?", not "what minSdk?".
   - If the answer is "I don't know", propose a hypothesis marked as such, or a reversible option.
   - With no data, write `Pending estimate`; do not invent volumes or SLAs.
3. **Consult the official documentation** of the stack, for the real version (documentation MCP or web tool if there is one). If the source cannot be read, write `Source: pending — not consulted` and list it as open; never cite from memory. If several components or versions need checking, delegate the lookup to the researcher (skill `delegate-work`, «Research»), who returns the version and the links it read; verify them. If the stack is not chosen, compare from the requirements. A reference project is a precedent, not a decision.
4. **Compare 2 to 3 alternatives** that solve the same requirements:

   | Option | Fits when | Costs |
   |---|---|---|
   | Mobile or desktop app | Local or device use | Distribution, permissions, lifecycle |
   | Web | Access from a browser | Rendering, accessibility, state |
   | Simple API | Few flows, small team | Little at the start; watch for logic in endpoints |
   | Modular monolith | Clear modules, one deployment | Discipline at internal boundaries |
   | Worker | Queues or tasks without HTTP | Safe shutdown, idempotency, retries |
   | Web + queue + worker | Fast intake and heavy work apart | Duplicates, consistency, monitoring |
   | Microservices | Truly independent teams and deployments | Network, distributed data, operations |

   Deliver a table `Alternative | Pros | Cons | Requirement that decides it | Recommended / discarded`, with no invented scores. Recommend the minimum sufficient one (skill `design-principles`).
5. **Propose the internal organization** as three separate proposals: **backend**, **frontend** (only if there is a user interface) and **layout** (one project or several, monorepo or separate repos). Each is a table `Alternative | Pros | Cons | Requirement that decides it | Recommended / discarded` with 2 to 3 rows from the catalog of styles of `design-principles`, even when the stack is already chosen: the stack does not decide the internal style, and a single row is not a proposal. Each cites the stack's official source for its real version, or `Source: pending — not consulted` (step 3). Present them in the same answer as step 6; the human approves each one.
6. **Propose for approval:**
   - **Design:** before the plan, use the skill `design-solution` for the whole first delivery (glossary, data model and contracts); it decides whether the stage runs (its step 1). Link what it agrees from the plan.
   - **Prototype:** if the app has a user interface, the prototype of `scope-change`, step 6, goes before the proposal is approved.
   - **Plan** with the template of the skill `workflow-conventions`. All known stages, ordered by dependencies; the first is the runnable base. The controls of `security-baseline` and of `observability-baseline` that apply to the exposure go in as criteria. Detail only the next one; the others, one line each.
   - **Architecture:** approving the proposals is the yes to write `docs/technical-design/architecture.md` (skill `technical-design-conventions`, «Architecture»). `## Structure` in `.cazul/project.md` summarizes it, in the same commit.
   - **ADR** for the architecture and whatever is hard to reverse (skill `documentation-conventions`), in state `Proposed`; `architecture.md` links it.
   - **Technical Design:** load skill `technical-design-conventions` (Skill tool) and follow its offer rule («Technical Design»).
   - **Base stage:** what is created, which dependencies (each one decided with skill `dependency-conventions`), which commands and what is *not* created yet; it includes the controls of `security-baseline` and of `observability-baseline` that apply to the base.

   Approving the design does not authorize creating code: the base stage must be approved too (it can be in the same answer).

## Phase 2 — Create the base

7. **Check the authorization** of the stage: files, dependencies, commands and effects. If something is missing, ask only about that. With no repository, ask before `git init`.
8. **Delegate the base** like any other stage: skill `implement-task`, by the implementer (skill `delegate-work`). You do not write it yourself. The assignment asks for the minimum runnable, created with the stack's official commands (e.g. `dotnet new`, `npm create`) and their dependency registries:
   - Entry point and the fewest projects or modules that can be justified.
   - Tests for startup and for the first behavior (skill `testing-conventions`).
   - Configuration without secrets, `.gitignore` and a README that says how to start it.
9. **Verify** what it delivers (skill `delegate-work`, step 6): restore, build, tests and local startup. Compiling is not running. If starting has effects (database, queues), verify it in the running app.
10. **Follow the plan** as in `implement-task`: local commit on the task branch, criteria with their evidence, and the verified commands in `.cazul/project.md` (skill `coordinator`). Once the stack is chosen, the repo's plugins are set per skill `sync-setup`, «Plugins». Review according to risk; the following stages continue with `implement-task`.

## Constraints

- In phase 1, only proposal documents (`architecture.md` among them): no code, dependencies, Docker, migrations or services.
- Do not add anything "just in case" (ORM, queues, cache, containers, advanced observability): each piece enters when a requirement asks for it (skill `design-principles`), through `scope-change`. The exception is the floor: the applicable controls of `security-baseline` and `observability-baseline` are a requirement of every app, not an extra.
- Do not invent requirements, metrics, versions or approvals.
