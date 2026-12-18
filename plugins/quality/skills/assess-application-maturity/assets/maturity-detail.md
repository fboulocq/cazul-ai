<!--
Goes in «Specialized detail» of the analysis (skill documentation-conventions). Delete this comment and the rows that do not apply.
Structure (headings, fields, fixed values) in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»).
-->

**Mode:** Quick | Focused | Broad

### Context

- **Application:** <type, exposure, data, integrations>
- **Confirmed requirements and ADRs:** <links or none>
- **Not inspected:** <what was missing>

### Matrix

| Dimension | Relevance | Result | Evidence and limits |
|---|---|---|---|
| Reliability | Required | Partial | HTTP timeout in `src/Clients/`; no confirmation of publishing after saving |
| Security | Required | Insufficient evidence | Gateway not inspected |
| Operations | Required | With evidence | Logs with `OrderId` in code; runtime not observed |
| Performance | Recommended | Insufficient evidence | No metrics or SLO |
| Costs | Optional | Not applicable | — |
| Architecture | Required | With evidence | Dependencies point one way |
| Tests and quality | Required | Partial | 72 % of lines in `UseCases`; error branches without tests |
| Data | Optional | Not applicable | No known retention period; ask before recommending a purge |
