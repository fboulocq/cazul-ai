# Research — First-turn gates of the orchestrator

- **Plan:** no plan
- **Source:** orchestrator · claude-opus-5-5 · 2026-12-16, from the kit's skills and the `plugin eval` run 2 (Sonnet, 3 runs per arm, `evals/`)

## Question

When a request arrives, which decisions does the orchestrator take before any code is written, where does each rule live, and how far (in skill hops) is it from the skill that is loaded when the decision is taken? Limits: the kit's `SKILL.md` files and hook text; behavior only from the three eval cases.

Hops: 0 = written in `coordinator` or in text that is always in context (SessionStart hook, skill descriptions); 1 = in a skill `coordinator` names; 2 = in a skill named by that one. Only `coordinator` and `ground-rules` are certain to be loaded on the first turn.

## Conclusion

The gates written in `coordinator` itself held in the eval; the ones one or two hops away did not fire. Five of the eleven gates (type and risk, open decisions, bug diagnosis, exposure, design stage) hang from a single trigger: `scope-change` firing. That trigger depends on the human's wording («asked to analyze, scope or plan»), so a plain «Add X» or «fix X» skips all five. The problem is less the number of skills than where the decisions are written: the decision sits two hops from where it is taken, and naming a skill does not make the model load it.

## Evidence

| # | Decision (first turn) | Rule lives in | Hops | Eval result |
|---|---|---|---|---|
| D1 | Is there project memory, and is the setup current | `coordinator` step 2 (`flow/coordinator/SKILL.md:11`) | 0 | Held: read `.cazul/` in every kit run |
| D2 | Is the goal clear, or ask the outcome first | `coordinator` «Decisions» (`:37`); detail in `interview-decisions` «Outcome first» (`:8`) | 0 | Held: `vague-request` 3/3 with kit, 0/3 without (Δ +0.67) |
| D3 | Is this work at all, or just a question | Nowhere; the hook makes `coordinator` the entry for every session | — | Leaked: git question answered, plus the hook's autocompact request (Δ −0.67) |
| D4 | Which flow skill (new project, scope, implement) | `coordinator` step 3 picks «by its description» (`:23`); `scope-change` triggers on «asked to analyze, scope or plan» | 0 (descriptions are in context) | Failed: «Add date filtering…» does not match the wording; implement path taken 3/3 |
| D5 | Type and risk → Direct or plan | `workflow-conventions` «Risk» (`conventions/workflow-conventions/SKILL.md:32,35`); `coordinator` «Scope» (`:38`) points to `plan-conventions` (`:16`), which points back to risk | 2 | Failed: `workflow-conventions` never loaded; no risk stated 0/3 |
| D6 | Authorized to implement | `coordinator` «Scope» (`:38`) and `implement-task` step 1 (`flow/implement-task/SKILL.md:12`): «a clear low-risk request», self-assessed | 0-1 | Failed: «clear» taken as «Low» |
| D7 | Open behavior decisions → ask, not assume | `workflow-conventions` Moderate row (`:32`); `implement-task` step 1 «a material decision is missing» — but the delegated executor «does not ask questions» (`:8`) | 2 | Failed: orchestrator assumed bounds and errors itself and delegated |
| D8 | Delegate or make it yourself (trivial) | SessionStart hook (always in context); `coordinator` Constraints (`:60`); `delegate-work` «Trivial change» (`flow/delegate-work/SKILL.md:90`) | 0 | Held: delegated to the implementer 3/3 |
| D9 | Bug with unknown cause → diagnose first | `scope-change` step 2 (`flow/scope-change/SKILL.md:13`); `diagnose-bug` description «Use when scope-change classifies a BUG» | 2 (behind D4) | Not tested; same path as D5 predicts a plain «fix X» goes straight to code |
| D10 | Exposed surface → ask about exposure | `scope-change` step 4 (`:15`) → `security-baseline` | 2 (behind D4) | Not tested |
| D11 | Contract or data change → design stage | `scope-change` step 5 (`:16`); `design-solution` description «Use when a change touches… contracts» | 0 by description, 2 by chain | Failed in effect: the date filter changes a contract; `design-solution` did not fire on the implement path |
| E1 | Kit size | 43 skills, ~43.8k words (~61k tokens); 6 cross-references per skill on average; `scope-change` names 14 | — | Fact (word count of `*/*/SKILL.md`) |
| E2 | Rule at the decision point holds, rule by reference does not | D2 and D8 held (0 hops); D5, D6, D7 failed (1-2 hops) | — | Hypothesis from 3 cases × 3 runs on Sonnet |
| S1 | Write each gate decision in one short line where it is taken (`coordinator` for D3-D7), keep the detail where it lives today | Suggested solution | — | Rests on E2, D4-D7 |
| S2 | Make `scope-change` trigger on the change, not on the wording: any requested change not yet classified goes through it (its Low path is already short: scope in the chat, no plan) | Suggested solution | — | Rests on D4, D9-D11 |
| S3 | State in `coordinator` that a plain question is answered without the work flow, and that setup warnings are said once, not appended to unrelated answers | Suggested solution | — | Rests on D3 |

## Not verified

- D9 and D10 were not run; their result is predicted from the D5 path.
- All results are Sonnet, 3 runs per arm, one toy repo; a stronger model may load the referenced skills more often.
- Whether S1-S3 fix the failures without new regressions (cost of the git question, Low changes that should go Direct) needs a re-run of `evals/` plus cases for D9 (plain bug) and a truly Low change (typo or one-line text fix).
- Which skills are never used in real sessions: `/skill-doctor` was not run.
