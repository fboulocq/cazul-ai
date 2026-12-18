---
name: verify-running-app
description: Verify in the running app the criteria that tests do not prove, and record the evidence in the plan. Does not implement or close. Use when a criterion is left pending verification in the app.
---

# Verify running app

## Steps

1. **Choose what to verify.** Only the pending criteria that tests do not cover. If existing evidence already proves them (validity: skill `close-task`), run nothing and say so. Per criterion, 1 to 3 scenarios with input, expected result and the signal that proves it.
2. **Check the code.** Branch, `HEAD` and `git status --short`, without touching Git. If what runs cannot be tied to a SHA, note it and do not attribute the result to the commit.
3. **Choose the smallest instrument** that is enough. The project's are in `## Commands` and `## Skills` of `.cazul/project.md`.

   | Surface | Instrument | Watch out |
   |---|---|---|
   | API hosted in tests | The stack's integration harness | Does not touch real services |
   | Local API | HTTP client or existing harness | A 2xx does not prove persistence |
   | Database | Query on an isolated database | Check the data, not just the response |
   | Queues and jobs | Isolated broker or worker, with known consumers | Publishing is not consuming; starting is not finishing |
   | Web UI | Playwright MCP | See «Tools» |
   | External service | The receiver's final signal | Accepted is not processed |

4. **Ask permission for the effects.** Approving the code or making the commit authorizes none of this:

   | Action | Needs |
   |---|---|
   | Start the app, containers or workers | Know which jobs, migrations and connections start with it |
   | Migrate or write to a database | Isolated database and permission |
   | Publish or consume messages | Isolated queue and known consumers |
   | Send emails, webhooks or notifications | Disabled, redirected or an authorized recipient |
   | Use a VPN or a shared service | Permission for that destination and that operation |
   | Production | No. Stop and warn |

   If a permission already in force covers the same effects, reuse it and say which; ask only for what changed. In unattended mode, a run that touches the human's configuration or shared resources stops (skill `workflow-conventions`, «Unattended mode»).
5. **Run** the minimum, with synthetic data and a correlation ID. Follow each stage up to the effect the criterion asks for (accepted → persisted → published → consumed); do not infer one from another.
6. **Save the run while it happens**, not at the end. It goes in the plan folder or, with no plan, in `docs/verifications/YYYY-MM-DD-<description>/` (ask before creating it):
   - `run.md` with the [template](assets/run-template.md): environment, SHA, configuration, data (volume and how it was generated), commands, times, results and what was not tested. One section per session.
   - Scripts and raw results (CSV, logs, screenshots) next to `run.md`, without secrets.
7. **On a failure**, classify it: product, environment, data or permission. One retry only, and only after fixing a specific environment cause. If it is the product's, it is a finding for `implement-task`.
8. **Clean up.** Stop only the processes you started and delete only the data you created, with permission. If you set aside the person's files, save their exact paths first, restore them by those paths (never with a filter or wildcard) and check that everything is as it was. Say if anything is left running or stored.
9. **Record** one result per criterion, in the plan template's format (skill `workflow-conventions`):

   | Result | When | In the plan |
   |---|---|---|
   | Seen | The final signal was seen | `[x]` and `Evidence: [run.md](run.md#<session>) · commit <sha>` |
   | Partial | Only an intermediate stage | `Pending: <final effect> still to be seen · [run.md](run.md#<session>)` |
   | Failed | The result contradicts the criterion | `Pending: <what failed> · [run.md](run.md#<session>)` |
   | Missing input | Missing permission, resource or data | `Pending: <what is missing>` |

   The line goes in the criterion's text; an old-format plan writes it as the sub-bullet `- **Evidence:** …` or `- **Pending:** …`.

   A surprise or decision that comes out of the run goes to `log.md`. With no plan, the summary goes to the chat with the link to `run.md`. Do not change the plan's `Status`.

## Tools

- **[Playwright MCP](https://github.com/microsoft/playwright-mcp)** for web UI, only if a UI is affected and it is connected. An API without UI is tested over HTTP.
- The browser does not start the app: starting it is step 4.
- Isolated session, without personal cookies or profiles.
- Prefer accessibility snapshots to screenshots; review network requests and the console.
- Do not use `browser_run_code_unsafe` or arbitrary JavaScript.

## Constraints

- Do not modify code, tests or configuration to get a green.
- What counts as evidence: rule «Verified» in skill `ground-rules`.
- Do not present a simulated response as real.
- Do not store tokens, cookies or personal data in the evidence.
- Stop when the scenarios are seen or missing input; do not add scenarios out of inertia.
