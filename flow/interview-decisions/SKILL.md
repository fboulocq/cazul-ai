---
name: interview-decisions
description: Agree on decisions through a recoverable interview proportionate to risk. Scoping the whole change is scope-change. Use when a proposal must be defined or a specific decision requested.
---

# Interview decisions

**Outcome first.** If the goal is unclear, before step 1 ask one open question: what the human wants to reach (what changes for them when it is done). It is the exception to the options and recommendation of step 2. Unattended mode stops here (skill `workflow-conventions`, «Unattended mode»).

## Steps

1. **Build the frontier** from the plan or the proposal: empty fields, unaccepted assumptions and ⏳ decisions. When resuming, recompute it from the document without including accepted assumptions or re-asking what is already saved. Before the first round, summarize what you understood as *confirmed / assumption / to decide* so the human can correct it. If the researcher listed tensions (skill `scope-change`, step 4), they are the frontier's core.
2. **Interview** in rounds of 3 to 5 numbered questions, never more: if more remain, ask the 5 the others depend on and leave the rest for the next round. A specific decision is a single question. Questions come from the tensions; what has an obvious yes goes in one `Assumptions` block the human accepts at once, not a question each; accepted, they leave the frontier as in step 5. Accepting a deferred risk is always an explicit question; once accepted, `close-task` records it in the backlog (skill `documentation-conventions`, «Backlog»). Each question:
   1. **What is happening:** the problem in one or two sentences, without jargon (or with the term explained), and what it means for the human.
   2. **Options**, with your recommendation first.
   3. **Consequence** of the recommendation.

   «Yes» accepts the recommendation. With unattended mode on, inside an approved plan, answer the question with your recommendation and record it as `🤖` (format: skill `plan-conventions`). Never for a stage round, a deferred risk or a term clash the glossary does not settle: they stop (skill `workflow-conventions`, «Unattended mode»). If the human uses a term that clashes with the glossary or names the same thing two ways, flag it right then and ask which one stays; the decided term goes to the glossary (skill `technical-design-conventions`). Ask only if its dependencies are already decided; what can be read in the repo is found out by the agent or the researcher (skill `delegate-work`).
3. **Adjust the depth** to the risk (skill `workflow-conventions`): low, 0 or 1 round; moderate, until each criterion is verifiable; critical, until every branch is closed. In a minimal plan, one round at most is enough (skill `plan-conventions`).
4. **Save:** if the decision belongs to a plan, when you ask it note it as ⏳ in Decisions and keep it up to date. After each round, save the answers in the document (⏳ becomes ✅ in Decisions, or the matching field) and the round reached in `state.md` (skill `continuity`). With a plan (minimal, one pass or staged), also save the round in `interview.md` with its [template](assets/interview-template.md) when you ask it (questions and recommendations, `Answer` empty), and fill the answers when they arrive, so nothing lives only in the chat; link it from each ✅ that comes out of it.
5. **Check whether any frontier is left:** before rounds 4, 7, 10… (count them in `interview.md` or `state.md`, also when resuming), send only «N left; shall we continue, or do I assume my recommendations?», with no new questions in that message. On reaching the depth limit, if the answers raised the risk, reclassify it with the skill `workflow-conventions`; if not, present the remaining recommendations for the human to accept. In both cases, only the accepted recommendations stay as accepted assumptions in the document and leave the frontier.
6. **Finish** when the frontier is empty and the human confirms.

## Stage round

In a staged plan, on reaching each stage and before implementing it, hold a short round that makes its criteria verifiable:

1. **Frontier:** only that stage's criteria that are not yet verifiable and their ⏳ decisions; do not re-ask what is already saved or the other stages.
2. **Round:** 3 to 5 questions at most, with the rules of step 2.
3. **Save** as one more round in `interview.md` (`## Round N`, with `- **Stage:** S02` below the date, so the `#round-n` link does not change). What changes in that stage's criteria is updated in the plan, without reopening the others.

Unattended mode stops here: the round is the human's.

The stage has had its round when `interview.md` has one with its `Stage`. If the frontier is empty, save it anyway with «no questions: the criteria are already verifiable».
