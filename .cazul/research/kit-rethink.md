# Research: rethinking the kit (what is core, what is noise)

- **Question:** which of the 37 skills carry the measured value, what Sonnet already does alone, and how the kit compares with other public kits.
- **Sources:** `evals/RUNS.md` (runs 1-51, Sonnet), skill sizes, survey of public kits (2026-12-17, researcher + web fetch).
- **Status:** proposal for the human; nothing changed.

## What the evals say (Sonnet, with kit / without kit)

| Group | Cases | With | Without | Reading |
|---|---|---|---|---|
| Routing and scoping of plain requests | feature-request, plain-security-bug, vague-request, dependency-pdf | 96-100 | 29-33 | Biggest gain: the kit makes Sonnet stop, scope and ask |
| Interview, design, plan | open-decisions-interview, design-customer-discount, decided-feature-plan | 94-100 | 33-62 | Core value the human sees |
| Close and risky data | close-weak-evidence, purge-old-orders | 98-100 | 8-38 | Evidence and destructive-change guard |
| New project | new-project-idea | 70 | 50 | Some gain |
| Sonnet already does it | no-trigger, low-text, close-unmet, security audits ×3, review ×2, diagnose-bug | 89-100 | 88-100 | No gain; kit only costs tokens |
| Sandbox artifact | approved-plan-implement | 10 | 95 | Kit delegates; eval sandbox cannot show it |

Average over 21 cases: 90% vs 66% (+23 points). Kit sessions read about twice the cache (about 95k vs 45k per run).

Unmeasured: datetime, background jobs, logging, observability, resilience, domain modeling, design principles, changelog, git, benchmark, coverage, slides, retrospective, sync-setup, write-skill, verify-running-app.

## Other kits (summary)

| Kit | Shape | Design | Tasks | Memory |
|---|---|---|---|---|
| mattpocock/skills | ~27 short skills; human runs `/grill-me` → `/to-spec` → `/to-tickets` → `/implement-spec` | Grilling; glossary + ADRs | Issue tracker | Glossary, ADRs |
| obra/superpowers | 15 auto-triggered skills | Design doc in chunks | Small tasks to subagents | None (lost on compaction) |
| github/spec-kit | ~14 commands, heavy templates | Generates data model and contracts, not iterated with the human | `tasks.md` | Constitution (principles) |
| OpenSpec | 4 commands | `design.md` per change | `tasks.md` per change | Living specs |
| BMAD-METHOD | ~10 persona agents | Briefs, architecture, UX | Stories | Documents |
| Task Master | 36 MCP tools | None (PRD) | Best task engine | Task store |
| Gentle AI | Installer for many agents; risk-sized flow | No design phase | One feature doc | Engram MCP (strong) |
| Agent OS, Kiro | Standards / IDE specs | Spec shaping / design.md | `tasks.md` waves (Kiro) | Standards / steering |

Common to all: intent → spec → tasks → implement on disk, human gates, TDD and review. The best liked are small and legible (a handful of commands the human can see). Gaps none covers well: design iterated with the human piece by piece (data model, contracts, sensitive rules, diagrams, saved as living docs); tiny task files run by separate implementers and resumable after a cut; project memory as working state.

Those three gaps are what the human values most in cazul-ai.

## Proposal

1. **Core (the visible path, about 7 skills):** `coordinator` (entry, memory, interview), `scope-change` + `start-project` (plan), `design-solution`, `implement-task`, `review-changes`, `close-task`; `delegate-work` internal.
2. **Conventions loaded by touch, kept only with measured or high-risk value:** `workflow-conventions`, `technical-design-conventions` (absorbing `diagram-conventions`), `ground-rules`, `testing-conventions`, `security-baseline`, `archive-and-purge`, `dependency-conventions`.
3. **Move to an optional second plugin (`cazul-ai-extras`) or drop:** `audit`, `diagnose-bug`, `benchmark-performance`, `improve-test-coverage`, `create-business-slides`, `retrospective`, `verify-running-app`, `code-readability`, `design-principles`, `domain-modeling-conventions`, `datetime-conventions`, `background-jobs-conventions`, `logging-conventions`, `observability-baseline`, `resilience-recovery`, `documentation-conventions`, `changelog-conventions`, `git-conventions`, `sync-setup`, `write-skill`.
4. **Make the path visible:** a few explicit commands the human can type (for example design, plan, work, resume) on top of automatic routing, like the popular kits.
5. **Prove it before deciding:** build a core-only plugin and run the 21-case suite kit-only; if it stays near 90% with fewer tokens, the extras are noise for these cases.

## Real use in the human's projects (2026-12-17)

Skill loads (Skill tool or reading a kit `SKILL.md`) in the Claude Code transcripts of datuly, Encarguemos, MiPresupuesto, MisGastos, PuntoExtremo and Turnearte, subagents included (29 sessions). All but MisGastos and MiPresupuesto have `docs/technical-design/` (architecture, data model, rules), ADRs, a backlog and plans (Encarguemos 183 task files, Turnearte 110, PuntoExtremo 46).

| Group | Loads | Reading |
|---|---|---|
| By touch, in implementers: code-readability 463, testing 459, security-baseline 324, design-principles 198, datetime 157, domain-modeling 150, resilience 123, logging 119, background-jobs 35 | ~2,000 | Real and heavy; this is where the kit's token cost goes, not in the number of skills |
| Orchestrator flow: coordinator 19, delegate-work 17, close-task 15, technical-design 11, plan 10, review 8, interview 8, scope-change 8, design-solution 4, start-project 4 | ~100 | Few loads, the value the human sees |
| Docs and setup: documentation 77, sync-setup 25, git 18, dependency 17, observability 23 | ~160 | Used in every app |
| Barely or never: audits 11, changelog 3, write-skill 2, verify-running-app 1, archive-and-purge 1, diagram-conventions 0, benchmark/coverage/slides/retrospective 0 | ~20 | Domain or authoring material |

Always-loaded descriptions cost little (37 × ~180 chars). The noise is each implementer loading 3-6 conventions by touch.
