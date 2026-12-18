![cazul-ai, un plugin de Claude Code: acordar, delegar, revisar, evidencia. Un core y seis dominios opcionales.](docs/assets/readme-banner-es.png)

# cazul-ai

Hace que el agente trabaje como un compañero cuidadoso: acuerda el alcance con vos antes de tocar código, delega el trabajo, lo hace revisar por otro agente y cierra cada promesa con evidencia. Se acuerda de dónde quedaste entre sesiones.

[Instalar](#instalar) · [Dominios](#dominios) · [Cómo funciona](#cómo-funciona) · [Medido](#medido) · [English](README.md)

## Instalar

Necesitás [Claude Code](https://code.claude.com/docs/en/overview); en Windows, Git Bash (los hooks corren con `sh`).

```bash
claude plugin marketplace add fboulocq/cazul-ai
claude plugin install cazul-ai@cazul-ai
```

Se instala para tu usuario; sumá `--scope local` para probarlo primero en un repo. Dentro de una sesión (Claude Code v2.1.275 o posterior): `/plugin install cazul-ai --marketplace fboulocq/cazul-ai`. Después abrí tu repo y decí qué querés.

Para actualizar: `claude plugin update cazul-ai@cazul-ai`; cuando el kit avisa que cambió su versión, la skill `sync-setup` pone el repo al día. Para apagarlo en un repo: `claude plugin disable cazul-ai@cazul-ai --scope local`.

## Dominios

![El core tiene el ciclo de trabajo y las reglas que necesita toda app. Seis dominios opcionales: operations para cualquier app backend, data para una base que crece, performance cuando algo anda lento, security antes de exponer un flujo, quality al prepararte para producción, automation cuando repetís un proceso.](docs/assets/readme-domains-es.png)

Instalá solo lo que necesita tu app. Cuando un pedido toca un dominio que no tenés, el agente te dice qué plugin y con qué comando, y espera; nunca instala nada.

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

Después, `/reload-plugins` en una sesión abierta. Los demás: `cazul-ai-data`, `cazul-ai-performance`, `cazul-ai-security`, `cazul-ai-quality`, `cazul-ai-automation`. Qué hace cada skill: [todas las skills](docs/skills.md) (en inglés).

## Cómo funciona

![Pedís y acordás el alcance; con riesgo moderado o crítico aprobás el plan, y con riesgo bajo no hay plan. Los agentes construyen tarea por tarea con tests, otro agente revisa hasta que no queden blockers, y cada criterio se cierra con su evidencia y su commit. Hacer push o abrir un PR siempre necesita tu permiso.](docs/assets/readme-flow-es.png)

| Escribís | Qué pasa |
|---|---|
| `quiero armar <idea>` | Te hace las pocas preguntas que importan, propone y arma la base recién con tu sí |
| `acotá, no implementes: <cambio>` | Investiga, te pregunta y clasifica el riesgo; sin código |
| `implementalo` | Delega el alcance aprobado y lo revisa |
| `seguí` | Retoma desde `.cazul/state.md`, también en otra sesión |
| `cerralo` | Verifica la evidencia y cierra el plan |

## Medido

![Auditorías de seguridad con Claude Sonnet: solo el core 36, 29 y 25 por ciento; con el dominio de seguridad 79, 100 y 100. Claude Opus en 10 casos: 82 por ciento con esfuerzo low, 93 con medium. Caso de proyecto nuevo: de 40 a 100 por ciento cuando cada pregunta pasó a pedir una sola decisión.](docs/assets/readme-measured-es.png)

Cada cambio del kit se mide con `claude plugin eval` sobre repos de prueba, con Claude Sonnet como vara: el core de la 2.0.0 sacó 91% en 21 casos, contra 90% del plugin único anterior ([registro de evals](plugins/core/evals/RUNS.md), runs 52-64). Dale al orquestador esfuerzo `medium` o más ([configuración](docs/guides/configuration.md)). La implementación en sí no se puede medir en el sandbox de evals, y el plan con revisión aparte cuesta más que una sola sesión: compra trazabilidad, no velocidad.

## Qué escribe

- `.cazul/` en tu repo: comandos, decisiones y dónde quedaste. Vos elegís si se versiona; si no, una línea en `.git/info/exclude`.
- `docs/plans/` para los cambios que necesitan plan.
- Ajustes de autocompact y permisos en `.claude/settings.local.json`, solo después de que digas que sí.
- Los hooks del kit son scripts de shell locales: sin llamadas de red ni telemetría.

## Más

[Configuración](docs/guides/configuration.md) · [Desinstalar](docs/guides/uninstall.md) · [Si algo sale mal](docs/guides/troubleshooting.md) · [Technical Design](docs/technical-design/index.md) · [Contribuir](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [Licencia: MIT](LICENSE)

Las skills están en inglés; el agente te habla y escribe la documentación en los idiomas que fijes en `.cazul/project.md`. Lleva el nombre de Costa Azul, un pueblo costero de Buenos Aires, Argentina, donde vive el autor. Hecho por [@fboulocq](https://github.com/fboulocq).
