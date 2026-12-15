# Research: unattended mode scoping

- **Plan:** none yet (scoping)
- **Source:** researcher · haiku · 2026-12-14, 170k tokens. Repo copies read, read-only. The orchestrator checked these claims: `plan.md:5`, `coordinator:59`, `git-conventions:45`, `check_plan.ps1:25`, `plugin.json:105-112`.

## Question

How to scope unattended mode:
- userConfig `unattended` (`off | local | branch`);
- a line in `.cazul/state.md`;
- 🤖 decisions in the plan's `Decisions`;
- a fixed list of points where it must stop.

## Conclusion

- **Fits the kit.** It can be added as an option. Everything it needs already exists:
  - the userConfig key;
  - `${user_config.x}` read in skills, with an inline fallback;
  - `CLAUDE_PLUGIN_OPTION_*` read in hooks.
- **Two kinds of wait points.**
  - The orchestrator can decide many of them itself and mark each with 🤖: interview recommendations, the local commit, backlog adds, choices inside the plan.
  - About 10 are human-only and missing from the stop list (list in «Tensions», 7).
- **Biggest collision.**
  - `Decisions` is frozen after approval (`plan.md:5`).
  - The coordinator says not to approve your own decisions (`coordinator:59`).
  - The 🤖 rule needs one explicit exception, in one owner skill.
- **The 🤖 line fits.** It follows the ✅ shape. The checker does not parse Decisions bullets, so 🤖 does not break it. The checker accepts any source for `Approved` (`check_plan.ps1:698-700`).
- **At a stop:**
  - set the task to `Blocked`;
  - record the stage's `Needs from human` or a ⏳ decision;
  - add one `🔴` line to state.md Blockers;
  - keep working the frontier tasks.
- **Estimate:** 8 tasks, 568-721k. Total ~900k-1130k.

## Evidence

### 1. How userConfig reaches skills and hooks

- **Keys** are in `.claude-plugin/plugin.json:57`. Examples: `review_timing` :58-64, `parallel_implementers` :105-112, `plan_band` :113.
- **Skills** read `${user_config.KEY}` and put the default in the same sentence. Examples: `design-solution:12`, `implement-task:45`, `delegate-work:49`, `coordinator:50`, `review-changes:12-13`.
  - If the harness does not substitute it, the literal text stays and the skill uses the default.
- **Hooks** read `CLAUDE_PLUGIN_OPTION_<KEY>` with a shell default (`hooks/session-start.sh:107-108`). Tests fake it (`hooks/test-hooks.ps1:52`).
- **Real sessions:** the runner passes kit options via `--settings` (`scripts/run-session.ps1:23,431-433`).
- **Docs:** the option table is `docs/guides/configuration.md:17-27`.
- **Validation:** nothing validates userConfig keys.

### 2. Human wait points

| # | Wait point | Source | Unattended |
|---|---|---|---|
| 1 | Plan approval | `scope-change:38`; `workflow-conventions:32-33,45,140`; `implement-task:12` | STOP |
| 2 | Design pieces, Technical Design yes | `design-solution:4,40,43,50` | STOP (missing) |
| 3 | Interview questions (the kit already offers "assume my recommendations") | `interview-decisions:2,5,16` | DECIDE with 🤖; STOP on term clashes |
| 4 | Accept deferred risk | `interview-decisions:11` | STOP |
| 5 | Stage round | `interview-decisions:24-30`; `coordinator:39` | Collides with `coordinator:59` |
| 6 | Stage `Needs from human` | `plan-conventions:32`; `continuity:21,34` | STOP the stage |
| 7 | Implementer finds a model, contract, term or rule change | `implement-task:89-97` | STOP (missing) |
| 8 | Review blockers that need a choice; round 3 | `review-changes:91,100` | STOP |
| 9 | Polish task offer | `review-changes:99`; precedent backlog summary (T09, Contract change) | STOP (missing) |
| 10 | Declined Suggestions → backlog | `review-changes:99` | No decline happens: they stay in `review.md` |
| 11 | close-task adds to the backlog without asking | `close-task:33` | DECIDE, except risks |
| 12 | close-task needs no ⏳ | `close-task:18` | DECIDE with 🤖, or blocks the close |
| 13 | Verification effects (app, DB, migrate, publish, shared) | `verify-running-app:23-34` | STOP |
| 14 | Run folder; data cleanup | `verify-running-app:36,40` | DECIDE the folder; STOP before deleting data |
| 15 | Real sessions (quota) | `project.md:55,88`; `ground-rules:38-39` | STOP (missing) |
| 16 | Permission rules | `coordinator/assets/test-permission.md:2-3` | STOP; add the rules before switching it on |
| 17 | sync-setup | `sync-setup:22-28,33,43` | STOP (missing) |
| 18 | First-run memory questions | `coordinator:14-16` | STOP (missing) |
| 19 | Push, PR, merge, tag | `git-conventions:45`; `AGENTS.md:56` | STOP; `branch` needs an exception |
| 20 | Branch switch with uncommitted changes | `implement-task:22`; `git-conventions:55` | STOP (missing) |
| 21 | Local commit | `implement-task:55` | DECIDE |
| 22 | Dependencies | `dependency-conventions:39,46,69` | STOP |
| 23 | Deploy, publish | `ground-rules:40` | STOP |
| 24 | Shared resources | `ground-rules:38` | STOP |
| 25 | "Before leaving it alone" | `coordinator:40` | Checked once, when switching it on |

### 3. Decision format and checker

- **Format:**
  - `✅ <decision> — because <reason> — <who>, YYYY-MM-DD`;
  - `⏳ <options and recommendation>`.
  - Source: `conventions/plan-conventions/assets/plan.md:36-41`.
- **Checker:** only checks the section order (`check_plan.ps1:25,690`). 🤖 does not break it.
- **Glossary:** ✅ and ⏳ are not in it (`workflow-conventions:84-136`).
- **Where to define 🤖:** a glossary row and the comment of the plan template.

### 4. state.md and hooks

- **Header bullets:** `state-template.md:3-6`. `Unattended:` would go after `Plan`.
- **The SessionStart hook:**
  - prints only In flight, Next step, Blockers and Where I left off, each cut at ~700 chars (`session-start.sh:79,82-86,95`);
  - never writes files;
  - already has a mismatch-warning precedent, for autocompact (`:104-106,134-168`).
- **Blocker line:** `🔴 <what> → blocks S<NN>` (`continuity:21`).

## Tensions

1. **Frozen Decisions** (`plan.md:5`). It needs an exception, or the 🤖 decisions go to `log.md` only.
2. **Self-approval** (`coordinator:59`; `workflow-conventions:140`). Limit 🤖 to choices inside the approved criteria. Changes to the contract, model, criteria or scope always stop.
3. **Plan approval** (`coordinator:38`). It advances only plans the human approved.
4. **Stage round** (`interview-decisions:24-30`). Answering it with the recommendations is self-approval. It needs an explicit exception, or the round stops.
5. **Backlog without asking vs deferred risk** (`close-task:33`, `documentation-conventions:136,141`). The no-ask must exclude risks.
6. **Polish task** adds a task to an approved stage. STOP.
7. **Stops missing from the list:**
   - design approvals;
   - model or contract changes;
   - real-session quota;
   - permission rules;
   - sync-setup;
   - first-run memory questions;
   - polish task;
   - branch switch with uncommitted changes.
8. **Permission prompts:** the rules must be in place before it runs. Auto mode was not verified.
9. **Quota:** there is no ceiling; each implementer already runs up to ~120k.
10. **Publishing** (`git-conventions:45`, `AGENTS.md:56`). `branch` needs an exception in `git-conventions`.
11. **userConfig is per install**, not per project. The state.md line is the per-project gate, with a hook warning on mismatch.
12. **Hook visibility:** the header line is not printed, and Blockers are cut at 700 chars.
13. **Setup questions** are human-only. `Docs language` is never inferred.
14. **What to do at a stop:**
    - the task becomes `Blocked`;
    - the stage's Needs or a ⏳ decision;
    - one 🔴 line in state.md;
    - keep working the frontier;
    - spend no quota on the stopped step.

## Not verified

- The harness's `${user_config.*}` substitution and `CLAUDE_PLUGIN_OPTION_*` export: no official docs were read.
- Auto mode and its permission classifier.
- No history for hook tasks.

## Estimate

| Task | Estimate | Locations |
|---|---|---|
| T01 userConfig + option docs | 50-65k | `plugin.json:57`; `docs/guides/configuration.md:17-27`; README pair |
| T02 Rule owner: stops, 🤖 format, glossary | 76-92k | `workflow-conventions` glossary :84-136 and a new section; `ground-rules` pointer |
| T03 Orchestrator behavior and state line | 76-92k | `coordinator:38,40,59`; `continuity:21-35`; `state-template.md:6,35-37` |
| T04 Stops in interview, review, close, delegate | 90-120k | `delegate-work:49-54,72`; `interview-decisions:11,16,24-30`; `review-changes:91,99-100`; `close-task:18,33` |
| T05 Pointers: git, verification, sync-setup, dependencies | 50-65k | `git-conventions:45,55`; `verify-running-app:23-40`; `sync-setup:28,33`; `dependency-conventions:69` |
| T06 Plan format: Decisions exception, 🤖 line | 76-92k | `plan.md:5,36-41`; `log.md:37`; `plan-conventions:32` |
| T07 Hook mismatch line + scenarios | 100-130k | `session-start.sh:24,79-108`; `test-hooks.ps1` |
| T08 Docs, CHANGELOG, Technical Design | 50-65k | `CHANGELOG.md`; `processes.md:42`; README pair |
| **Tasks** | **568-721k** | |

- **Other costs:**
  - reviews 150-170k;
  - orchestrator and runs 60-90k;
  - reserve 120-150k.
- **Not counted:** one real unattended session, ~50k of quota.
- **Caveat:** the backlog plan's actuals ran 25-48 % below its estimates.
