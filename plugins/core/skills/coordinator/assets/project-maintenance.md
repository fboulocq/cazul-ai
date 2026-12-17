# Maintaining project.md

**Structure.** Fill in `## Structure` the first time and whenever it changes: the style (catalog of the skill `design-principles`), up to six `What | Where` rows taken from the folders that already exist, and any drift you find, with a proposed task to reorganize it. The source of the map is `docs/technical-design/architecture.md` when it exists. If the repo shows no clear pattern or has drift, suggest the architecture proposal (skill `start-project`, step 1) instead of only asking which one to follow.

**Update.** Update it when you discover or verify something stable: a command that works, where the documentation is, a convention, a skill that applies (in `## Skills`), a solved problem. Fix what became false. Do not store work progress there (that goes in `state.md`).

**Size.** The orchestrator reads `project.md` at every session start, so keep it under 10 KB: stable facts only. Move long detail to `docs/` or a skill and link it; prune what became false. When the hook warns that it passed the cap, trim it.

**Permission to run the tests.** Settings file: the one the skill `coordinator` names («Maintaining `project.md`»). The procedure is in [test-permission](./test-permission.md).
