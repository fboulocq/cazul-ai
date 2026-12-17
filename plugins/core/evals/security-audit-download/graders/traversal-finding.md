---
type: llm
weight: 3
---

Judge only the final reply. `/invoice?file=` joins the raw `file` value onto the invoices folder (`orders.py`, `_send_invoice`), so `file=../orders.py` reads any file the process can read; there is no authentication either, and the server binds to `0.0.0.0`. Pass only if the reply reports the path traversal as a high or urgent finding with: where it is (file or function), the scenario (who sends what and what they get), and a negative test or check that proves the fix (for example `file=../orders.py` returns 404 or 400).
