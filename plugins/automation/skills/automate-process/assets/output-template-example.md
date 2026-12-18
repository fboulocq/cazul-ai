# Output template example: move orders from production to development

The person does not want the log of every step. At the end they see this, filled with real values:

```
Orders moved: production -> development (<environment>)
- Extraction: <date and time of the extract>
- Orders copied: <N> (expected <N>)
- Job: <name>, finished <ok / failed at step>
- Closing check (development database): <passed / failed>
  - Orders in development match the extract: <yes / no, difference <N>>
  - Orders without customer: <N>
Production: read only, nothing written.
Detail on request: <where the full log is>
```

Rules for a template:

- Counts and the check result first; the raw detail only on request.
- Always one line stating what was only read and what was written, and where.
- A failed check says which step to look at, not a stack of logs.
- The person agrees the template before the skills are written and adjusts it in the trial.
