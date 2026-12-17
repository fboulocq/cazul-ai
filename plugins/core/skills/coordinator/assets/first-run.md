# First run: create the project memory

1. Ask once, in one question: "Versioned in Git or outside Git?" with the options *Versioned (recommended)* / *Outside Git* (for example, in a work repo or one that is not yours), the two languages (what each covers: skill `ground-rules`, «Language») and whether to keep a backlog (skill `documentation-conventions`, «Backlog»): a single line, not numbered and not a round, such as `**Project setup:** memory versioned in Git (recommended) or outside · chat in <proposed> · docs in ? · backlog yes / no`; the task's own questions follow as usual.
2. Propose `Language` from the language of the human's message. Ask for `Docs language` without inferring it or proposing a value: the existing documentation does not say which language the human wants new documents in.
3. Create `project.md` from its [template](./project-template.md), with both language lines even if equal, using only verified data (including the kit version, from the kit's `.claude-plugin/plugin.json`). Record the answers in its `Memory`, `Language`, `Docs language` and `Backlog` lines so you do not ask again. Never put backlog items in `project.md`.
4. Create `state.md` with its template (see «Continuity»), and `agent-routing.json` from the template of the skill `delegate-work`.
5. Outside Git: add `.cazul/` to `.git/info/exclude`. Versioned: add only `.cazul/agent-routing.json` (it is personal), so `git status` does not show it.
6. Claude Code: enable only the plugins this repo uses (skill `sync-setup`, «Plugins»).
