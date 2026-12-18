<!-- Labels in English; the text of each item in the `Docs language` (skill `ground-rules`, «Language»). One line per item: `- BL-01 — <what> — <why it was left / risk> — origin: <link> — YYYY-MM-DD`. Take the ID from `Next ID` and raise it; never reuse one. Delete an item when it is done or dropped. An audit finding links the analysis path, not only its ID. Rules: skill `documentation-conventions`, «Backlog». -->
# Backlog

Next ID: BL-17

- BL-07 — Evaluate taking the kit to other agents (beyond Claude Code) — kit is tied to Claude Code today; the human does not rule out expanding — origin: chat — 2026-12-15
- BL-08 — The implementer preloads only the executor part of `implement-task` — saves ~1-1.5k per implementer against 60-80k plus review — origin: [plan](plans/2026-12-16-diagrams-and-doc-split/plan.md#out-of-scope) — 2026-12-16
- BL-09 — Run the real `design-new-project`, `design-decline` and `sync-setup` sessions, and try the diagram trigger in a chat — the split, the `later` answer and the MCP trimming are proven only by text and offline tests; the real sessions use quota — origin: [summary](plans/2026-12-16-diagrams-and-doc-split/summary.md#accepted-limits) — 2026-12-16
- BL-10 — Skill `automate-process` in a domain plugin `cazul-ai-automation`: interviews a person on a repetitive work process, marks risky steps, decides one or several skills and writes them with `write-skill` and assets — the human already automates job processes this way and no other kit offers it; needs its own plan — origin: [idea](../.cazul/research/automate-process.md) — 2026-12-17
- BL-11 — Eval cost keeps growing (a full Sonnet suite is about 23M cache-read tokens): cheaper protocol (kit-only arm with stored baselines, fewer cases per change, watch spend per batch) — origin: chat — 2026-12-17
- BL-12 — new-project-idea stays at 40%: the round has 5 questions, but the last one is open, mixes several asks and has no recommendation; counting the outcome question inside the cap (run 58) did not move it — make the question shape hold on every question in `start-project` discovery, or loosen the case — origin: [RUNS.md](../plugins/core/evals/RUNS.md) runs 52, 58 — 2026-12-17
- BL-16 — `coordinator` is 7.6k characters after the trim (run 57), still over the 6k cap; the next cuts touch lines evals depend on — origin: [RUNS.md](../plugins/core/evals/RUNS.md) run 57 — 2026-12-17
