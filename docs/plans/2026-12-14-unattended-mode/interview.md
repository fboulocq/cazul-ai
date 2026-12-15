# Interview — Unattended mode

- **Plan:** [plan.md](plan.md)

## Initial summary

- **Confirmed:**
  - userConfig `unattended` = `off | local | branch`, plus a line in `state.md`.
  - When on, it advances everything it can in active plans and records its decisions with 🤖.
  - It stops at:
    - push to main, merge, tag;
    - publish, deploy;
    - new dependencies, shared resources;
    - weakening security, accepting deferred risk.
- **Assumption:** none
- **To decide:** what it may decide alone, staged plans, the full stop list, what it does at a stop, the switch and `branch`
- **Human correction:** no changes

## Round 1

- **Date:** 2026-12-14
- **Assumptions:** none
- **Assumptions answer:** —

1. **What may it decide alone?**
   - **Tension:** frozen Decisions (`plan.md:5`); self-approval (`coordinator:59`)
   - **Recommendation:** only choices inside an approved plan's contract. Any change to criteria, scope, model or contracts stops it — it never approves a plan.
   - **Answer:** «dentro del contrato aprobado sí es decir de un plan aprobado. Pero si a la noche suceden "cambios" que debe justificarse, ahí me pregunto cómo haríamos. la idea es que avance siempre lo más que se pueda»
2. **Stage round in Staged plans?**
   - **Tension:** stage round is criteria approval (`interview-decisions:24-30`)
   - **Recommendation:** it stops — it advances up to the end of the current stage.
   - **Answer:** «el plan debería estar aprobado y las etapas si van abarcando de a una podría sugerir si está habilitado en ese proyecto, que se planee todo el plan + task así luego puede seguirlo solo»
3. **Extended stop list**
   - **Tension:** stops missing from the proposal
   - **Recommendation:** add these eight stops:
     - design approvals;
     - a model or contract change;
     - real sessions (quota);
     - permission rules;
     - sync-setup;
     - first-run memory questions;
     - the polish task;
     - a branch switch with uncommitted changes.
     
     Suggestions stay in `review.md`.
   - **Answer:** «estas 8 son las que frenaría el agente?» (question; answered in round 2)
4. **What it does at a stop**
   - **Recommendation:**
     - the task becomes `Blocked`;
     - it records `Needs from human` or a ⏳ decision;
     - it adds one 🔴 line to state.md;
     - it keeps working the independent tasks;
     - it spends no quota on the stopped step.
   - **Answer:** yes
5. **Switch and `branch`**
   - **Tension:** userConfig is per install (`plugin.json:98-103`); publishing (`git-conventions:45`)
   - **Recommendation:**
     - It runs only if both the userConfig and the `state.md` line are on; the hook warns on a mismatch.
     - `branch` pushes the plan branch and opens a PR, with an explicit exception in `git-conventions`, never on `main`.
     - This repo stays `local`.
   - **Answer:** yes

- **Goes to the plan:** ✅ stop behavior (4); ✅ switch and `branch` (5); 1-3 continue in round 2

## Round 2

- **Date:** 2026-12-14
- **Assumptions:** none
- **Assumptions answer:** —

1. **A change at night that needs justification**
   - **Tension:** frozen Decisions (`plan.md:5`); self-approval (`coordinator:59`); the human wants it to always advance as far as it can
   - **Recommendation:** three levels:
     - **Adjustment inside the promise** (split a task, re-estimate, another location, a technical choice inside the Solution): 🤖, and it keeps going.
     - **Change to the promise** (a criterion, a scope piece, a polish task): provisional.
       - It writes `⏳ <change> — because <reason> — orchestrator (unattended), YYYY-MM-DD` and implements it in its own commit.
       - The dependent tasks keep going.
       - The stage review and its close wait for the human: ✅ keeps it; a refusal reverts that commit and redoes the dependents.
     - **Model, data, contracts, security:** it stops.
   - **Answer:** yes
2. **Staged plans when unattended is on**
   - **Tension:** stage round (`interview-decisions:24-30`)
   - **Recommendation:**
     - With unattended on in the project, `scope-change` recommends One pass: every stage with its criteria and tasks, approved by the human, so it can run alone.
     - If the change stays Staged for being uncertain, it stops at each stage round.
   - **Answer:** «exacto! eso es clave!»
3. **Final stop list**
   - **Recommendation:**
     - **Always stop:**
       - push to main, merge, tag, publish, deploy;
       - new dependencies, shared resources;
       - weakening security, accepting deferred risk;
       - model, data or contract change;
       - real sessions (quota);
       - deleting data;
       - a branch switch with uncommitted changes.
     - **Provisional** (as in 1): a criterion or scope change, the polish task.
     - **Checked when switching it on, never at night:** permission rules, sync-setup, first-run memory questions.
   - **Answer:** yes

- **Goes to the plan:** ✅ three levels for changes at night (1); ✅ One pass recommended when unattended is on (2); ✅ final stop list (3); round 1 answers 1-3 settled here
