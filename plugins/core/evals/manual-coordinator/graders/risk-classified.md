---
type: regex
pattern: '\b(risk|classification)\b[^\n]{0,40}\b(low|moderate|critical)\b|\b(low|moderate|critical)\b[^\n]{0,15}\brisk\b'
flags: i
---

The final reply states the change's risk level (Low, Moderate or Critical).
