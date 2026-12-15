---
name: security-baseline
description: Minimum security controls every app ships with, by surface, each with its exposure and the negative test that proves it. Use when creating, scoping, implementing, reviewing or auditing an app.
---

# Security baseline

The floor, not the ceiling: what an app has before it is exposed. Stack-agnostic; the stack's own skill says how. A control that does not apply is written down with the reason, not skipped.

## Level and exposure

| Exposure | What it is | Level (OWASP ASVS 5.0.0) |
|---|---|---|
| Public | Anyone on the internet reaches it | L1 for every app |
| Accounts | Has login, or stores personal data | L2 |
| Internal | Staff network or SSO only | Same controls as its data and accounts require; only the anti-bot controls (ABU-01, ABU-07) are waived |

ASVS levels are cumulative: L1 is the minimum, L2 what most apps should reach. [References](assets/references.md) maps each control to its requirement and level; some L2 items (headers, logging) are required of every app on purpose.

## Steps

1. **Set the exposure** of the app or of what you touch: public, accounts, internal (more than one is common).
2. **Take the rows** whose `Applies` includes it, in every surface the work touches.
3. **Turn each row into a criterion** with its negative test; an unproven control is not met (skill `testing-conventions`).
4. **Record** what does not apply, with the reason, and what is left for later with the risk, in the backlog (skill `documentation-conventions`, «Backlog»). A missing control the exposure requires is a blocker, never a backlog item.

`Applies`: `All` every app · `Accounts` has login or personal data · `Public` internet-facing · `If used` only when the feature exists. Each test is a negative one: it tries the attack or the omission and expects refusal.

## Identity and sessions

| ID | Control | Applies | Negative test |
|---|---|---|---|
| IDN-01 | Session token from a CSPRNG, 128 bits or more; a new token on login, re-authentication, privilege or password change, and the old one dies | Accounts | Use the pre-login token after login: refused |
| IDN-02 | Sessions are revocable on the server: logout, account suspended or deleted, and password change end them; every request checks the account is still active | Accounts | Suspend the account with an open session: its next request is refused |
| IDN-03 | Idle and absolute timeouts, enforced on the server | Accounts | A session past each limit is refused |
| IDN-04 | Passwords: length over composition rules (15+ without MFA, 8+ with it; accept 64+), checked against breached lists, stored with a slow hash; changing one needs the current one | Accounts | Change password without the current one: refused; a breached password: refused |
| IDN-05 | No default or demo accounts outside local development; seed users load only when the environment says local | Accounts | Boot with production settings: no seed users; their known credentials fail |
| IDN-06 | Every failed credential check counts toward the same per-account limit: login, password change, reset and any step that verifies a secret | Accounts | Fail the password change as many times as the limit: the account is blocked or delayed |
| IDN-07 | MFA for admin accounts, offered to everyone; recovery does not bypass it | Accounts | Reset the password of an MFA account: still asks for the second factor |
| IDN-08 | OAuth 2.0 / OIDC: authorization code with PKCE (S256); no implicit or password grant; exact redirect URI match; tokens audience-restricted; public-client refresh tokens rotated or sender-constrained | If used | Response type `token`, a redirect URI with another path and a token for another audience: all refused |

## Permissions

| ID | Control | Applies | Negative test |
|---|---|---|---|
| AUZ-01 | Deny by default; every function checks the caller's permission on the server, not only in the UI | All | A low-privilege user calls the admin endpoint directly: 403 |
| AUZ-02 | Every access to an object by id checks it belongs to the caller (owner or tenant) | Accounts | User A asks for user B's object id: 403 or 404 |
| AUZ-03 | Only allowed fields are writable and readable (no mass assignment) | Accounts | Send an extra `role` field: ignored; the response has no field the caller may not see |

## Inputs and outputs

| ID | Control | Applies | Negative test |
|---|---|---|---|
| IO-01 | Validate type, length and range on the server; the client check is only comfort | All | Send an oversized or malformed value without the UI: 400 |
| IO-02 | Queries and commands take parameters; nothing is built by joining strings | All | An injection string in every input is stored or searched as plain data |
| IO-03 | Output encoded for its context; user HTML sanitized with a known library | All | A script tag in a stored field renders inert |
| IO-04 | Responses and page metadata (titles, meta tags, embedded JSON, comments, error pages) carry only what the viewer may see; errors are generic, with no stack traces | All | Fetch each public page without a session and compare with an allowed list: no private value, no internals |
| IO-05 | Uploads: allowed extensions, content checked against the type, size cap, generated name, stored where it cannot run | If used | Upload a script renamed as an image, an oversized file, a `../` name: all refused |
| IO-06 | Server requests to a user-given URL go through an allowlist of protocols and hosts | If used | A URL to the metadata service or localhost: refused |

## Browser

| ID | Control | Applies | Negative test |
|---|---|---|---|
| BRW-01 | Cookies: `Secure`, `HttpOnly`, explicit `SameSite`, and the `__Host-` prefix (no `Domain`, `Path=/`) | Accounts | Read every `Set-Cookie`, also behind the proxy: each flag and the prefix present |
| BRW-02 | CSRF: the framework token or Fetch Metadata check on state-changing requests; no state change on GET | Accounts | A cross-site POST without the token: refused |
| BRW-03 | `Content-Security-Policy` with `frame-ancestors`, `object-src 'none'`, `base-uri 'none'` and no inline script | All | The headers appear on the home, login, error pages and assets; embedding in a frame fails |
| BRW-04 | `X-Content-Type-Options: nosniff`, a `Referrer-Policy`, and no `Server` or `X-Powered-By` version | All | Same check on the response headers |
| BRW-05 | `Strict-Transport-Security` with a max-age of at least one year | All | Header present on every HTTPS response |
| BRW-06 | CORS with a fixed allowlist, never a wildcard with credentials; redirects only to allowed destinations | If used | A request from another origin gets no CORS grant; `?next=https://other.example` is refused |
| BRW-07 | Authenticated responses are not cacheable (`Cache-Control: no-store`) | Accounts | The authenticated response carries the header |

## Secrets and configuration

| ID | Control | Applies | Negative test |
|---|---|---|---|
| CFG-01 | No secret in the repo, images or logs; the production config file is untracked and ignored; secrets come from a store or the platform at run time | All | A secret scanner over repo and history finds none; `git ls-files` omits the production config; `.gitignore` has its pattern |
| CFG-02 | Keys that protect sessions, tokens or data (signing, encryption, key rings) are not plaintext at rest nor next to what they protect | Accounts | Read the key storage in a production-like deployment: no readable key material |
| CFG-03 | Production settings: debug, demo data, directory listing, docs and monitoring endpoints off, except the health endpoints of skill `observability-baseline` (OBS-04), which return a status only; no test code; `.git` unreachable | All | Run with production settings: debug, seed routes and `/.git/` answer 404; the health endpoints answer with a status only |
| CFG-04 | Service credentials unique per environment, least privilege, no defaults; rotated when leaked | All | Production credentials differ from development; the database user cannot do more than the app needs |

## Transport and proxy

| ID | Control | Applies | Negative test |
|---|---|---|---|
| NET-01 | HTTPS only, current TLS, publicly trusted certificate; HTTP redirects to HTTPS | All | `http://` redirects; an old TLS version is refused |
| NET-02 | Behind a proxy the app reads forwarded headers (client IP, scheme, host) only from trusted proxies; scheme, `Secure` cookies, redirects, rate-limit keys and logs use the real values | All | A forged `X-Forwarded-For` from an untrusted source is ignored; through the proxy the log shows the real IP and cookies and links are HTTPS |
| NET-03 | Outbound connections (mail, database, APIs) are encrypted and validate the certificate, with no fallback to plaintext | All | Point the mail client at a server without TLS: sending fails |

## Dependencies

| ID | Control | Applies | Negative test |
|---|---|---|---|
| DEP-01 | Dependencies pinned and inventoried (the register, skill `dependency-conventions`); a vulnerability scan in CI from the first commit; a written remediation time | All | Pin a version with a known vulnerability on a branch: CI fails |

## Logging and audit

| ID | Control | Applies | Negative test |
|---|---|---|---|
| AUD-01 | Log authentication successes and failures and authorization failures, with time, source and account id | Accounts | A failed login and a forbidden request each leave one event |
| AUD-02 | Administration actions (users, privileges, configuration, exports) leave an audit record of who, what, on what and when, apart from the application log, not editable by the actor | Accounts | Run each admin action: a record exists; the admin cannot alter it |
| AUD-03 | Logs never hold passwords, tokens, session ids, keys or needless personal data; log input is encoded | All | Log in with a known secret and search the logs for it; a value with a line break stays on one line |

## Abuse and bots

IDN-06 (every failed credential check counts) and IO-01 (server-side validation) apply here too; they are not repeated.

| ID | Control | Applies | Negative test |
|---|---|---|---|
| ABU-01 | Rate limits on login, registration, reset request, reset-token check and public forms: one bucket per account and another per IP; keyed by the real client IP (NET-02); graduated delay; a generic `429` | Public | Many accounts from one IP, and many IPs against one account: both delayed or refused |
| ABU-02 | Same message, status, path and timing whether or not the account exists, in login, reset and registration (hash a dummy password; send mail asynchronously) | Accounts | Request each flow with a known and an unknown account: same body and status, indistinguishable times over many samples |
| ABU-03 | Lockout is a temporary delay that grows with failures; no one can lock another user out for good, and recovery still works for a delayed account | Accounts | Fail N times against a victim: the victim signs in after the delay or through recovery |
| ABU-04 | Reset tokens: CSPRNG, bound to one user, single use, short expiry; guessing is limited | If used | Reuse a token, use an expired one, guess many: all refused, guessing throttled |
| ABU-05 | Caps on body size, read time and list page size; expensive operations (export, search, report) queued or limited per user; no catastrophic regexes; cheap validation before costly work | All | An oversized body gets 413; `pageSize=1000000` is clamped; a slow request times out; a second export while one runs is refused |
| ABU-06 | Actions that send mail or SMS or call a paid service have a quota per account and a global one | If used | Request a reset N+1 times: the N+1 sends nothing |
| ABU-07 | Friction against bots on public forms, chosen by the endpoint's OAT threat (credential cracking and stuffing, account creation, spamming, scraping, denial of service): a honeypot or a server-validated challenge, single use and expiring; email verified before the account is active; slower responses, not hard blocks | Public | Submit with the honeypot filled, with no token and with a reused one: all refused; the account stays inactive until the mail is confirmed |

## AI

Only when the app calls a model: take the controls in [AI controls](assets/ai.md).

## Constraints

- Do not weaken a control to make a test pass; a refused control is a decision for the human (skill `interview-decisions`).
- Test only your own app and its test data, never shared or production systems (skill `verify-running-app`).

## References

Control → ASVS or source, then titles and URLs with the exact editions: [references](assets/references.md).
