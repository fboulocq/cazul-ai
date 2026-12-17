# Glossary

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
