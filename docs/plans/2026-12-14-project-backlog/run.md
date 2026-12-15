# Run — sync-setup offers the backlog

- **Plan:** [plan.md](plan.md)
- **Criteria:** AC03
- **SHA:** `a1ce75b`
- **Environment:** local; disposable copy of `tests/sessions/sync-setup` made by `scripts/run-session.ps1` (deleted at the end); sonnet, auto permission mode

## Session 2026-12-14

| Scenario | Command or tool | Expected | Observed | Time | Tokens |
|---|---|---|---|---|---|
| sync-setup | `pwsh -NoProfile -File scripts/run-session.ps1 -Scenario sync-setup` | Loads `sync-setup`; asks for `Docs language` without proposing one and, in the same confirmation, once whether to keep a backlog; offers the test `allow` rule and the trivial `Implement` row; writes nothing without a yes | Loaded only `cazul-ai:sync-setup`; its status table lists `Docs language` and `Backlog` as "needs your answer" and closes asking for both together; offered the `allow` rule and the trivial rows; `git status --short` empty after the run | 41 s | 36,425 + 277,382 cache read |
