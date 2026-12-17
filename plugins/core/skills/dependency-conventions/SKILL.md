---
name: dependency-conventions
description: Decide, record, update and remove external dependencies with the human's approval. Use when a change adds, updates or removes a dependency, or needs generic capability a package may already solve.
---

# Dependency conventions

A dependency is a package, library, plugin or external resource the project starts to need. It enters the manifest and the dependency register in the same unit: a dependency in the manifest and not in the register is a decision nobody made. The agent's tools (MCP, CLIs) are not project dependencies.

## Register

- `docs/dependencies.md`, in the `Docs language` (skill `ground-rules`, «Language»), with the [template](assets/dependencies.md). People read it there, and agents look there before adding or using a dependency.
- One section per component and one row per direct dependency: version, what for, since when, where the version came from, the human's approval and its official documentation.
- If the file does not exist, create it with the first dependency a change adds and link it from the README. In an existing project, add the rows of the dependencies a change touches; do not backfill the whole manifest.

## Before building it

While scoping or designing (skills `scope-change`, `design-solution`, `start-project`), check the opposite case: the change needs generic capability that is not the project's domain (file formats, protocols, parsing, date and time math, retries, PDF or spreadsheet generation, crypto, auth flows).

1. Look first at the stack's standard library and what the project already has (Add, step 1).
2. Then the researcher (skill `delegate-work`) searches for maintained packages: 1-3 candidates with the facts of Add, step 3, each from a named, dated source.
3. Propose to the human as in Add, step 4, always with «write it in the project» as one alternative and its cost.
4. Never for domain rules. Crypto and auth are not written in the project when a maintained library exists.
5. The implementer never searches or adds on its own: it stops and asks (skill `implement-task`).

## Add

1. **Does the project already solve it?**
   - Search the manifest and the code for another library or an own helper that already does that work.
   - A second library for the same thing is two conventions: if there is one, use it.
2. **Is it worth it?**
   - A dependency is, in practice, forever.
   - A small problem is cheaper written in the project than adopted.
3. **What does it bring?** Verify it in a named, dated source (researcher role, skill `delegate-work`); never from memory.
   - The license and whether it is compatible with the project.
   - Maintenance: latest version, release frequency, open security issues.
   - Support for the runtime or framework version the project pins.
   - The weight it adds: transitive dependencies.
4. **Ask the human** (skill `coordinator`, «Interview»).
   - Each dependency with at least one alternative (another library, or writing it in the project) and the cost of each.
   - Everything the unit needs, in a single round.
   - There is no exception for «only technical». While the human has not answered, only what depends on it stops.
5. **Choose the version from the project's evidence:** lock file, manifest, centralized versions or the pinned runtime version. Never «the newest» nor the one on this machine.
6. **Write it in the register** with its version, what for, since when, where the version came from and the human's approval.
   - If it was expensive to decide or was discussed, an ADR too (skill `documentation-conventions`).
7. **Install it** only after the human's yes: skill `implement-task` does it, in the unit that needs it.

## Update

- First read what changed between the two versions: release notes or changelog.
- Run what covers the code that uses it, not only the build.
- A major version is a unit of its own.
- Report a known vulnerability with what it affects, even if there is no fix.
- Update its row in the register in the same unit.

## Remove

- First the usage, then the dependency and last its row in the register, including text references.
- Copying a library's code to avoid adding it is adopting it without updates or record: it is a decision with its reason written, and the human takes it.

## Done when

- Someone can say six months from now why it is there and what removing it costs.
- The human confirmed it and the register has its version, what for, since when and where the version came from.
- Manifest changes unrelated to the dependency were reported.

## Constraints

- Do not install, update or remove a dependency without the human's yes; unattended mode never approves one, it stops (skill `workflow-conventions`, «Unattended mode»).
- Do not register the agent's tools (MCP, CLIs).
