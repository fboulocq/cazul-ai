# Interview: frontier, saving and stage round

Part of skill `coordinator`, «Interview». Read it when an interview runs over a plan or a proposal.

## Frontier

- Build it from the plan or the proposal: empty fields, unaccepted assumptions and ⏳ decisions. If the researcher listed tensions (skill `scope-change`, step 4), they are its core.
- When resuming, recompute it from the document: do not include accepted assumptions or re-ask what is already saved.
- Before the first round, summarize what you understood as *confirmed / assumption / to decide* so the human can correct it.
- Ask a question only if its dependencies are already decided; what can be read in the repo is found out by you or the researcher (skill `delegate-work`).
- Finish when the frontier is empty and the human confirms.

## Depth

By risk (skill `workflow-conventions`): low, 0 or 1 round; moderate, until each criterion is verifiable; critical, until every branch is closed. A minimal plan, one round at most.

Before rounds 4, 7, 10… (count them in `interview.md` or `state.md`, also when resuming), send only «N left; shall we continue, or do I assume my recommendations?», with no new questions. On reaching the depth limit, if the answers raised the risk, reclassify it; if not, present the remaining recommendations for the human to accept. Only accepted recommendations stay, as accepted assumptions, and leave the frontier.

## Saving

- A decision that belongs to a plan is noted as ⏳ in Decisions when you ask it; after each round, ⏳ becomes ✅ (or the matching field) and the round reached goes to `state.md`.
- With a plan (minimal, one pass or staged), save each round in `interview.md` with its template (skill `workflow-conventions`, «Plan templates») when you ask it, `Answer` empty, and fill the answers when they arrive; link it from each ✅ that comes out of it.
- An accepted deferred risk is recorded by `close-task` in the backlog (skill `documentation-conventions`, «Backlog»).
- A term that clashes with the glossary, or one thing named two ways: flag it right then and ask which stays; the decided term goes to the glossary (skill `technical-design-conventions`).

## Stage round

In a staged plan, on reaching each stage and before implementing it, a short round makes its criteria verifiable:

1. **Frontier:** only that stage's criteria that are not yet verifiable and their ⏳ decisions.
2. **Round:** 3 to 5 questions, same rules.
3. **Save** as one more round in `interview.md` (`## Round N`, with `- **Stage:** S02` below the date). What changes in that stage's criteria is updated in the plan, without reopening the others.

The stage has had its round when `interview.md` has one with its `Stage`; with an empty frontier, save it anyway with «no questions: the criteria are already verifiable». Unattended mode stops here: the round is the human's.
