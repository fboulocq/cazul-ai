# Research — README showcase: tensions in the repo

- **Plan:** [plan.md](../plan.md)
- **Source:** Claude Code · haiku · 2026-12-15

## Question

Which kit rules, checks, links and risks constrain redoing `README.md` and `README.es.md` around real artifacts, replacing `coast.png` and the `hl-*.png` icons, and improving discoverability.

## Conclusion

It can be done inside the repo: only the two READMEs reference the images, and no check covers README links, anchors or images. The main tensions: a real «catch up» is in Spanish and cannot go into the English README; the unattended plan's evidence is skill text, not runs, so it contradicts the README claim; a raw capture leaks the local path, the session's other skills and stale state; the README flow duplicates `docs/skills.md`; topics, social preview and Pages are publishing and need the human.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| Only `README.es.md` and `ACKNOWLEDGMENTS.es.md` are Spanish; the pair changes in the same commit | Fact | `AGENTS.md:46-47`, `CONTRIBUTING.md:30` |
| Plan terms (AC01, S01, `Blocked`, `🤖`, `⏳`) are defined in the glossary, not in the README | Fact | `conventions/workflow-conventions/SKILL.md:84-133` |
| README says each criterion closes with its test or app run | Fact | `README.md:40`, `README.md:87` |
| The unattended plan's criteria cite skill text; no real run was made | Fact | `docs/plans/2026-12-14-unattended-mode/plan.md:81-131`, its `summary.md` «Accepted limits» |
| The backlog plan has a criterion proven by a real session | Fact | `docs/plans/2026-12-14-project-backlog/plan.md:54`, its `run.md` |
| Task SHAs in plans are not ancestors of `main` (PR #2 was squashed) | Fact | `git merge-base --is-ancestor` |
| A topic lives in one document; the README flow duplicates `docs/skills.md` | Fact | `conventions/documentation-conventions/SKILL.md:8`, `README.md:98-129` |
| No absolute local paths and no personal data in docs | Fact | `conventions/documentation-conventions/SKILL.md:41,60` |
| `check-skills.ps1` checks links only in `SKILL.md`; CI has no link or image check | Fact | `scripts/check-skills.ps1:106-112`, `.github/workflows/checks.yml` |
| `#install` and `#options` anchors are used from the guides and README | Fact | `docs/guides/configuration.md:3`, `docs/guides/troubleshooting.md:3`, `README.md:96` |
| `coast.png` and `hl-*.png` are used only by the two READMEs; `banner.png` also by `readme-example.md` | Fact | `README.md:5,38-58,92`, `conventions/documentation-conventions/assets/readme-example.md:6` |
| `write-skill` reads the categories from the README | Fact | `meta/write-skill/SKILL.md:15` |
| `readme-example.md` is already behind (1.0.0, no Highlights) | Fact | `conventions/documentation-conventions/assets/readme-example.md:11,26` |
| `plugin.json` has `repository` but no `homepage` | Fact | `.claude-plugin/plugin.json:128` |
| A real session spends quota (~50k) | Fact | `docs/guides/run-session.md:5`, `docs/backlog.md` BL-02 |

## Tensions

- A real «catch up» runs in es-AR: the English README needs an English artifact or a labeled translation (`AGENTS.md:46`).
- The unattended plan's evidence is skill text; showing it next to «closes with its test or app run» contradicts `README.md:40,87`. The backlog plan has a real run (`run.md`).
- A raw capture shows the absolute workspace path, the full session skill list (other plugins) and stale `state.md` lines (`documentation-conventions:41,60`).
- Plan excerpts link `tasks/…` relatively and cite squashed SHAs: links must be rewritten to repo paths.
- The README flow and `docs/skills.md` draw the same flow (`documentation-conventions:8`).
- Per-plan numbers go stale with each plan; the README method claim does not need them (`README.md:55`).
- GitHub topics, social preview and a Pages site are publishing (`AGENTS.md` «Constraints»); Pages would duplicate the README.
- Anchors used by the guides and the Spanish README break silently if headings change; nothing checks them.
- `readme-example.md` is in `documentation-conventions`: changing it is touching another skill (ask first).

## Not verified

- No rendering, link check or real session was run.
- GitHub topics, social preview and Pages status were not inspected.
