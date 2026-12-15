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

## Lo que lo hace distinto

<table>
<tr>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-1-plan-evidence.png" width="120" alt="Una lista con ítems tildados al lado de un mapa desplegado con un recorrido" /><br />
<strong>Plan con evidencia</strong><br />
Cada criterio cierra con su test o corrida en la app y el commit.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-2-separate-review.png" width="120" alt="Una persona le pasa un documento a otra, que lo revisa con una lupa" /><br />
<strong>Review aparte</strong><br />
Revisa un agente distinto del que implementó.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-3-memory.png" width="120" alt="Un faro parado sobre un libro abierto con un señalador" /><br />
<strong>Memoria entre sesiones</strong><br />
<code>.cazul/</code> guarda comandos, decisiones y avance para «seguí».
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-4-token-estimates.png" width="120" alt="Un medidor al lado de dos barras que comparan lo estimado con lo real" /><br />
<strong>Estimado contra real</strong><br />
Cada tarea se estima en tokens y se compara con lo que costó de verdad.
</td>
<td align="center" valign="top" width="20%">
<img src="docs/assets/hl-5-roles.png" width="120" alt="Una caja coordinadora conectada con tres cajas de roles debajo" /><br />
<strong>Roles y modelos</strong><br />
Implementar, revisar e investigar van al modelo que elegís para cada rol.
</td>
</tr>
</table>

## Índice

- [Lo que lo hace distinto](#lo-que-lo-hace-distinto)
- [Por qué existe](#por-qué-existe)
- [Cómo es una sesión](#cómo-es-una-sesión)
- [Qué escribirle al agente](#qué-escribirle-al-agente)
- [Instalar](#instalar)
- [Configuración](#configuración)
- [Desinstalar](#desinstalar)
- [Si algo sale mal](#si-algo-sale-mal)
- [Contenido](#contenido)
- [Contribuir](#contribuir)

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

Las cajas redondeadas son donde decidís vos; el resto lo hace el agente. Por defecto, el review corre por etapa ([se configura](docs/guides/configuration.md#options); la guía está en inglés).

```mermaid
flowchart TD
    A([Pedís un cambio]) --> C["coordinator<br/>lee la memoria en .cazul/"]
    C --> SC["scope-change<br/>investiga y pregunta"]
    SC --> Q(["Respondés las preguntas"])
    Q --> R{Riesgo}
    R -->|Bajo: sin plan| L(["Acordás el alcance en el chat"])
    R -->|Moderado o Crítico| P["Plan: criterios, etapas y tareas"]
    P --> PA(["Aprobás el plan"])
    L --> ITL["implement-task<br/>+ autocontrol del diff y los tests"]
    ITL -->|review de otro agente opcional| PU
    PA --> IT["implement-task<br/>de a una tarea, delegada"]
    IT -->|siguiente tarea| IT
    IT -->|etapa terminada| RC["review-changes<br/>otro agente"]
    RC -->|blockers| IT
    RC -->|blockers tras 3 rondas| HD(["Decidís vos"])
    RC -->|sin blockers| CT["close-task<br/>comprueba la evidencia"]
    CT -->|siguiente etapa| IT
    CT -->|plan terminado| PU(["Autorizás push o PR"])
```

Delegar y hacer revisar con otro agente cuesta más que hacerlo todo en una sola sesión.

Cuánto cuesta cada paso lo decide el riesgo:

| Riesgo | Plan | Review |
|---|---|---|
| Bajo | No: el alcance queda en el chat | Autocontrol del diff y los tests; otro agente, opcional |
| Moderado | Sí | Otro agente, enfocado |
| Crítico | Sí | Otro agente, con comprobaciones reforzadas |

Todas las skills y el flujo completo, dibujado: [Skills del kit](docs/skills.md).

Señales de que funciona:

- Antes de tocar código, el agente pregunta lo que no está claro.
- Cada plan dice qué se va a probar y cómo, y cierra con evidencia.
- En una sesión nueva, «ponete al día» sabe dónde quedaste.
- Los diffs traen solo lo que pediste, con los archivos donde dice el mapa del proyecto.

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

## Configuración

Las opciones del plugin (cuándo corre el review, cómo se escriben los tests, la etapa de diseño, mutation testing, autocompact, tareas en paralelo, modo desatendido, barra de avance), el permiso para los tests, qué modelo hace cada rol y qué hacen los hooks: [guía de configuración](docs/guides/configuration.md) (en inglés).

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
   | Documentación del proyecto | `docs/plans/YYYY-MM-DD-*/` y, si se usaron, `docs/audits/`, `docs/technical-design/`, `docs/glossary.md`, `docs/dependencies.md`, `docs/backlog.md` | Son la documentación de tu proyecto, escrita con vos: conservala o borrala |

## Si algo sale mal

Una skill que no se activa, el kit que no aparece en un repo o algo que se repite mal entre sesiones: [guía de problemas](docs/guides/troubleshooting.md) (en inglés).

## Contenido

Las skills viven en cinco áreas: `flow/` (el ciclo de trabajo), `conventions/` (reglas agnósticas de stack), `analysis/` (diagnóstico y auditorías), `communication/` (entregables para negocio) y `meta/` (mejorar el kit). Al lado, `agents/` (agentes de rol), `hooks/` y `output-styles/`. Todas las skills: [Skills del kit](docs/skills.md). Cómo funciona por dentro: [Diseño Técnico](docs/technical-design/index.md).

## Contribuir

Cómo proponer un cambio y correr las comprobaciones: [CONTRIBUTING.md](CONTRIBUTING.md). Agradecimientos: [ACKNOWLEDGMENTS.es.md](ACKNOWLEDGMENTS.es.md). Licencia: [MIT](LICENSE).

<div align="right"><a href="#arriba">Volver arriba</a></div>

---

<div align="center">

Hecho por [@fboulocq](https://github.com/fboulocq) · [github.com/fboulocq/cazul-ai](https://github.com/fboulocq/cazul-ai)

</div>

Última actualización: 2026-12-14.
