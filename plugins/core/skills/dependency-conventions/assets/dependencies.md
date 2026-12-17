````markdown
<!-- Structure (headings, column names) in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). One section per component, one row per direct dependency; transitive ones stay in the lock file. Columns: Version = the exact version in use. What for = the need it covers, in one line. Since = real date it entered (YYYY-MM-DD). Version source = the file the version is read from (lock file, manifest, centralized versions). Approved = who and date, plus a link to the plan decision or ADR. Documentation = link to the official docs for that version. -->
# Dependencies

<One sentence: what the project uses from outside, why it is listed here and that each row was approved by the human.>

## Index

- [services/api](#servicesapi)
- [web/](#web)

## services/api

| Dependency | Version | What for | Since | Version source | Approved | Documentation |
|---|---|---|---|---|---|---|
| Serilog | 4.2.0 | Structured logging to stdout. | 2026-03-14 | `Directory.Packages.props` | human, 2026-03-14 · [plan decision](plans/2026-03-10-logging/plan.md) | [Serilog](https://github.com/serilog/serilog/wiki) |

## web/

| Dependency | Version | What for | Since | Version source | Approved | Documentation |
|---|---|---|---|---|---|---|
| zod | 3.24.1 | Validates the API responses before the UI uses them. | 2026-04-02 | `package-lock.json` | human, 2026-04-02 · [ADR-0004](decisions/ADR-0004-response-validation.md) | [zod](https://zod.dev) |

---

Last updated: <real edit date>
````
