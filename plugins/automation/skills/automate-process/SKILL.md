---
name: automate-process
description: Turn a repetitive work process into agreed, tested skills by interviewing the person, marking risks and splitting it. Use when someone wants to automate a process they do by hand.
---

# Automate process

Turns a process a person does by hand into skills they can run. You interview, mark the risks, agree the split and try the result. Writing the skill files is `write-skill`, never yours.

## Steps

1. **Interview.** Fill the [intake](assets/process-intake.md) with the person: steps as done today, inputs and outputs, systems touched, frequency, who asks for it. Rounds and question shape as in skill `coordinator` («Interview», «Question»); ask what the rest depends on first. With the first round, state the rules of «Constraints» that apply as one `Assumptions` block (production read-only, writes elsewhere confirmed, no credentials in the skill); nothing is asked outside the round. Any repetitive process doable with the available tools qualifies, not only software.
2. **Mark the risky steps.** Mark each step that touches a real system in the intake's `Risk` column and apply the rules in «Constraints». Show the list to the person.
3. **Agree the closing check and the output template.**
   - Check: the step that proves the process worked («verify the database»); it is always the last step.
   - Template: what the person sees at the end instead of the raw detail of each step. Draft it from the [example](assets/output-template-example.md) and have the person adjust it.
4. **Propose the split.** Look at what exists first: the person's skills, MCPs, scripts. Then propose one skill, several chained, or one that orchestrates others, with the reason. Name each MCP or connector the process lacks; do not build it. Write nothing until the person says yes to the split, the check and the template; silence or a vague reply is not a yes.
5. **Hand the writing to `write-skill`** with the agreed steps, the risk rules, the closing check, the output template and the assets (scripts, template, check). Where: `~/.claude/skills/` unless the person picks another place.
6. **Try it once with the person,** in development or as a dry run, step by step. Adjust the skills with `write-skill` until the person accepts the result and the output template. Only then is it done.

## Constraints

- Production is read-only: no step writes there. Reading is allowed.
- Confirm with the person before any step that writes anywhere else, in the trial and in the generated skill.
- Credentials never go inside a skill, asset or script: use environment variables, an MCP or the person's existing tools.
- Every generated process ends with the agreed closing check and the agreed output template.
- Default location is `~/.claude/skills/`; ask before writing anywhere else.
- The trial with the person is mandatory; no skill is called done without it.
- Never write skill files yourself; that is `write-skill`.
- Missing MCPs or connectors are named, not built.
- Never schedule the process (cron, CI): out of scope; the person can schedule the skill afterwards.
