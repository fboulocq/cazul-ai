---
name: observability-baseline
description: Minimum observability every app ships with before production, with the signal each control needs and the test that proves it. Use when creating, scoping, implementing, reviewing or assessing an app.
---

# Observability baseline

The floor, not the ceiling: what lets a person find out that the app is down or failing, before a user reports it. Stack-agnostic and provider-agnostic: each control names the signal and the proof, never the product. The stack's own skill says how. A control that does not apply is written down with the reason, not skipped.

## Steps

1. **Set the exposure** of the app (public, accounts, internal; definitions in skill `security-baseline`). Exposure changes where a check runs (OBS-07), not whether the app needs one.
2. **Take the rows** whose `Applies` fits: `All` every app · `Public` internet-facing · `If used` only when the feature exists (a scheduled job, an external dependency).
3. **Name the owner** of the alerts: a person and a channel. Without them, OBS-03, OBS-05, OBS-06 and OBS-07 only write into the void.
4. **Turn each row into a criterion** with its test (skill `security-baseline`, step 3). Where a test cannot show it (the real channel, the real monitor), leave it for the running app (skill `verify-running-app`).
5. **Record** what does not apply, with the reason, and what is left for later with the risk, in the backlog (skill `documentation-conventions`, «Backlog»). A missing control the exposure requires is a blocker, never a backlog item.

Every threshold («how long without a success», «how many failures») is set by the owner or the SLA and written in the plan. Do not invent one.

## Controls

| ID | Control | Applies | Test |
|---|---|---|---|
| OBS-01 | Logs are structured events (one per line, with time, level and message) written to stdout; the app does not manage log files or sinks. What to log and how: skill `logging-conventions` | All | Run the app and capture stdout: every line parses as a structured event; nothing is written to a log file, unless the platform requires one, noted in the plan |
| OBS-02 | Every request carries a correlation ID (taken from a trusted caller or generated), present in every log line of that request and returned in the response; each job run gets its own (skill `logging-conventions`, step 6) | All | Send a request with and without an ID: all its lines share one, and the response returns it |
| OBS-03 | An unhandled error, in a request or in a worker, is captured and reported to the named person with its correlation ID and no secrets (skill `security-baseline`, AUD-03); repeats of the same error are grouped; the user gets a generic message (IO-04) | All | Raise a deliberate unhandled error in a test environment, in a request and in a worker: the person receives one report with the ID, and the response carries no internals |
| OBS-04 | Two endpoints: liveness (the process runs, no dependency checked) and readiness (the app can serve: its required dependencies answer). They return a status only, with no versions, hosts or connection data, and are not open to the whole internet when the platform can reach them privately. They are the exception that CFG-03 of `security-baseline` allows among the monitoring endpoints | All | Stop the database: readiness fails and liveness still passes; neither body carries internals |
| OBS-05 | Each scheduled job records its last success, and a person is alerted when no success arrives within the window its schedule implies. The alert is on the absence, so it also fires if the job never starts (skill `background-jobs-conventions`, step 7) | If used | Disable the job in a test environment: the alert fires without any error being logged |
| OBS-06 | Failures of external dependencies (outgoing mail, payment or other webhooks, third-party APIs) are counted per dependency and outcome, logged with the dependency name, and alerted when they persist. A failed inbound webhook (bad signature, rejected payload) counts too. The user flow is never shown as successful when the effect failed | If used | Make the dependency refuse (bad credential or sandbox failure): the count rises, the log names it, the person is alerted, and the flow reports the failure |
| OBS-07 | A check from outside the app's own host requests its public address on a schedule, through the real hostname and proxy, and alerts the person when it fails; it covers the readiness endpoint or a page that needs the database | Public | Break the proxy route and, separately, stop the app: the external check alerts in both |
| OBS-08 | Each alert reaches a named person through a channel tested end to end, and at least one alert path does not depend on the app it watches (the app's own mail sender is not the only route) | All | Send a test alert from each source: the person receives it; with the app's own mail or service down, the alert still arrives |

## Tools

- The stack's and the platform's official documentation, for the installed version (skill `coordinator`, «Tools»).
- Sources and what each control takes from them: [references](assets/references.md).

## Constraints

- Do not name or install a product, agent or SaaS monitor without approved scope; the control says the signal, the human picks the tool.
- Do not invent thresholds or alert recipients.
- Test only your own app and test environment; never send test alerts or break shared or production systems without permission (skill `verify-running-app`, step 4).
- A refused or weakened control follows the constraint of skill `security-baseline`.
