````markdown
<!-- Structure in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). -->
# <Project> architecture

> **Status:** <proposed / approved pending implementation / implemented>. Approval: <real source and date>. Decision: <link to the ADR (Proposed or Accepted)>.

Describes the architecture the project has and the one it aims at. The accepted decision and its alternatives are in the ADR, not here. It is the source of the `What | Where` map; `## Structure` of `.cazul/project.md` summarizes it in up to six rows.

## Components

<!-- One row per deployable or runnable part: backend, frontend, workers, scheduled jobs. -->

| Component | Responsibility | Talks to |
|---|---|---|
| <name> | <what it owns> | <component and protocol> |

## Layout

- **Repository:** <monorepo or separate repos, and why>.
- **Projects:** <one project or several per component, and what each holds>.

## Style per component

<!-- The style is chosen from the catalog in skill `design-principles`. The official source is the stack's own documentation, for the version in use (skill `coordinator`, «Tools»); a link you did not read is not a source. -->

| Component | Style | Official source | Version |
|---|---|---|---|
| <name> | <style> | <link to the author's documentation> | <version found in the repo> |

## Dependency direction

<!-- What may depend on what; a Mermaid `flowchart` if it clarifies (skill `technical-design-conventions`, «Diagrams»). -->

- <outer part> depends on <inner part>; never the reverse.

## Map

| What | Where |
|---|---|
| <kind of code, for example business rules> | <folder or project> |

## Current state and migration

<!-- Only in an existing project. Delete this section in a new one. The migration rule (new code in the target, existing code moved per module in tasks that only move files) is in skill `design-principles`. -->

- **Current:** <what the repo shows today, with evidence>.
- **Target:** <the architecture above, once reached>.

| Module | Current | Target | Status |
|---|---|---|---|
| <module> | <where it lives now> | <where it goes> | <Pending / In progress / Moved> |

---

Owner: <confirmed team or pending>. Last updated: <real edit date>.
````
