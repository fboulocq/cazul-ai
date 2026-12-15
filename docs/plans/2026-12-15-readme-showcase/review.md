# Review — README that shows real evidence, and a repo people can find

- **Plan:** [plan.md](plan.md)

## S01 — round 1

- **What happened:** `main..18306ad` · Claude Code · opus · low · no blockers
- **Impact:** AC03 (wording only); AC01-AC04 met

| ID | Type | Location | Fact and source | Consequence | Closes when | State |
|---|---|---|---|---|---|---|
| F01 | Suggestion | `README.md:13,17`, `README.es.md:13,17` | Called a quote, but the source's `Evidence: [run.md](run.md#session-2026-12-14)` (`v1.1.0` `project-backlog/plan.md:54`) was shown as plain «run.md» | The verbatim claim is not strictly true | The link is kept, pinned to `v1.1.0` | Closed in `87f4cdc` |
| F02 | Suggestion | `README.md:60`, `README.es.md:60` | The unattended box cites 47-59k, from the backlog plan's summary; its own `summary.md:73` says 44-55k | A reader checking the linked summary does not find the figure | The box uses the unattended plan's 44-55k | Closed in `87f4cdc` |
| F03 | Suggestion | `README.md:105`, `README.es.md:105` | «What it touches» names only the `.cazul/` exclude line; `uninstall.md:32` also covers `agent-routing.json` for versioned memory | The footprint is understated for versioned memory | Both cases named | Closed in `87f4cdc` |
