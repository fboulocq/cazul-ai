---
name: <verb-noun>
description: <What it does in one sentence>. Use when <situation that triggers it>.
---

# <Name>

## Steps

1. **<Action>.** <What to do, with what input>.
2. **<Action>.** <...>
3. **<Deliver>.** <Output format; use [template](assets/<file>) if applicable>.

## Tools

- **<MCP / subagent / official site>**: <for which step>.

## Constraints

- Never <risky action>. Ask first.
- Do not <out-of-scope action>.

<!--
Full example (skill created from the human's steps):

---
name: summarize-hackernews
description: Filter news on a page about agents and AI and produce an HTML report in plain terms. Use when a news URL is given to summarize.
---

# Summarize HackerNews

## Steps

1. **Open the page** received in the browser.
2. **Filter** only news about agents and AI.
3. **Create an HTML report** explaining each item in plain terms, with the [template](assets/report.html).

## Tools

- **Claude in Chrome** or **Playwright MCP**: open and read the page.

## Constraints

- Do not log in or publish anything on the site.
-->
