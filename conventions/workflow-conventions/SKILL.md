---
name: workflow-conventions
description: Kit workflow contract (change types, risk, statuses, adversarial review, glossary, plan checker). Use when you need a change's type or risk, or to validate a plan; plan format is in plan-conventions.
---

# Workflow conventions

Single source for what all workflow skills use. The others name it (skill `workflow-conventions`) without redefining it. It holds change type, risk, plan statuses, adversarial review vocabulary, the glossary and the plan checker. The plan format, its files and templates are in the skill `plan-conventions`. Scoping a change belongs to the skill `scope-change`.

## Type

It defines what to ask when scoping, and the plan's `Type` field. The branch for each type is in the skill `git-conventions`.

| Type | When | What to ask |
|---|---|---|
| BUG | Something does not do what it should | Reproduction, consequences, proven cause or hypothesis, what the fix proves |
| FEATURE | New capability | User, value, scenarios, permissions, errors, exclusions |
| CHANGE | Deliberately changes existing behavior | Before/after, consumers, compatibility, historical data, migration, rollback |
| REFACTOR | Reorganize without changing behavior | What must not change and which tests prove it |
| TEST | Tests only | — |
| CI | Pipelines | — |
| DOCS | Documentation | — |
| CHORE | Tooling or dependencies | For a dependency: version, breaking changes, who uses it (skill `dependency-conventions`) |

## Risk

Classify by impact, not by number of lines. One line can be critical; a large mechanical change can be low.

| Risk | When | Follow-up | Review |
|---|---|---|---|
| Low | Reversible, no new irreversible effects; scope, result and test are clear; no pending dependencies | Scope and test in the chat, no plan | Self-check of the diff and tests; independent optional |
| Moderate | Touches contracts, data, messaging or operations with relevant impact, or behavior decisions are still open | Approved plan | Focused independent |
| Critical | Data loss or corruption, security, irreversible effects, or several deliveries/teams | Approved plan | Independent with reinforced checks |

Low only if it meets all its conditions. When in doubt, go up one level.

## Plan statuses

Use only the ones that help. Within stages, Pending / In progress / Blocked / Done is enough; in the new format a stage or task status is derived from `[ ]` / `[x]` in the index and from `state.md` «In flight».

| Status | Meaning |
|---|---|
| Identified | Need recorded, no approvable scope |
| Ready for approval | Scope, risks and criteria ready |
| Approved | Verifiable human authorization |
| In progress | Authorized unit under way |
| Pending review | The required review is missing |
| Changes requested | Blocking findings open |
| Pending verification | Mandatory evidence is missing |
| Verified | Criteria, tests and review met |
| Closed | Nothing pending; human notified |
| Blocked | Concrete impediment and a decision needed |
| Discarded | Not continued, with the reason |

Flow: Approved → In progress → (Pending review → Changes requested) → Pending verification → Verified → Closed.

## Adversarial review

Vocabulary of the adversarial review findings (procedure in the skill `review-changes`). Those of the normal review (blocker / suggestion, IDs `F01`) are something else: do not mix them.

| Term | Meaning |
|---|---|
| `A01…` | Finding ID, sequential in the plan |
| Confidence (high, medium, low) | The attacker's; it only orders, it does not decide |
| Severity (high, medium, low) | Impact if it happens in production |

| State | Set by |
|---|---|
| `probable` | The judge, who believes it possible from reading the code |
| `discarded` | The judge discards it, or the red test does not fail |
| `confirmed` | The red test fails |

## Tools

- **Plan checker** (PowerShell, with project paths):
  - `assets/check_plan.ps1 <plan folder>`: validates only the English format (fields, sections and values of the [glossary](#glossary)), in both plan formats, which it tells apart by the `Acceptance criteria` section (the old one has it). It checks structure, fields, criteria, evidence and links; also `Mode`, the minimal plan (one stage; in the new format also exactly one task) and the tasks.
    - **Old format:** criteria in their section, stages with `Covers`, tasks inline or in files with `Assignment`.
    - **New format:** the `Status` rows, `### SNN — title` stages, the criterion lines with their `Evidence`, the stage `Review` line, the index line (`· <real>k / <lo>-<hi>k` against the file), and the task file (`Plan` with its stage and criterion, or `polish` for a polish task, the `Goal`, `Where`, `Done when`, `Implemented` and `Notes` sections, the four required `Implemented` fields and the optional `Time`); an inline task fails.
    - **Both:** for task files, the file against its index line (existence, orphans, `Plan` stage, template leftovers), `Blocked by` (existing earlier tasks only) and the `Estimate` format (`<lo>-<hi>k`, `→ … (after TNN)`, chained once per re-estimate, `· correction <lo>-<hi>k`, `open (discovery) · budget <N>k`; the new format takes nothing else); a pending task whose highest ceiling (original, any re-estimate, correction or budget) reaches 180k fails, and a done one warns. A `## Size` table must have the five rows in ranges of `k` (thousands separated by `.` or `,`; no `M`), Tasks equal to the sum of the original estimates plus their corrections and Total to the sum of the rows; Size in prose is not checked.
    - **Warns** (`WARNING`), without failing: tasks without `Estimate`, a `Closed` plan without `summary.md`, a lesson that names an unknown task or a pending one without its `(after TNN)`; in the old format also stages that cover more than 6 criteria, tasks with more than one criterion in `Covers` and a `tasks/` folder next to inline tasks.
    - **Also:** if there is a `summary.md`, it checks its titles (the section «What changed in the model» is required only in new-format plans; old-format ones accept the summary with or without it) and that no template leftovers remain.
  - When you modify it, run `assets/test_check_plan.ps1`. It also fails if a label, `##` heading or fixed value of the flow templates is missing from the English column of the [glossary](#glossary): a new label goes into the glossary in the same change.

## Glossary

The names of the plan structure are fixed in English; the content is in `Docs language`. When talking to the human, show them in `Language` with this table.

| English (in the file) | Spanish (es-AR) |
|---|---|
| IDs: `AC01`, `S01`, `T01`, `F01`, `A01` | criterios, etapas, tareas, hallazgos del review, hallazgos adversariales |
| Status, Type, Risk, Mode, Orchestrator | Estado, Tipo, Riesgo, Modo, Orquestador |
| Created, Approved, Closed, Updated; combined labels `Type · Risk · Mode` and `Created · Approved · Closed · Updated` (new format) | Creada, Aprobada, Cerrada, Actualizada; `Tipo · Riesgo · Modo` y `Creada · Aprobada · Cerrada · Actualizada` |
| Origin, Log, Review, Summary | Origen, Bitácora, Review, Resumen |
| Problem, Solution, Size, Risks | Problema, Solución, Tamaño, Riesgos |
| Rows of `Size`: Tasks, Reviews, Orchestrator and runs, Reserve, Total | Tareas, Reviews, Orquestador y corridas, Reserva, Total |
| Out of scope, Decisions, Acceptance criteria, Stages | Fuera de alcance, Decisiones, Criterios de aceptación, Etapas |
| Covers, Estimate, Implemented, Needs from human (stage) | Cubre, Estimado, Implementó, Necesita del humano |
| Task file: Plan, Blocked by (field; not the status `Blocked`), Skills to load (old format), Skills (new format), Model (optional field) | Plan, Bloqueada por, Skills a cargar, Skills, Modelo |
| Task file sections: Assignment (old format), Goal, Where, Done when (new format), Notes; `Lesson:` (line in `Notes`) | Encargo, Objetivo, Dónde, Listo cuando, Notas; `Lesson:` (línea en `Notes`; en la charla, «lección») |
| `Implemented` fields (new format): Executor, Commit, Tokens, Locations, Time (optional) | Ejecutor, Commit, Tokens, Ubicaciones, Tiempo |
| `open (discovery) · budget <N>k` (`Estimate` of a discovery task); `· correction <lo>-<hi>k` (part of `Estimate`) | abierta (descubrimiento) · presupuesto <N>k; · corrección <lo>-<hi>k |
| Evidence, Pending, Tested in | Evidencia, Pendiente, Se prueba en |
| When / While / If / Where → The system must → And | Cuando / Mientras / Si / Donde → El sistema debe → Y |
| Identified, Ready for approval, Approved, In progress | Identificada, Lista para aprobación, Aprobada, En implementación |
| Pending review, Changes requested, Pending verification | Pendiente de revisión, Requiere correcciones, Pendiente de verificación |
| Verified, Closed, Blocked, Discarded | Verificada, Cerrada, Bloqueada, Descartada |
| Task statuses: Pending, In progress, Blocked, Done (new format: derived from `[ ]` / `[x]` and `state.md` «In flight») | Pendiente, En curso, Bloqueada, Hecha |
| Low, Moderate, Critical | Bajo, Moderado, Crítico |
| Direct, Minimal plan, One pass, Staged | Directo, Plan mínimo, De una, Por etapas |
| `pending`, `at the end`, `round N · <result> → [review](review.md#<anchor>)` (values of `Review`) | `pendiente`, `al final`, `ronda N · <resultado> → …` |
| Blocker, Suggestion; Open (finding state in `review.md`) | bloqueante, sugerencia; Abierto |
| Polish task (ordinary task for the open suggestions); `resumed` (mark in `Implemented` of a resumed executor) | tarea de pulido; retomado |
| `Resolved`, `Persists`, `Not verifiable` (review round outcome) | resuelto, persiste, no verificable |
| Adversarial states `probable`, `discarded`, `confirmed`; confidence and severity high, medium, low | `probable`, `descartado`, `confirmado`; alta, media, baja |
| Evidence states `Confirmed in code`, `Confirmed at runtime`, `Hypothesis`, `Unverified`; priorities Urgent, High, Medium, Low (audit findings, skill `documentation-conventions`, «Analysis») | Código confirmado, Runtime confirmado, Hipótesis, No verificado; Urgente, Alta, Media, Baja |
| Test strategies `tdd`, `after` (`test_strategy` option, skill `testing-conventions`) | `tdd`, `after` (estrategia de tests; los valores no se traducen) |
| What was done, Decisions, Discarded, Contract changes, What changed in the model | Qué se hizo, Decisiones, Descartado, Contrato que cambió, Qué cambió en el modelo |
| Surprises and lessons, Accepted limits, Left for other work, How it went | Sorpresas y lecciones, Límites aceptados, Queda para otro trabajo, Cómo fue |
| Interview, Initial summary, Round N, Date, Stage, Confirmed, Assumption, To decide, Human correction, Recommendation, Answer, Goes to the plan; Assumptions, Assumptions answer, Tension (round) | Entrevista, Resumen inicial, Ronda N, Fecha, Etapa, Confirmado, Supuesto, Por decidir, Corrección del humano, Recomendación, Respuesta, Pasa al plan; Supuestos, Respuesta a los supuestos, Tensión |
| Run, Criteria, Environment, Relevant configuration, Data, Session, Scenario, Result, Not tested | Corrida, Criterios, Entorno, Configuración relevante, Datos, Sesión, Escenario, Resultado, No probado |
| Types: BUG, FEATURE, CHANGE, REFACTOR, TEST, CI, DOCS, CHORE | error, funcionalidad, cambio, refactor, test, CI, documentación, mantenimiento |
| Found while investigating; Origin value: direct request | Encontrado al investigar; pedido directo |
| Tests, Count, Estimate vs actual (summary, «How it went») | Pruebas, Conteo, Estimado vs real |
| Adversarial review, Reviewers, Judge, Judge's verdict, Human's choice, Final state | Revisión adversarial, Revisores, Juez, Veredicto del juez, Elección del humano, Estado final |
| What happened, Impact, Cause, Options, Pros, Cons, Decision (log entry) | Qué pasó, Impacto, Causa, Opciones, Ventajas, Desventajas, Decisión |
| Goal, Progress, In flight, Branch, Last commit, Where I left off, Next step, Blockers and pending decisions (`state.md`) | Objetivo, Avance, En curso, Rama, Último commit, Dónde quedé, Próximo paso, Bloqueos y decisiones pendientes |
| Research report (`research/<topic>.md`): Research, Source, Question, Conclusion, Evidence, Not verified, Tensions, Estimate, Floor, Factors; Evidence table: Claim, Kind, Source; Estimate table: Task, Estimate, Locations, Checks; Kind values: Fact, Hypothesis, Suggested solution | Investigación, Fuente, Pregunta, Conclusión, Evidencia, No verificado, Tensiones, Estimado, Piso, Factores; Afirmación, Tipo, Fuente; Tarea, Estimado, Ubicaciones, Comprobaciones; Hecho, Hipótesis, Solución sugerida |
| Kit, Memory, Language, Docs language, Backlog, Components, Skills, Structure, Commands, Where to look, Conventions, Learnings (`project.md`); Memory values: versioned, outside Git; Backlog values: file path, no backlog | Kit, Memoria, Idioma, Idioma de documentos, Backlog, Componentes, Skills, Estructura, Comandos, Dónde mirar, Convenciones, Aprendizajes; valores de Memoria: versionada, fuera de Git; valores de Backlog: ruta del archivo, sin backlog |
| Answer values: yes, no changes, accepted; Assumptions and Tension value: none; Plan value: no plan; SHA, Volume, How generated (`interview.md`, `run.md`) | `sí`, `sin cambios`, `aceptados`; `ninguno` / `ninguna`; `sin plan`; SHA, Volumen, Cómo se generó |
| `Factor:` (line in «Learnings» of `project.md`) | `Factor:` (en la charla, «factor»; `source:` → «fuente») |
| Unattended mode (`unattended`); Unattended (`state.md`); Unattended values: off, local, branch; `🤖` adjustment; provisional change (`⏳`) | Modo desatendido (`unattended`); Unattended (`state.md`); valores de Unattended: off, local, branch; ajuste `🤖`; cambio provisorio (`⏳`) |
| Table columns, `Size` in the plan: Concept, Tokens | Concepto, Tokens |
| Table columns, summary: Why, Source, What it teaches, About, Actual, Deviation, Locations | Por qué, Fuente, Qué enseña, Sobre, Real, Desvío, Ubicaciones |
| Table columns, `review.md`: ID, Location, Fact and source, Consequence, Closes when, State; adversarial: Why the tests do not catch it, Test that would catch it, Confidence, Severity, Attacker, Verdict | ID, Ubicación, Hecho y fuente, Consecuencia, Se cierra cuando, Estado; Por qué los tests no lo atrapan, Test que lo atraparía, Confianza, Gravedad, Atacante, Veredicto |
| Table columns, `project.md`: Path, Stack and version, Version source, Action, Command, Directory | Ruta, Stack y versión, Origen de la versión, Acción, Comando, Directorio |
| Table columns, `Estimate vs actual` and `project.md`: Task, What | Tarea, Qué |
| Table columns, `run.md`: Command or tool, Expected, Observed, Time | Comando o herramienta, Esperado, Observado, Tiempo |

## Unattended mode

The agent advances approved plans without the human present. This section owns the rule; the others name it.

- **Switch:** userConfig `unattended` = `off | local | branch` (default `off`) and a `- **Unattended:**` line in `.cazul/state.md` that only the human sets. The mode is on only when both are on and equal (`local` and `local`, or `branch` and `branch`); if either is off, or they differ, it is off: work as usual.
  - `local`: commits locally only.
  - `branch`: may also push the plan branch and open a PR, never touching `main` (the exception is in skill `git-conventions`).
- **Scope:** it advances only plans the human approved; it never approves a plan.
- **Levels** of a change found while working (line formats: skill `plan-conventions`):

| Level | What | What it does |
|---|---|---|
| Adjustment | Inside the promise | Records `🤖` and keeps going |
| Provisional change | Changes the promise: a criterion, a scope piece, the polish task | Records `⏳` with the reason, commits it apart, dependent tasks continue. The stage review and close wait for the human: ✅ keeps it, a refusal reverts the commit and redoes the dependent tasks |
| Stop | Model, data, contracts or security | Stops that step (see «At a stop») |

- **Always stops:**
  - push to `main`, merge, tag, publish, deploy;
  - new dependencies, shared resources;
  - weakening security, accepting deferred risk;
  - a model, data or contract change;
  - real sessions (quota);
  - deleting data;
  - a branch switch with uncommitted changes;
  - an unclear goal: the outcome question is the human's (skill `interview-decisions`, «Outcome first»).
- **Provisional, not a stop:** a criterion or scope change, the polish task.
- **Checked when switching it on, never at night:** permission rules, `sync-setup`, first-run memory questions.
- **At a stop:**
  1. the task becomes `Blocked`;
  2. the stage gets a `Needs from human` line, or a `⏳` decision is recorded;
  3. one `🔴` line goes to `state.md` (skill `continuity`);
  4. it continues the independent tasks (the frontier);
  5. it spends no quota on the stopped step.
- **Staged plans:** with unattended on, `scope-change` recommends One pass; a Staged plan stops at each stage round.

## Constraints

- A status «Approved» written by the agent is not an authorization.
- Do not mark Closed if an agreed test, a criterion or the required review is missing.
- The implementer cannot be their own independent reviewer.
- Do not mark a criterion `- [x]` because the plan was approved; only with evidence.
