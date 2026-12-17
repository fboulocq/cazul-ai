# cazul-ai (Costa Azul AI)

cazul-ai es un plugin de Claude Code que hace que el agente acote con vos el alcance y los criterios de aceptación, delegue el trabajo, lo haga revisar por un agente distinto y cierre cada criterio con evidencia. Guarda memoria del proyecto entre sesiones.

Para quienes desarrollan y quieren trabajo de agente auditable sobre un repo; no para scripts de una sola vez ni para quien busca el resultado más rápido.

[Instalar](#instalar) · [Ver un plan real](#un-criterio-real) · [Qué toca](#qué-toca) · [English](README.md)

![cazul-ai: agree → delegate → review → evidence. A Claude Code plugin · Costa Azul AI](docs/assets/wordmark.png)

## Un criterio real

Del plan propio del kit para el backlog del proyecto (`plan.md`, AC03). Es una cita, no una maqueta; las citas del plan quedan en inglés, el idioma de los planes del kit:

> - [x] **AC03 — Existing project asked once**
>   If an existing `project.md` has no `Backlog` line → The system must offer it in `sync-setup`, with the file's confirmation, once.
>   Tested in `tests/sessions/sync-setup` (real session, with the human's yes for the quota) · Evidence: [run.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/run.md#session-2026-12-14) · commit `34976f2`

La corrida a la que apunta (`run.md`):

- **Comando:** `pwsh -NoProfile -File scripts/run-session.ps1 -Scenario sync-setup`
- **Observado:** cargó solo `sync-setup`, pidió `Docs language` y `Backlog` juntos, ofreció la regla `allow` de los tests y `git status --short` quedó vacío después de la corrida.
- **Costo:** 41 s, 36.425 tokens (más 277.382 leídos de la caché).

Las tres tareas de esa etapa, `real / estimado` en tokens (en inglés, como en el plan):

```text
- [x] T01 — Backlog rule and template                 · 57k / 76-92k
- [x] T02 — Coordinator asks and reads the backlog    · 57k / 76-92k
- [x] T03 — sync-setup offers the backlog             · 49k / 50-70k
```

Referencias: `AC03` es un criterio, `T01` una tarea; `[x]` significa hecho con evidencia. Fuentes, fijadas al release: [plan.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/plan.md), [run.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-project-backlog/run.md) (ambos en inglés). SHAs por rol: implementación `34976f2`, corrida sobre `a1ce75b`. Los commits de las tareas están en la rama del PR; el release los aplastó ([PR #2](https://github.com/fboulocq/cazul-ai/pull/2)).

Y lo que lee «seguí», un `.cazul/state.md` real en [v1.1.0](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/.cazul/state.md) (acortado, en inglés):

```markdown
## Where I left off

- Unattended mode plan closed: T01-T12, final review round 2 with no blockers, summary. Nothing pushed.

## Next step

- Suggested: `/retrospective plans 1` on the unattended plan.
- Push the branch and open a PR: needs the human's permission.

## Blockers and pending decisions

- None.
```

> ### Un plan real, 1.1.0 (2026-12-14)
>
> Modo desatendido, [plan](https://github.com/fboulocq/cazul-ai/tree/v1.1.0/docs/plans/2026-12-14-unattended-mode) (en inglés). Una foto, no una promesa.
>
> - **Qué atajó el review.** El blocker F01 de la revisión final ([review.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/review.md)): cuando la opción del plugin decía `branch` y `state.md` decía `local`, el modo igual contaba como activo, así que un agente que leyera solo la opción podía pushear y abrir un PR que la persona no había permitido. La regla pasó a «apagado cuando difieren», corregida en `51c7698`.
> - **Costo.** Tareas: 647k tokens reales contra 892-1.089k estimados ([summary.md](https://github.com/fboulocq/cazul-ai/blob/v1.1.0/docs/plans/2026-12-14-unattended-mode/summary.md)).
> - **Qué excluyen las cifras:** los tokens del propio orquestador.
> - **Qué no se hizo:** no se hizo ninguna corrida desatendida real.
> - **Cómo leerlo:** el método cuesta más que una sola sesión y compra auditabilidad, no velocidad. Cada tarea delegada que apunta skills a una regla costó 44-55k.

## Cómo funciona

```mermaid
flowchart LR
    A(["Pedís un cambio"]) --> B(["Acordás el alcance"])
    B --> C["Plan con criterios"]
    C --> D["Se construye, tarea por tarea"]
    D --> E["Revisa otro agente"]
    E --> F(["Se cierra con evidencia"])
```

Las cajas redondeadas son donde decidís vos: acordás el alcance, aprobás el plan (riesgo moderado y crítico) y permitís cualquier push o PR. Todas las skills y el flujo completo: [Skills del kit](docs/skills.md) (en inglés).

| Palabra | Qué significa |
|---|---|
| Criterio | Una promesa comprobable del cambio (`AC01`); un plan tiene varios |
| Etapa | Un tramo del plan (`S01`) que se construye, revisa y cierra junto |
| Evidencia | Un test, una corrida en la app o, en cambios solo de documentación, la revisión del texto, con su commit |
| Roles | Orquestador (con quien hablás), implementador, revisor, investigador; cada uno puede usar un modelo distinto |
| Riesgo | Bajo, moderado o crítico; decide el plan y el review |
| Memoria (`.cazul/`) | Comandos, decisiones y avance que el agente lee al empezar una sesión |

## Qué escribirle al agente

| Escribís | Pasa |
|---|---|
| `ponete al día` | Lee la memoria y te dice dónde quedaron y qué falta decidir |
| `acotá, sin implementar: <cambio>` | Investiga, te pregunta y clasifica el riesgo; no toca código |
| `diagnosticá: <síntoma>` | Reproduce el bug y busca la causa, sin arreglarlo |
| `implementalo` | Delega la implementación del alcance aprobado |
| `seguí` | Retoma desde `.cazul/state.md`, también en otra sesión |
| `cerrá` | Comprueba la evidencia y cierra el plan |

## Qué toca

```text
En el repo, versionado (a tu elección; este kit versiona todo)
├── .cazul/
│   ├── state.md, project.md, agent-routing.json
├── docs/plans/YYYY-MM-DD-*/        planes, reviews, corridas
└── docs/audits/, technical-design/, glossary.md, dependencies.md, backlog.md   (si se usan)

En el repo, local (sin commitear)
├── .git/info/exclude               una línea: .cazul/, o agent-routing.json si la memoria está versionada
├── .claude/settings.local.json     claves del autocompact, reglas de permisos aceptadas,
│                                   plugins apagados por repo, outputStyle si elegís Mentor
└── .gitignore                      la línea de settings.local.json, si Claude la agregó

Personal, en la máquina
└── el plugin y el marketplace (alcance usuario por defecto)
```

- **Hooks.** El hook `SessionStart` imprime una guía en cada sesión a nivel usuario, también en repos sin `.cazul/` ([`hooks/session-start.sh:24`](plugins/core/hooks/session-start.sh)). No escribe nada por sí mismo: cuando una configuración necesita un cambio, le pide a Claude que lo haga (`hooks/session-start.sh`, sección del autocompact).
- **Red.** Sin llamadas de red ni telemetría: el hook es un script de shell local ([`hooks/session-start.sh`](plugins/core/hooks/session-start.sh)).
- **Permisos.** Las reglas de permisos se escriben solo después de que decís que sí.
- **Una prueba en un repo.** Instalalo y después apagalo en los demás o limitá el alcance: `claude plugin disable cazul-ai@cazul-ai --scope local` en los repos donde no lo querés. Para sacarlo, mirá [Desinstalar](#desinstalar).

## Seguridad

El modo desatendido deja que el agente siga con planes aprobados mientras no estás. Viene apagado por defecto.

- Tienen que coincidir dos interruptores: la opción del plugin `unattended` y la línea `Unattended` de `.cazul/state.md`. Esa línea solo la pone la persona; el agente nunca la escribe. Si difieren, el modo queda apagado y el hook avisa (`hooks/session-start.sh:69-83`).
- `local` commitea en local. `branch` también puede pushear la rama del plan y abrir un PR, nunca a `main`, ni merge ni tag.
- Se frena ante cambios de modelo, datos, contratos o seguridad y ante dependencias nuevas ([guía de configuración](docs/guides/configuration.md), en inglés).
- No se hizo ninguna corrida desatendida real.

## Costo

Riesgo bajo significa sin plan: el alcance queda en el chat (el camino más barato; no se midió). Moderado y crítico pasan por plan más un review aparte, y cuestan más que una sola sesión: mirá el recuadro «Un plan real, 1.1.0» más arriba.

| Riesgo | Plan | Review |
|---|---|---|
| Bajo | No: el alcance queda en el chat | Autocontrol del diff y los tests; otro agente, opcional |
| Moderado | Sí | Otro agente, enfocado |
| Crítico | Sí | Otro agente, con comprobaciones reforzadas |

## Instalar

Requisitos:

- [Claude Code](https://code.claude.com/docs/en/overview).
- En Windows, Git Bash (Git for Windows): los hooks corren con `sh` ([fuente](https://code.claude.com/docs/en/hooks#failed-hooks-on-windows-without-git-bash)).

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

O dentro de una sesión de Claude Code (v2.1.275 o posterior): `/plugin install cazul-ai --marketplace fboulocq/cazul-ai`.

Queda instalado a nivel usuario; las skills se invocan como `/cazul-ai:<skill>`. Para apagarlo en un proyecto: `claude plugin disable cazul-ai@cazul-ai --scope local` (solo vos) o `--scope project` (el equipo). Para actualizar: `claude plugin update cazul-ai@cazul-ai`; cuando el hook avise que cambió la versión del kit, la skill `sync-setup` pone al día el `.cazul/` de un repo.

### Plugins de dominio (opcionales)

El núcleo `cazul-ai` trae el ciclo de trabajo y las reglas que toda app necesita. Las skills de dominio son plugins aparte del mismo marketplace; instalá los que necesites. El `coordinator` sugiere uno cuando el trabajo lo pide, con el comando, y nunca lo instala.

| Plugin | Qué agrega | Cuándo instalarlo |
|---|---|---|
| `cazul-ai-operations` | Logging (y su auditoría), resiliencia y recuperación, trabajos en segundo plano, fecha y hora | Cualquier app backend (recomendado) |
| `cazul-ai-data` | Archivar, purgar y restaurar filas viejas | Una base de datos que crece |
| `cazul-ai-performance` | Diagnosticar flujos lentos, medir con una línea base | Algo anda lento o hay que medirlo |
| `cazul-ai-security` | Auditoría de seguridad de un flujo con plan de remediación | Antes de exponer un flujo o en una revisión de seguridad |
| `cazul-ai-quality` | Evaluación de madurez, cobertura de tests, diagnóstico de bugs, verificación en la app, changelog | Estar listo para producción, o subir la cobertura y verificar |
| `cazul-ai-automation` | Escribir o mejorar skills, retrospectivas | Mantenés tus propias skills |

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

Dentro de una sesión: `/plugin install cazul-ai-operations@cazul-ai`.

## Configuración

Las opciones del plugin (cuándo corre el review, cómo se escriben los tests, la etapa de diseño, mutation testing, autocompact, tareas en paralelo, modo desatendido, barra de avance), el permiso para los tests, qué modelo hace cada rol y qué hacen los hooks: [guía de configuración](docs/guides/configuration.md) (en inglés).

## Desinstalar

```bash
claude plugin uninstall cazul-ai@cazul-ai
claude plugin marketplace remove cazul-ai
```

Sumá `--scope project` o `--scope local` si lo instalaste en otro alcance. Qué deja el kit en cada repo y cómo sacarlo: [guía de desinstalación](docs/guides/uninstall.md) (en inglés).

## Si algo sale mal

Una skill que no se activa, el kit que no aparece en un repo o algo que se repite mal entre sesiones: [guía de problemas](docs/guides/troubleshooting.md) (en inglés).

## Contenido

Las skills del núcleo viven en `plugins/core/skills/` (el ciclo de trabajo y las reglas agnósticas de stack); cada plugin de dominio tiene sus propias `plugins/<dominio>/skills/` (operations, data, performance, security, quality, automation). Al lado de las skills, el núcleo trae `agents/`, `hooks/` y `output-styles/`. Todas las skills por plugin: [Skills del kit](docs/skills.md). Cómo funciona por dentro: [Diseño Técnico](docs/technical-design/index.md). El kit es agnóstico de stack; las skills de un stack puntual (por ejemplo .NET) viven en tus skills de usuario o en las del proyecto.

## Contribuir

Cómo proponer un cambio y correr las comprobaciones: [CONTRIBUTING.md](CONTRIBUTING.md). Agradecimientos: [ACKNOWLEDGMENTS.es.md](ACKNOWLEDGMENTS.es.md). Licencia: [MIT](LICENSE). Cambios: [CHANGELOG.md](CHANGELOG.md).

## Sobre el nombre y el idioma

«Costa Azul AI»: el nombre viene de Costa Azul, un pueblo de la costa de la provincia de Buenos Aires, Argentina, donde vive el autor.

Las skills están en inglés. El agente te habla en el idioma de la línea `Language` de `.cazul/project.md` y escribe lo que leen las personas en el repo (planes, reviews, documentación) en el de la línea `Docs language`. Te pregunta el idioma de los documentos en lugar de deducirlo; si falta esa línea, vale `Language`.

Versión 2.0.0, solo para Claude Code. Hecho por [@fboulocq](https://github.com/fboulocq).

Última actualización: 2026-12-17.
