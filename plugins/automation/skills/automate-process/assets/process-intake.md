# Process intake: <process name>

Fill it with the person, in rounds as in skill `coordinator`, «Interview». Mark unknowns as `?`, do not guess.

- **Goal:** what the process achieves, in one sentence.
- **Who asks for it, and how often:** <person or team> · <frequency or trigger>

## Steps as done today

| # | Step (as the person does it) | System | Input | Output | Risk |
|---|---|---|---|---|---|
| 1 | | | | | read-only / writes to <where> / none |

Risk: any step touching production is read-only; any step writing elsewhere needs confirmation.

## Inputs and outputs

- **Inputs the process receives each time:** <what changes per run>
- **Outputs it leaves:** <files, records, messages, where>

## Systems and access

- **Systems touched:** <databases, apps, services>
- **How the person connects today:** <MCP, CLI, script; never the credential itself>
- **Missing connectors:** <what would need building; named, not built>

## Closing

- **Closing check:** <what proves it worked>
- **Output template:** <what the person sees at the end; see `output-template-example.md`>

## Split (after the interview)

- **Existing skills, MCPs, scripts reused:** <list>
- **Proposal:** one skill / chained skills / orchestrator + parts, with the reason.
- **Location:** `~/.claude/skills/` unless the person picks another.
