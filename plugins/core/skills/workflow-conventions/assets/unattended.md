# Unattended mode

Part of skill `workflow-conventions`, «Unattended mode», which owns the rule; the other skills name it.

- **Switch:** userConfig `unattended` = `off | local | branch` (default `off`) and a `- **Unattended:**` line in `.cazul/state.md` that only the human sets. The mode is on only when both are on and equal (`local` and `local`, or `branch` and `branch`); if either is off, or they differ, it is off: work as usual.
  - `local`: commits locally only.
  - `branch`: may also push the plan branch and open a PR, never touching `main` (the exception is in skill `ground-rules`, «Git»).
- **Scope:** it advances only plans the human approved; it never approves a plan.
- **Levels** of a change found while working (line formats: skill `workflow-conventions`):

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
  - an unclear goal: the outcome question is the human's (skill `coordinator`, «Interview»).
- **Provisional, not a stop:** a criterion or scope change, the polish task.
- **Checked when switching it on, never at night:** permission rules, `sync-setup`, first-run memory questions.
- **At a stop:**
  1. the task becomes `Blocked`;
  2. the stage gets a `Needs from human` line, or a `⏳` decision is recorded;
  3. one `🔴` line goes to `state.md` (skill `coordinator`, «Continuity»);
  4. it continues the independent tasks (the frontier);
  5. it spends no quota on the stopped step.
- **Staged plans:** with unattended on, `scope-change` recommends One pass; a Staged plan stops at each stage round.
