![cazul-ai, un plugin de Claude Code: acordar, delegar, revisar, evidencia. Un core, seis dominios opcionales y un pack de stack .NET.](docs/assets/readme-banner-es.png)

# cazul-ai

Tu agente acuerda el alcance con vos, delega, lo hace revisar y cierra cada promesa con evidencia. Se acuerda de dónde quedaste.

[Dominios](#dominios) · [Cómo funciona](#cómo-funciona) · [Medido](#medido) · [Instalar](#instalar) · [English](README.md)

## Dominios

![El core tiene el ciclo de trabajo y las reglas que necesita toda app. Seis dominios opcionales: operations para cualquier app backend, data para una base que crece, performance cuando algo anda lento, security antes de exponer un flujo, quality al prepararte para producción, automation cuando repetís un proceso. Pack de stack .NET opcional.](docs/assets/readme-domains-es.png)

Instalá solo lo que necesitás. El agente te avisa cuando falta un dominio; nunca lo instala. Los packs de stack también son opcionales: `cazul-ai-dotnet` suma complementos C#/.NET y las convenciones C# del autor. [Todas las skills](docs/skills.md) (en inglés).

## Cómo funciona

![Pedís y acordás el alcance; con riesgo moderado o crítico aprobás el plan, y con riesgo bajo no hay plan. Los agentes construyen tarea por tarea con tests, otro agente revisa hasta que no queden blockers, y cada criterio se cierra con su evidencia y su commit. Hacer push o abrir un PR siempre necesita tu permiso.](docs/assets/readme-flow-es.png)

| Escribís | Hace |
|---|---|
| `quiero armar <idea>` | Pregunta lo que importa, propone y construye con tu sí |
| `acotá, no implementes: <cambio>` | Investiga y clasifica el riesgo; sin código |
| `implementalo` | Delega y revisa el alcance aprobado |
| `seguí` | Retoma desde `.cazul/state.md` |
| `cerralo` | Verifica la evidencia y cierra el plan |

## Medido

![Claude Sonnet con y sin cazul-ai: pedido de feature de 29 a 95 por ciento, reporte de bug de seguridad de 29 a 100, pedido vago de 33 a 100, plan para aprobar de 55 a 100, decisiones abiertas de 38 a 88, retomar una sesión de 73 a 100. Las tareas simples sacan 100 en ambos. Auditorías de seguridad: solo el core 30, core más el dominio de seguridad 93.](docs/assets/readme-measured-es.png)

Mismo modelo, mismos pedidos, con y sin el kit ([registro de evals](plugins/core/evals/RUNS.md), run 65). Los graders chequean lo que el kit promete: leelo como un cambio de comportamiento, no como un benchmark. Gasta más tokens: compra trazabilidad, no velocidad.

## Instalar

Necesitás [Claude Code](https://code.claude.com/docs/en/overview) (en Windows, Git Bash). Agregá el marketplace una vez:

```bash
claude plugin marketplace add fboulocq/cazul-ai
```

**Dónde queda prendido.** Elegí uno:

| Scope | Prendido en | Se guarda en |
|---|---|---|
| `user` (por defecto) | todos tus repos | `~/.claude/settings.json` |
| `project` | este repo, para todo el equipo | `.claude/settings.json` (va a Git) |
| `local` | este repo, solo para vos | `.claude/settings.local.json` |

Todos tus repos:

```bash
claude plugin install cazul-ai@cazul-ai
```

Este repo, para todo el equipo:

```bash
claude plugin install cazul-ai@cazul-ai --scope project
```

Este repo, solo para vos:

```bash
claude plugin install cazul-ai@cazul-ai --scope local
```

Un dominio, con el mismo scope que elegiste (acá, todos tus repos):

```bash
claude plugin install cazul-ai-operations@cazul-ai
```

**Cómo arranca.** Opción `start_mode`:

- `auto` (por defecto): cada sesión arranca con `coordinator`, que elige la skill siguiente.
- `manual`: no agrega nada al arrancar; escribí `/coordinator`, o cualquier skill del kit, cuando lo quieras.

Los dos recuperan el trabajo en curso después de compactar, en repos con `.cazul/`. Instalar en modo manual:

```bash
claude plugin install cazul-ai@cazul-ai --config start_mode=manual
```

Cambiarlo después (o en `/plugin` → `cazul-ai` → Configure options):

```bash
echo '{"start_mode":"auto"}' | claude plugin configure cazul-ai@cazul-ai --values-stdin
```

Actualizar:

```bash
claude plugin update cazul-ai@cazul-ai
```

Apagarlo en un repo:

```bash
claude plugin disable cazul-ai@cazul-ai --scope local
```

Escribe `.cazul/` (memoria) y `docs/plans/` en tu repo, y ajustes solo con tu sí. Sin llamadas de red ni telemetría.

## Más

[Configuración](docs/guides/configuration.md) · [Desinstalar](docs/guides/uninstall.md) · [Si algo sale mal](docs/guides/troubleshooting.md) · [Technical Design](docs/technical-design/index.md) · [Contribuir](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [MIT](LICENSE)

Lleva el nombre de Costa Azul, Buenos Aires, Argentina. Por [@fboulocq](https://github.com/fboulocq).
