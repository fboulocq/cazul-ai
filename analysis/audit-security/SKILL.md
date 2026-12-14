---
name: audit-security
description: Audit the security of a flow in any stack and build a remediation plan. Add the stack's skill if the project has one. Use when a security review is requested or there is a risk.
---

# Audit security

The question: **how could an actor access data or cause effects beyond their permissions?** Start from the flow and its trust boundaries, not from searching for dangerous words. The result is verifiable findings and a plan; it is not a certification or a pentest.

## Steps

1. **Scope.** By default, one flow or one surface («file download», «cross-tenant access»); broad only if requested. Read real versions (runtime, framework, packages), the known deployment and the project rules. Identify assets, actors, roles or tenants, and what is exposed. Ask only what the repo does not answer; do not invent business threats.
2. **Trace the flow:** input → identity and effective policy → resource → persistence or effect → response. Include workers or messages that carry the identity or data of the same flow. If the flow crosses components, delegate the trace to the researcher (skill `delegate-work`, «Research»). A control can live outside the file you are reading (global policy, middleware, filter, gateway): look for it before concluding it is missing.
3. **Check the flow against `security-baseline`** (skill `security-baseline`): set the exposure, take the rows whose `Applies` fits, and read each control and its negative test as a question about the code. A row not met is a candidate finding; one that does not apply needs its reason. Beyond the baseline, and how to avoid the false positive:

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

4. **Record findings with evidence.** A code defect needs the full path: actor and input they control, missing or bypassable control, reachable effect, location and conditions. If a link is missing, it is a hypothesis, with the data that would resolve it. Each finding with an ID (`SEC-01`), priority, evidence state, `Verified source` (skill `documentation-conventions`, «Analysis»), `path:line`, scenario, controls reviewed, minimal change and how to verify it. In security, `Confirmed in code` does not prove anyone exploited it, and `Unverified` (no access to gateway, network or configuration) does not prove the control is missing. Security criteria for priority:
   - **Urgent:** demonstrated exposure of data, credentials or cross-tenant access.
   - **High:** viable path to another actor's data or operations, under realistic conditions.
   - **Medium:** weak control that needs unlikely conditions, or a relevant defense in depth is missing.
   - **Low:** hardening or configuration with no demonstrable impact today.

   Without a vector and enough data, do not invent a CVSS score.
5. **Propose the plan** grouped by control or flow, preserving contracts. Each group takes the negative tests of its `security-baseline` rows as criteria; this audit does not write them.
6. **Deliver** in the chat: priority findings, scope covered and not verified, decisions and next step. If asked to save it, use the analysis template from skill `documentation-conventions`, area `security`; the table from step 3 goes in «Specialized detail», the findings in «Findings». To fix, `scope-change` builds the plan with this analysis in `Origin`.

## Tools

- The official documentation of the framework and runtime the repo really uses (security, authorization, secrets, CORS, file upload), for the version it uses. The stack's skill, if the project has one (`## Skills` in `project.md`), lists the links.
- Controls and their sources: skill `security-baseline`.
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/) for each surface and [OWASP SSRF](https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html).

## Constraints

- Read-only: do not modify code, configuration, accounts, permissions or Git.
- Do not run the app, scanners, fuzzing, exploits, loads or queries against databases or external services. An active test needs a specific scenario, environment and permission; without them, it stays a proposal.
- Do not copy secrets, tokens, personal data or offensive payloads into the report; the location and category are enough.
- Do not declare «secure» because no findings turned up, nor «vulnerable» for a pattern without the full path.
- If the human comes back with something already audited, check only whether it still holds; do not repeat the audit.
