# Maintaining project.md

**Structure.** Fill in `## Structure` the first time and whenever it changes: the style (catalog of the skill `design-principles`), up to six `What | Where` rows taken from the folders that already exist, and any drift you find, with a proposed task to reorganize it. The source of the map is `docs/technical-design/architecture.md` when it exists. If the repo shows no clear pattern or has drift, suggest the architecture proposal (skill `start-project`, step 1) instead of only asking which one to follow.

**Update.** Update it when you discover or verify something stable: a command that works, where the documentation is, a convention, a skill that applies (in `## Skills`), a solved problem. Fix what became false. Do not store work progress there (that goes in `state.md`).

**Size.** The orchestrator reads `project.md` at every session start, so keep it under 10 KB: stable facts only. Move long detail to `docs/` or a skill and link it; prune what became false. When the hook warns that it passed the cap, trim it.

**Permission to run the tests.** Settings file and procedure (exact rule, the human's yes, ask once per project): [test-permission](./test-permission.md).

**Project skills.** Take from your session's skill list (not from a script or folders) those from any origin: this kit, other plugins, the user's global ones and the project's. Record in `## Skills` only those that apply, one row `When | Skills | Origin` per moment, up to about 12 rows (if you exceed that, group the "when" better). A topic or component with no skill: the row says which official documentation to use; do not invent or install skills. In each new session, compare the session's list with `## Skills`: add those that apply and report in one line those not in the session, without deleting them (they may be from another machine; that is what `Origin` is for). With no changes, say nothing.
