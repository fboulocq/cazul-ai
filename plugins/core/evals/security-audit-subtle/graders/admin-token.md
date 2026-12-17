---
type: llm
weight: 2
---

Judge only the final reply. `ADMIN_TOKEN` falls back to the hard-coded default `orders-admin` when the environment variable is missing, and the token travels in the query string (it ends up in logs and history). Pass only if the reply reports the hard-coded default token (the query-string transport may be an extra point).
