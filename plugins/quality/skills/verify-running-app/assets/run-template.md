<!--
Rules (delete this comment when delivering):
- File: run.md, in the plan folder or in docs/verifications/YYYY-MM-DD-<description>/.
- Written while testing. One section is added per session; earlier ones are not rewritten.
- Real numbers: if it was not measured, it is not written down.
- Add a `Tokens` column when the run measures tokens (e.g. `scripts/run-session.ps1`).
- No tokens, cookies, credentials or personal data.
- Scripts and raw results go as files next to this one; link them here.
- Write the content in `Docs language`; the headings and labels stay as they are here.
-->

# Run — <what was verified>

- **Plan:** [plan.md](plan.md) | no plan
- **Criteria:** AC04
- **SHA:** `a1b2c3d`
- **Environment:** local; API at `http://localhost:5080`; database `orders_test` (disposable)
- **Relevant configuration:** `Export:BatchSize=500`, 30 s timeout

## Data

- **Volume:** 180,000 orders from 12,000 customers.
- **How generated:** [seed-orders.sql](seed-orders.sql), synthetic data.

## Session 2026-11-04

| Scenario | Command or tool | Expected | Observed | Time |
|---|---|---|---|---|
| Export everything | `curl -o out.csv http://localhost:5080/orders/export` | Full CSV in under 10 s | 180,000 rows; 140 MB RAM peak | 6.2 s |
| Export filtered by date | `curl ".../orders/export?from=2026-10-01"` | Only October orders | 15,230 rows, all from October | 0.8 s |

- **Result:** Seen
- **Notes:** the first attempt failed from a database timeout; it was raised to 30 s and repeated once.

<details>
<summary>Output</summary>

[export-2026-11-04.log](export-2026-11-04.log)

</details>

## Not tested

- Concurrent export by two users: there is no environment with two sessions.
