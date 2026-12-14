<a id="arriba"></a>

<div align="center">

<img width="100%" src="docs/assets/banner.png" alt="cazul-ai wordmark with two blue waves" />

<p><strong>Que tu agente trabaje con método: acota con vos, delega, hace revisar y cierra con evidencia.</strong></p>

<p>
<img src="https://img.shields.io/badge/versi%C3%B3n-1.0.0-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="Versión 1.0.0">
<img src="https://img.shields.io/badge/para-Claude%20Code-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="Para Claude Code">
<img src="https://img.shields.io/badge/licencia-MIT-1E88E5?style=for-the-badge&labelColor=0F2A5C" alt="Licencia MIT">
</p>

<p>
<a href="#instalar"><strong>Instalar</strong></a> &bull;
<a href="#qué-escribirle-al-agente"><strong>Qué escribirle</strong></a> &bull;
<a href="#desinstalar"><strong>Desinstalar</strong></a> &bull;
<a href="CHANGELOG.md"><strong>Cambios</strong></a> &bull;
<a href="README.md"><strong>English</strong></a>
</p>

</div>

Tu agente escribe código, pero entiende a medias, empieza cada sesión de cero y dice «listo» sin pruebas. cazul-ai es un plugin de Claude Code que le da un método, memoria entre sesiones y evidencia. Es agnóstico de stack: las skills de un stack puntual (por ejemplo .NET) viven fuera del kit, en tus skills de usuario o en las del proyecto.

El nombre quiere decir «Costa Azul AI»: viene de Costa Azul, un pueblo de la costa de la provincia de Buenos Aires, Argentina, donde vive el autor.

Las skills están en inglés. El agente te habla en el idioma de la línea `Language` de `.cazul/project.md` y escribe lo que leen las personas en el repo (planes, reviews, documentación) en el de la línea `Docs language`. Te pregunta el idioma de los documentos, no lo deduce; si falta esa línea, vale `Language`.

> **Estado:** versión 1.0.0, solo para Claude Code.

## Índice

- [Por qué existe](#por-qué-existe)
- [Cómo es una sesión](#cómo-es-una-sesión)
- [Qué escribirle al agente](#qué-escribirle-al-agente)
- [Instalar](#instalar)
- [Opciones](#opciones)
- [Roles de agentes](#roles-de-agentes)
- [Hooks, estilo y barra de avance](#hooks-estilo-y-barra-de-avance)
- [Desinstalar](#desinstalar)
- [Si algo sale mal](#si-algo-sale-mal)
- [Contenido](#contenido)
- [Desarrollar el kit](#desarrollar-el-kit)

## Por qué existe

Un agente sin método falla siempre de las mismas formas:

| Problema | Qué hace el kit |
|---|---|
| Implementa lo que entendió, no lo que querías | Acota el cambio con vos antes de tocar código y deja el alcance por escrito |
| Cada sesión empieza de cero | Guarda comandos, decisiones y avance en `.cazul/` para retomar con «seguí» |
| Se revisa su propio trabajo | Implementa un agente y revisa otro agente, nuevo |
| Dice «listo» sin pruebas | Cada criterio cierra con evidencia: un test o una corrida en la app |
| Ensucia la estructura de a un archivo | Cada archivo nuevo va donde dice el mapa del proyecto |

## Cómo es una sesión

<img width="100%" src="docs/assets/coast.png" alt="Abstract coastline with a path through four steps: scope, implement, review, close" />

Abrís Claude Code y le decís «ponete al día». Lee la memoria del proyecto y te cuenta dónde quedaron. Le pedís un cambio: primero te pregunta lo que no está claro, de a pocas preguntas y con su recomendación, y clasifica el riesgo. Si es bajo, lo acuerdan en el chat; si no, arma un plan que vos aprobás. Después delega la implementación, hace que otro agente la revise y te avisa cuando hay algo para decidir.

Cuánto cuesta cada paso lo decide el riesgo:

| Riesgo | Plan | Review |
|---|---|---|
| Bajo | No: el alcance queda en el chat | Opcional |
| Moderado | Sí | Otro agente, enfocado |
| Crítico | Sí | Otro agente, con comprobaciones reforzadas |

Todas las skills y el flujo completo, dibujado: [Skills del kit](docs/skills.md).

## Qué escribirle al agente

| Escribís | Pasa |
|---|---|
| `ponete al día` | Lee la memoria y te dice dónde quedaron y qué falta decidir |
| `acotá, sin implementar: <cambio>` | Investiga, te pregunta y clasifica el riesgo; no toca código |
| `diagnosticá: <síntoma>` | Reproduce el bug y busca la causa, sin arreglarlo |
| `implementalo` | Delega la implementación del alcance aprobado |
| `seguí` | Retoma desde `.cazul/state.md`, también en otra sesión |
| `cerrá` | Comprueba la evidencia y cierra el plan |

## Instalar

Requisitos:

- [Claude Code](https://code.claude.com/docs/en/overview).
- En Windows, Git Bash (Git for Windows): los hooks corren con `sh` ([fuente](https://code.claude.com/docs/en/hooks#failed-hooks-on-windows-without-git-bash)).

Desde la terminal, agregá el marketplace e instalá el plugin:

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

O en un solo paso, dentro de una sesión de Claude Code (v2.1.275 o posterior):

```text
/plugin install cazul-ai --marketplace fboulocq/cazul-ai
```

Queda instalado a nivel usuario: en cada sesión, el hook `SessionStart` le indica al agente cargar la skill `coordinator`. Las skills se invocan como `/cazul-ai:<skill>`. El kit no agrega llamadas de red ni telemetría.

| Para | Cómo |
|---|---|
| Apagarlo en un proyecto | `claude plugin disable cazul-ai@cazul-ai --scope local` (solo vos) o `--scope project` (el equipo), o Espacio sobre el plugin en `/plugin`. Local gana sobre project, y project sobre user ([fuente](https://code.claude.com/docs/en/discover-plugins#choose-an-install-scope)) |
| Tomar una versión nueva | `claude plugin update cazul-ai@cazul-ai`, o `/plugin` → Marketplaces → `cazul-ai` → Update marketplace; para este marketplace la actualización automática viene apagada ([fuente](https://code.claude.com/docs/en/discover-plugins#keep-plugins-updated)) |
| Poner al día el `.cazul/` de un repo | Cuando el hook avise que cambió la versión del kit, la skill `sync-setup`; también te propone dejar activos solo los plugins que usa el repo (su paso «Plugins») |
| Sacar la atribución de Git | Configurá a mano `attribution` en `~/.claude/settings.json`; el detalle, en la skill `git-conventions` |

## Opciones

Se cambian en `/plugin` → Installed → `cazul-ai` → Configure options, y las ves con `claude plugin configure cazul-ai@cazul-ai` ([fuente](https://code.claude.com/docs/en/discover-plugins#manage-installed-plugins)). Ahí aparecen con su nombre en inglés:

| Opción | Valores | Por defecto |
|---|---|---|
| When the code is reviewed | `task` (un revisor después de cada tarea), `stage` (uno al cerrar cada etapa del plan), `final` (uno solo cuando se termina de implementar el plan) | `stage` |
| Adversarial review at the end of the plan | encendida o apagada (además del review, dos agentes buscan fallas y un tercero decide cuáles son reales; gasta más tokens) | apagada |
| When the tests are written | `tdd` (primero un test en rojo por criterio, después el código), `after` (el mismo agente escribe los tests al terminar cada tarea; un bug sigue empezando por su corrida en rojo) | `tdd` |
| Design before implementing | glosario, modelo de datos, contratos y cálculos sensibles: `guided` (de a una pieza, con tu aprobación en cada una), `proposed` (las cuatro juntas en una sola ronda), `off` (no corre) | `guided` |
| Mutation testing in the review | el revisor rompe una regla a propósito y comprueba que algún test falle: `critical` (solo en cambios de riesgo Crítico, o Moderado si el criterio lo pide), `always` (en Crítico y Moderado), `off` (nunca) | `critical` |
| Compact the conversation | tamaño de contexto en el que Claude resume la charla (`270k` o `270000`, mínimo 100k), `unchanged` (usa el valor de Claude Code) u `off` (no compacta nunca) | `270k` |
| Where the autocompact setting is saved | `local` (solo para vos, `.claude/settings.local.json`) o `shared` (para todo el equipo, `.claude/settings.json`, va a Git) | `local` |
| Parallel tasks | de 1 a 4: cuántas tareas del plan corren a la vez, cada una en su propia copia del repo (worktree); el kit junta los resultados en la rama del plan, sin push | `1` |
| Progress band | encendida o apagada (línea arriba del cuadro de texto con el agente que trabaja y los tokens que lleva) | encendida |

Tareas en paralelo: con `1`, el orquestador encarga una tarea por vez en el mismo árbol. Con más, encarga a la vez hasta ese número de tareas sin `Blocked by` pendiente y que no tocan los mismos archivos. Las reglas de worktrees, ramas y merge local están en la skill `git-conventions`.

### Autocompact

Un plugin no puede cambiar la configuración, así que el kit le pide a Claude que lo haga. Al arrancar la sesión, el hook compara la opción «Compact the conversation» con el archivo elegido en «Where the autocompact setting is saved» (`autoCompactWindow` y `autoCompactEnabled`) y, si no coinciden, le pide a Claude que edite solo esas claves, nunca `~/.claude/`. El cambio vale desde la próxima sesión. Con `local`, también le pide comprobar con `git check-ignore` que Git ignore el archivo y, si no, agregarlo a `.gitignore`. Si `CLAUDE_CODE_AUTO_COMPACT_WINDOW` o `DISABLE_AUTO_COMPACT` están definidas, pisan la opción y el hook lo avisa. `sync-setup` solo te recuerda la opción; nunca la escribe.

### Permiso para correr los tests

El mismo archivo guarda la regla para correr los tests. Un plugin no puede traer permisos ya aprobados, y sin una regla `allow` el subagente que implementa con TDD queda esperando tu aprobación cada vez que corre los tests (en `claude -p`, se deniega). Cuando el kit registra el comando de test en `.cazul/project.md`, te muestra la regla exacta (por ejemplo `Bash(npm test*)`, nunca `Bash(*)`) y la escribe en `permissions.allow` solo si decís que sí. Si decís que no, no escribe nada y no vuelve a preguntar.

## Roles de agentes

La sesión que abrís orquesta; implementar, revisar e investigar se delegan en subagentes. Las skills no nombran modelos: cada persona los elige en `<repo>/.cazul/agent-routing.json`, un archivo personal que queda siempre fuera de Git (`.git/info/exclude`). Su formato está en la skill `delegate-work`.

- `coordinator` lo crea con la [plantilla de agent-routing](flow/delegate-work/assets/agent-routing-template.json) cuando falta; nunca pisa uno existente.
- La plantilla pone a `sonnet` a implementar, a `opus` a revisar y a `haiku` a investigar, más filas `"size": "trivial"`: `haiku` implementa y `sonnet` revisa los cambios triviales.
- El revisor nunca es el agente que implementó el trabajo.

## Hooks, estilo y barra de avance

| Pieza | Qué hace |
|---|---|
| Hook `SessionStart` | Indica cargar `coordinator`, recuerda que la sesión que orquesta delega código y tests, avisa si la versión del kit registrada en `.cazul/project.md` difiere de la instalada, avisa si `state.md` pasa los 6 KB o `project.md` los 10 KB, dice los idiomas del proyecto y la regla de brevedad, y revisa el autocompact |
| Hook `SessionStart` al compactar o retomar | Imprime las secciones clave de `.cazul/state.md` (con tope) y pide leerlo; el ejecutor delegado relee su tarea |
| Hook `PreCompact` | Indica qué conservar en el resumen, incluido lo que `state.md` todavía no tiene |
| Barra de avance | Una línea arriba del cuadro de texto con el subagente que está trabajando y sus tokens; sin subagentes corriendo y con un plan abierto, la etapa, los criterios y los tokens del plan. Se apaga con la opción «Progress band» |
| Estilo `Mentor` | Opcional. Respuestas concisas y, después de una decisión no obvia, un bloque «★ Why this way» de hasta 2 viñetas. Se elige con `/output-style` |

## Desinstalar

1. Desinstalá el plugin: `/plugin` → Installed → `cazul-ai` → Uninstall, o desde la terminal:

   ```bash
   claude plugin uninstall cazul-ai@cazul-ai
   ```

   Si lo instalaste en otro alcance, sumá `--scope project` o `--scope local`.
2. Quitá el marketplace:

   ```bash
   claude plugin marketplace remove cazul-ai
   ```

3. En cada repo donde usaste el kit, sacá lo que dejó, si ya no lo querés:

   | Qué | Dónde | Cómo sacarlo |
   |---|---|---|
   | Memoria del proyecto | `.cazul/` | Borrá la carpeta; si estaba versionada, commiteá el borrado |
   | Su línea en el exclude de Git | `.git/info/exclude` | Borrá la línea `.cazul/` (memoria fuera de Git) o la línea `.cazul/agent-routing.json` (memoria versionada) |
   | Configuración del autocompact | `.claude/settings.local.json` o `.claude/settings.json` | Borrá `autoCompactWindow` y `autoCompactEnabled` |
   | Reglas de permisos | El mismo archivo | Borrá las reglas de `permissions.allow` que el kit propuso y aceptaste: la de los tests (por ejemplo `Bash(npm test*)`) y las de una herramienta MCP o un comando que necesitó el trabajo |
   | Plugins apagados por repo | `.claude/settings.local.json` | Borrá las entradas `"<plugin>@<marketplace>": false` de `enabledPlugins` que puso el paso «Plugins» de `sync-setup` |
   | Git ignore de la configuración local | `.gitignore` | Borrá la línea `.claude/settings.local.json`, si Claude la agregó: la pueden pedir el hook de inicio (autocompact), el permiso de los tests o el paso «Plugins» de `sync-setup` |
   | Estilo Mentor | `.claude/settings.local.json` | Borrá `outputStyle` si elegiste Mentor, o elegí otro estilo con `/output-style` |
   | Documentación del proyecto | `docs/plans/YYYY-MM-DD-*/` y, si se usaron, `docs/audits/`, `docs/technical-design/`, `docs/glossary.md`, `docs/dependencies.md` | Son la documentación de tu proyecto, escrita con vos: conservala o borrala |

## Si algo sale mal

| Síntoma | Qué hacer |
|---|---|
| Una skill no se activa | Nombrala en el pedido o invocala: `/cazul-ai:<skill>` |
| El kit no aparece en un repo | Mirá `/plugin`: puede estar apagado en ese proyecto (`--scope local` o `project`) |
| Quedó el kit activo donde no lo querés | `claude plugin disable cazul-ai@cazul-ai --scope local` |
| Falta o quedó vieja una instrucción del proyecto | Pedile que use la skill `sync-setup` |
| Algo se repite mal en varias sesiones o planes | `/cazul-ai:retrospective sessions` analiza las últimas sesiones y `/cazul-ai:retrospective plans`, los resúmenes de los últimos planes cerrados, y proponen mejoras |

## Contenido

| Carpeta | Qué hay |
|---|---|
| `flow/` | El ciclo de trabajo, de coordinar a cerrar |
| `conventions/` | Convenciones agnósticas: diseño, legibilidad, tests, documentación |
| `analysis/` | Diagnóstico de bugs y auditorías |
| `communication/` | Entregables para negocio |
| `meta/` | Mejorar el kit y el entorno |
| `agents/` | Agentes de rol (implementador, revisor, investigador) que usa `delegate-work` |
| `hooks/` | Hooks `SessionStart` y `PreCompact` y la barra de avance |
| `output-styles/` | Estilo Mentor, opcional |

Cómo funciona por dentro (procesos y artefactos): [Diseño Técnico](docs/technical-design/index.md).

## Desarrollar el kit

| Para | Comando |
|---|---|
| Validar las skills y que `docs/skills.md` las liste y respalde sus flechas | `pwsh -NoProfile -File scripts/check-skills.ps1` |
| Probar el validador | `pwsh -NoProfile -File scripts/test-check-skills.ps1` |
| Probar los hooks | `pwsh -NoProfile -File hooks/test-hooks.ps1` |
| Correr una sesión real contra un escenario | [Guía de run-session](docs/guides/run-session.md) |

Los scripts piden PowerShell 7 (`pwsh`); solo los necesitás para desarrollar el kit, no para usarlo. El hook `pre-commit` (`git config core.hooksPath .githooks`) corre `check-skills.ps1` cuando el commit lo necesita. La versión vive en `.claude-plugin/plugin.json` y `CHANGELOG.md`. Para crear o cambiar una skill, usá la skill `write-skill`.

Cómo contribuir: [CONTRIBUTING.md](CONTRIBUTING.md). Agradecimientos: [ACKNOWLEDGMENTS.es.md](ACKNOWLEDGMENTS.es.md). Licencia: [MIT](LICENSE).

<div align="right"><a href="#arriba">Volver arriba</a></div>

---

<div align="center">

Hecho por [@fboulocq](https://github.com/fboulocq) · [github.com/fboulocq/cazul-ai](https://github.com/fboulocq/cazul-ai)

</div>

Última actualización: 2026-12-14.
