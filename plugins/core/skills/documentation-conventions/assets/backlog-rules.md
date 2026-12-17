# Backlog rules

Part of skill `documentation-conventions`, «Backlog».

The work worth doing that no plan carries, in one file that outlives the plans. It holds open work, not decisions.

- **Offer:** once, in the same question as the project memory (skill `coordinator`); never created without the human's yes. A refusal is noted with the date in `.cazul/project.md` as `no backlog (declined YYYY-MM-DD)` and not offered again.
- **File:** `docs/backlog.md` ([template](backlog.md)). Content in `Docs language`, labels in English (skill `ground-rules`, «Language»).
- **Counter:** the file opens with `Next ID: BL-NN`. IDs are never reused; the counter survives an empty file.
- **Item:** one line, `- BL-01 — <what> — <why it was left / risk> — origin: <link> — YYYY-MM-DD`. The link points to the plan, review, decision or analysis it came from.
- **Enters:**
  - Out of scope but worth doing.
  - Review Suggestions the human declined.
  - Accepted deferred risks: the decision stays in the plan and the item links it.
  - Baseline controls left for later (skills `security-baseline`, `observability-baseline`).
  - Audit findings worth doing, linked with the analysis path: their IDs restart per analysis.
  - A Technical Design the human left for later (skill `technical-design-conventions`, «Technical Design»).
- **Never enters:** blockers, missing mandatory controls, unconfirmed hypotheses (`Hypothesis` or `Unverified` findings).
- **Done or dropped:** the item is deleted; Git and `CHANGELOG.md` keep the history.
- **Who writes:** `close-task`, which adds items without asking, lists them in the close report and deletes those the plan resolved; `scope-change`, when the human answers «not now» to the Technical Design. **Who reads:** `coordinator` and `scope-change`. Their steps live in those skills.
