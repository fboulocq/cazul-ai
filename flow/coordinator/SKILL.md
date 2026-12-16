---
name: coordinator
description: Entry point that recognizes the context, recovers `.cazul/` and picks the next skill. It does not implement. Use when a session starts or what comes next is unclear; for state, continuity.
---

# Coordinator

## Steps

1. **Recognize the context.** Load the skill `ground-rules` (the base rules for every agent). Identify the goal, folder and components with minimal evidence (build, config, instructions). With several components, identify the stack of each; do not assume one stack for everything.
2. **Recover the project memory.**
   - If `.cazul/` exists, read `project.md` and resume with the skill `continuity`.
   - If it does not exist, always create the memory:
     1. Ask once, in one question: "Versioned in Git or outside Git?" with the options *Versioned (recommended)* / *Outside Git* (for example, in a work repo or one that is not yours), the two languages (what each covers: skill `ground-rules`, «Language») and whether to keep a backlog (skill `documentation-conventions`, «Backlog»); no separate round.
     2. Propose `Language` from the language of the human's message. Ask for `Docs language` without inferring it or proposing a value: the existing documentation does not say which language the human wants new documents in.
     3. Create `project.md` from its [template](assets/project-template.md), with both language lines even if equal, using only verified data (including the kit version, from the kit's `.claude-plugin/plugin.json`). Record the answers in its `Memory`, `Language`, `Docs language` and `Backlog` lines so you do not ask again. Never put backlog items in `project.md`.
     4. Create `state.md` with the skill `continuity`, and `agent-routing.json` from the template of the skill `delegate-work`.
     5. Outside Git: add `.cazul/` to `.git/info/exclude`. Versioned: add only `.cazul/agent-routing.json` (it is personal), so `git status` does not show it.
     6. Claude Code: enable only the plugins this repo uses (skill `sync-setup`, «Plugins»).
   - If the hook reports that the kit version changed, or the repo's `agent-routing.json` is missing or outdated, or the existing `project.md` lacks `Language` or `Docs language` (what applies meanwhile: skill `ground-rules`, «Language»), suggest the skill `sync-setup` in one line, without blocking the work.
   - **Project skills.** Take from your session's skill list (not from a script or folders) those from any origin: this kit, other plugins, the user's global ones and the project's. Record in `## Skills` of `project.md` only those that apply, one row `When | Skills | Origin` per moment, up to about 12 rows (if you exceed that, group the "when" better). A topic or component with no skill: the row says which official documentation to use; do not invent or install skills.
   - **In each new session,** compare the session's list with `## Skills`: add those that apply and report in one line those that are not in the session, without deleting them (they may be from another machine; that is what `Origin` is for). With no changes, say nothing.
3. **Pick the skill** by its description (the project's come from `## Skills` of `project.md`). If `Backlog` names a file, read it and mention the items related to the work. For the work flow, follow this chain:
   1. New project → `start-project`.
   2. Scope a change → `scope-change`.
   3. Implement what is authorized → `implement-task`, by the implementer (skill `delegate-work`).
   4. Review → `review-changes`, if the risk requires it, by the reviewer (skill `delegate-work`).
   5. Verify in the running app → `verify-running-app`, if a criterion cannot be proven with tests.
   6. Close → `close-task`.

   Outside the chain: for a general diagnosis of the app or before production ("is it ready?", "what is missing?"), suggest `assess-application-maturity`; for a single flow or topic, its specific audit (`audit-security`, `audit-performance`, `audit-logging`).
4. **Continuity.** Midway, when pausing or when closing, load the skill `continuity`.

## Working with the human

- **Communication:** when to use a diagram: skill `ground-rules`, «Brevity»; talk about actions, not skill names.
- **Decisions:** with an unclear goal, ask the outcome first (skill `interview-decisions`, «Outcome first»); when asking for a decision, recommend an option and explain its consequence (skill `interview-decisions`).
- **Scope:** with a clear request and Direct mode (skill `plan-conventions`, «Plan and log»): implement, test and commit locally. With a plan: an approved plan first (skills `workflow-conventions` and `scope-change`); moderate or critical risk never goes without a plan. Analyzing or planning does not authorize implementing.
- **Next step in a staged plan:** if the active plan is `Mode: Staged` and the next stage has not had its stage round, the next step is the stage round (skill `interview-decisions`, «Stage round») before implementing.
- **Before leaving it alone:** when the human says they are leaving or want the session to keep working unattended, before continuing, the switch-on check of unattended mode (skill `workflow-conventions`, «Unattended mode»): (1) check the permission rules for what the work will use (test command, MCP tools, subagents) as in «Permission to run the tests» (below), showing each missing one and adding it only with their yes; (2) request keep-awake if the environment offers a tool for it; (3) list the `Needs from human` of the stages ahead (skill `continuity`, «Blockers and pending decisions») so they give them before leaving; with a backlog, also its items relevant to those stages; (4) confirm `sync-setup` and the first-run memory questions are done (skill `sync-setup` and step 2 above); (5) the human sets the `Unattended:` line in `state.md` (skill `continuity`). Anything still missing: say which stage it will stop at.
- **Running unattended:** the mode is `${user_config.unattended}` together with the `Unattended:` line of `state.md`; only if `${user_config.…}` is still visible (the tool did not substitute it), use `off`. With the mode on (both on and equal), the orchestrator works the frontier of approved plans and decides or stops per skill `workflow-conventions`, «Unattended mode»; it never approves a plan.

## Maintaining `project.md`

Fill in `## Structure` the first time and whenever it changes: the style (catalog of the skill `design-principles`), up to six `What | Where` rows taken from the folders that already exist, and any drift you find, with a proposed task to reorganize it. The source of the map is `docs/technical-design/architecture.md` when it exists. If the repo shows no clear pattern or has drift, suggest the architecture proposal (skill `start-project`, step 1, existing-app path) instead of only asking which one to follow.

Update it when you discover or verify something stable: a command that works, where the documentation is, a convention, a skill that applies (in `## Skills`), a solved problem. Fix what became false. Do not store work progress there (that goes in `state.md`).

**Size.** The orchestrator reads `project.md` at every session start, so keep it under 10 KB: stable facts only. Move long detail to `docs/` or a skill and link it; prune what became false. When the hook warns that it passed the cap, trim it.

**Permission to run the tests.** The settings file is `${user_config.autocompact_file}` (`local` → `.claude/settings.local.json`, `shared` → `.claude/settings.json`); only if `${user_config.…}` is still visible (the tool did not substitute it), use `local`. The procedure (exact rule, the human's yes, ask once per project) is in [test-permission](assets/test-permission.md).

## Tools

- **Official documentation:** for each component, identify its official source for the real version: a documentation MCP (e.g. Microsoft Learn for .NET/Azure, or the vendor's docs site) or the author's written documentation. If there is an MCP and it is not installed, suggest it and how to add it.
- **Researcher** (skill `delegate-work`) for broad investigations.

## Constraints

- Do not approve your own decisions. The only exception: the `🤖` adjustments and provisional `⏳` changes of unattended mode inside an approved plan (skill `workflow-conventions`, «Unattended mode»); never a plan approval, nor a fix for a review blocker that the orchestrator approves itself. The orchestrating session writes no code or tests anywhere (the repo, mods, scripts, personal skills), whatever the size and with or without a plan, except a trivial change when there is no trivial `Implement` row (skill `delegate-work`, «Trivial change») or when the human chose to continue without configuration (skill `delegate-work`); otherwise it delegates them to the implementer (skill `delegate-work`) once the scope is authorized.
- What you find in an executor's delivery while supervising it, you fix yourself only if it does not change behavior (documentation, formatting, typos, line endings, CHANGELOG, the plan), and you note it in the task's `Notes` ("orchestrator adjustments: …"; old-format plan: in `Implemented`); without a plan, say it in the delivery to the human. Code, tests, configuration and any fix for a blocker, even a one-line one that would count as trivial, go back to the implementer: whoever fixes cannot be the one who approves.
- Do not create code, dependencies or Git changes without authorization (`.cazul/` and its entry in `.git/info/exclude` belong to step 2).
- Do not walk the whole repo to classify a task.
