---
name: create-business-slides
description: Create a short HTML presentation explaining to business the value of technical improvements, with figures and a visual walkthrough. Use when presenting technical results to non-technical people.
---

# Create business slides

Technical changes translated into benefits that business understands, in a self-contained, navigable HTML.

## Steps

1. **Context.** Audience, main message, duration and where it is presented. Ask only what changes the result. For 5 to 10 minutes, few slides and one idea per slide.
2. **Location.** Edit an existing presentation in place. A new one goes in the given path or the repo's convention; if there is none, `docs/presentation/<topic>.html`.
3. **Gather evidence:** analyses, documentation, changelog, plans and work items. If a claim requires it, check it against the code or the history. The repo does not prove what is deployed.
4. **Translate each improvement into a benefit:**

   | Technical | For business |
   |---|---|
   | Less latency or fewer queries | Less waiting |
   | Retries, recovery | Continuity |
   | Less CPU, memory or storage | Fewer resources |
   | Logs, alerts, correlation | Problems detected sooner |
   | Security, retention, purge | Care of the data |

   Commits, lines of code and versions are not benefits.
5. **Validate each figure:**
   - With source, date, scenario, unit (records, messages, SKU lines) and scope.
   - Separate measurement, inference from the code and reported experience.
   - A percentage requires comparable scenarios. Less time: `(before − after) / before × 100`.
   - Do not extrapolate a faster query to total time or to production capacity.
   - State batch, quantity entered and concurrency, and what parallelism existed before. Publishing or accepting is not processing.
   - Do not invent averages, categories or guarantees from a maximum.
6. **Build the story** around the goal, for example: system map → measured benefit → operational control. No repeated improvements. On screen, the benefit and minimal context; technical detail and limits go in the HTML's notes and sources.
   - Alerts: say what triggers them. Retention or cleanup: distinguish archiving, keeping and deleting, and which records it reaches.
   - AI: what it contributed and how it was validated. Do not estimate hours saved from commits.
7. **Build.** For a new one with no other reference, adapt the [base](assets/base.html): warm paper, green, system typography, big figures. Remove the sample text and whatever has no evidence. The base ships in English. For slides in `Docs language` (skill `ground-rules`, «Language»), set `lang` and translate its structural texts (buttons, labels, announcements).
   - Editable HTML, CSS and SVG, with no network dependencies or build step.
   - Architecture map: who starts, direction, transport and confirmed dependencies; take it from `docs/technical-design/architecture.md` if it exists. Mark what is future as such.
   - Animation only if requested: messages along the connections, and a pause. Respect `prefers-reduced-motion`, stop it off the slide and print the map static. The animation does not invent routes or represent measured times.
   - Keep arrows, previous/next, counter, direct links per slide and full screen. Notes and sources accessible by button and keyboard, outside the footer.
8. **Verify in the browser:**
   - Navigation, direct links, keyboard, full screen, dialogs and an error-free console.
   - Desktop and small screen with no cuts, overlaps or horizontal scroll; the wide map may scroll inside its panel.
   - Animation and pause, if you touched them. Printing, if its layout changed.
9. **Deliver:** path of the HTML, what changed, keyboard shortcuts and what could not be verified.

## Tools

- **Playwright MCP**, in an isolated session: open the HTML, test navigation and take screenshots on desktop and mobile.

## Constraints

- Keep the design the human already approved.
- Do not publish or send the presentation to third parties without permission.
- Do not run audits, benchmarks or production changes to get figures: if one is missing, say so.
- Do not require backend tests for changing slides.
