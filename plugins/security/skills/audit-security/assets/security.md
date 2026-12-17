# Security audit

Start from the flow and its trust boundaries, not from searching for dangerous words.

## Specific steps

- **Scope:** by default one flow or one surface («file download», «cross-tenant access»); broad only if requested. Identify assets, actors, roles or tenants, and what is exposed.
- **Path:** input → identity and effective policy → resource → persistence or effect → response.
- **Check against `security-baseline`:** set the exposure, take the rows whose `Applies` fits, and read each control and its negative test as a question about the code. A row not met is a candidate finding; one that does not apply needs its reason. Beyond the baseline, and how to avoid the false positive:

  | Surface | Also check | Avoid the false positive |
  |---|---|---|
  | Authentication | The scheme the flow really uses (signature, issuer, audience, expiry for tokens) | Do not impose tokens on cookies, jobs or integrations with another identity |
  | Authorization | The policy and the tenant or owner filter, followed to the object | A missing local annotation does not prove the control is missing; a general role does not grant permission on a resource |
  | Inputs | Whether untrusted data reaches SQL, commands, paths or HTML | A «raw» SQL API is not injection by itself: look at what is interpolated |
  | SSRF and redirects | DNS resolution and redirects, not only the URL string | Validating the string does not block redirects or DNS. Do not probe real destinations |
  | Files | Path normalization and directory containment on reads and downloads | Extension, declared type or a text prefix are not enough |
  | Browser, transport, secrets | Where the control really lives (proxy, gateway, platform); the controls are BRW, NET and CFG | A local development secret store is not production storage; with TLS ending at the proxy, no local redirect does not prove public HTTP |
  | Resource abuse | Expensive operations and who can trigger them | A rate limit is not full protection; do not run stress tests |
  | Dependencies | Whether the code uses the affected part | A vulnerable version does not prove the use is exploitable |

- **Finding:** a code defect needs the full path: actor and input they control, missing or bypassable control, reachable effect, location and conditions. Also record the controls reviewed. `Confirmed in code` does not prove anyone exploited it, and `Unverified` (no access to gateway, network or configuration) does not prove the control is missing. Without a vector and enough data, do not invent a CVSS score.
- **Plan:** grouped by control or flow; each group takes the negative tests of its `security-baseline` rows as criteria.
- **Specialized detail:** the surface table above, filled.

## Priority

- **Urgent:** demonstrated exposure of data, credentials or cross-tenant access.
- **High:** viable path to another actor's data or operations, under realistic conditions.
- **Medium:** weak control that needs unlikely conditions, or a relevant defense in depth is missing.
- **Low:** hardening or configuration with no demonstrable impact today.

## Sources

- The framework's official documentation on security, authorization, secrets, CORS and file upload, for the version in use.
- Controls and their sources: skill `security-baseline`.
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/) for each surface and [OWASP SSRF](https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html).
