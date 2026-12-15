# Research — Discoverability of the repo

- **Plan:** [plan.md](../plan.md)
- **Source:** Claude Code · haiku · 2026-12-15

## Question

How a third-party Claude Code plugin gets found: the Anthropic directory, GitHub topics and social preview, GitHub Pages and Google Search Console, community lists, and README practices GitHub documents. Official sources only.

## Conclusion

- **Anthropic directory:** listing is by submission at claude.ai/directory/manage (paid plan; public repo; automated validation plus a human review). PRs to `anthropics/claude-plugins-official` are not monitored. Run `claude plugin validate --strict` first.
- **GitHub:** default search matches name, description and topics, not README content. There are up to 20 topics. The social preview is set in the UI only.
- **Google:** a GitHub Pages project site can be verified in Search Console as a URL-prefix property (HTML tag or file); a `github.com/<user>/<repo>` page cannot. Indexing is never guaranteed.
- **awesome-claude-code:** only through its web issue form, made by a human; the repo needs 14 days since its first commit plus active development, or 100 stars.

## Evidence

| Claim | Kind | Source |
|---|---|---|
| Submit plugins at claude.ai/directory/manage; PRs to the official repo are not monitored | Fact | https://github.com/anthropics/claude-plugins-official |
| Any paid plan can submit; the repo must be public; automated scan plus human review of a new listing | Fact | https://claude.com/docs/directory/publish |
| `claude plugin validate --strict` exits 1 on warnings; pre-submission checklist | Fact | https://claude.com/docs/plugins/pre-submission-checklist.md |
| `homepage` and `repository` belong in `plugin.json`; `homepage` must be a URL | Fact | https://code.claude.com/docs/en/plugins/publish |
| Topics: lowercase, ≤50 chars, ≤20 per repo | Fact | https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/classifying-your-repository-with-topics |
| Repo search matches name, description and topics; content inside the repo is not searched | Fact | https://docs.github.com/en/search-github/searching-on-github/searching-for-repositories |
| Social preview: PNG/JPG/GIF under 1 MB, 1280×640 best, UI only | Fact | https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/customizing-your-repositorys-social-media-preview |
| URL-prefix properties verify by HTML file or HTML tag | Fact | https://support.google.com/webmasters/answer/9008080?hl=en |
| No guarantee a site is indexed | Fact | https://developers.google.com/search/docs/fundamentals/seo-starter-guide |
| A `github.com` repo page cannot be verified in Search Console | Hypothesis | — |
| awesome-claude-code: issue form only, human-made, 14 days + activity or 100 stars | Fact | https://raw.githubusercontent.com/hesreallyhim/awesome-claude-code/main/CONTRIBUTING.md |
| Relative image paths follow the branch; anchors are lowercased, hyphenated; `<picture>` supported | Fact | https://docs.github.com/en/get-started/writing-on-github/getting-started-with-writing-and-formatting-on-github/basic-writing-and-formatting-syntax |
| `#gh-dark-mode-only` / `#gh-light-mode-only` fragments pick an image per theme | Fact | https://blog.github.com/changelog/2022-05-19-specify-theme-context-for-images-in-markdown/ |

## Not verified

- GitHub rules for the description and homepage fields (docs page 404); repo search ranking factors.
- An `anthropics/claude-plugins-community` marketplace (search snippet only).
- Contribution rules of other lists (ComposioHQ/awesome-claude-plugins, jqueryscript/awesome-claude-code, Chat2AnyLLM/awesome-claude-skills).
- Indexing time for a GitHub Pages site.
