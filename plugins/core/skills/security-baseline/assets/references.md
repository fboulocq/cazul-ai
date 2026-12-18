# References

Read at the source on 2026-12-05. The editions are the ones the pages stated.

| Source | Edition | URL | Used for |
|---|---|---|---|
| OWASP Application Security Verification Standard (ASVS) | 5.0.0, levels L1 / L2 / L3, cumulative (about 20%, 50% and 30% of the requirements) | https://github.com/OWASP/ASVS/blob/master/5.0/en/0x03-What-is-the-ASVS.md | Level rule; requirement IDs in the control table come from its chapters |
| ASVS 5.0 chapters V1 Encoding and Sanitization, V2 Validation and Business Logic, V3 Web Frontend Security, V5 File Handling, V6 Authentication, V7 Session Management, V8 Authorization, V10 OAuth and OIDC, V11 Cryptography, V12 Secure Communication, V13 Configuration, V14 Data Protection, V15 Secure Coding and Architecture, V16 Security Logging and Error Handling | 5.0.0 | https://github.com/OWASP/ASVS/tree/master/5.0/en | Each control's ID and level |
| RFC 9700, Best Current Practice for OAuth 2.0 Security (BCP 240) | January 2025 | https://www.rfc-editor.org/rfc/rfc9700.html | IDN-08: exact redirect URI (§2.1), PKCE (§2.1.1), implicit grant (§2.1.2), password grant (§2.4), refresh tokens (§2.2.2), audience (§2.3) |
| OWASP Session Management Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Session_Management_Cheat_Sheet.html | IDN-01 to IDN-03, BRW-01 |
| OWASP Authentication Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html | IDN-04, IDN-06, IDN-07 |
| OWASP Password Storage Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html | IDN-04: Argon2id first, scrypt, bcrypt for legacy, PBKDF2 under FIPS |
| OWASP Cross-Site Request Forgery Prevention Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Cross-Site_Request_Forgery_Prevention_Cheat_Sheet.html | BRW-02 |
| OWASP HTTP Headers Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html | BRW-03 to BRW-05 |
| OWASP Secrets Management Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html | CFG-01, CFG-02 |
| OWASP Logging Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html | AUD-02, AUD-03 |
| OWASP Vulnerable Dependency Management Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Vulnerable_Dependency_Management_Cheat_Sheet.html | DEP-01 |
| OWASP Top 10 for LLM Applications | 2026 (list read on the 2026 page; the per-risk mitigation pages read were the 2025 ones) | https://genai.owasp.org/top-10-for-llm-applications-2026/ | AI-01 to AI-05; IDs LLM01:2026 to LLM10:2026 |
| OWASP Top 10 for LLM Applications, risk pages LLM01 Prompt Injection, LLM02 Sensitive Information Disclosure, LLM05 Improper Output Handling, LLM06 Excessive Agency, LLM10 Unbounded Consumption | 2025 | https://genai.owasp.org/llm-top-10/ | Mitigations behind AI-01 to AI-05 (the 2026 pages were not found) |
| OWASP Automated Threats to Web Applications (OAT) | Handbook files up to 1.30; the PDF text could not be read, threats are cited by name | https://owasp.org/www-project-automated-threats-to-web-applications/ | ABU-07: threat per endpoint |
| OWASP Credential Stuffing Prevention Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html | ABU-01 |
| OWASP Forgot Password Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html | ABU-02, ABU-04, ABU-06 |
| OWASP Denial of Service Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Denial_of_Service_Cheat_Sheet.html | ABU-05, ABU-06 |
| OWASP Bot Management and Anti-Automation Cheat Sheet | no edition | https://cheatsheetseries.owasp.org/cheatsheets/Bot_Management_and_Anti-Automation_Cheat_Sheet.html | ABU-01, ABU-07 |

The Authentication Cheat Sheet is also used by ABU-02 and ABU-03 (generic responses and timing, failure counter tied to the account).

## Control → source

The requirement or source behind each control, with its ASVS level.

| ID | ASVS or source |
|---|---|
| IDN-01 | 7.2.3, 7.2.4 (L1) |
| IDN-02 | 7.4.1, 7.4.2 (L1), 7.4.3 (L2, as an option); the baseline requires closing sessions on password change for every account, which goes beyond 7.4.3 |
| IDN-03 | 7.3.1, 7.3.2 (L2) |
| IDN-04 | 6.2.3 (L1), 11.4.2 (L2) |
| IDN-05 | 6.3.2 (L1), 15.2.3 (L2) |
| IDN-06 | 6.1.1, 6.3.1 (L1) |
| IDN-07 | 6.3.3, 6.4.3 (L2) |
| IDN-08 | RFC 9700 §2.1 (exact redirect URI), §2.1.1, 2.1.2, 2.4, 2.2.2, 2.3; 10.4.1, 10.4.4, 10.4.6 |
| AUZ-01 | 8.2.1, 8.3.1 (L1) |
| AUZ-02 | 8.2.2 (L1), 8.4.1 (L2) |
| AUZ-03 | 8.2.3, 15.3.3 (L2), 15.3.1 (L1) |
| IO-01 | 2.2.1, 2.2.2 (L1) |
| IO-02 | 1.2.4, 1.2.5 (L1) |
| IO-03 | 1.2.1, 1.3.1 (L1) |
| IO-04 | 15.3.1 (L1), 16.5.1 (L2) |
| IO-05 | 5.2.1, 5.2.2, 5.3.1, 5.3.2 (L1) |
| IO-06 | 1.3.6 (L2) |
| BRW-01 | 3.3.1 (L1), 3.3.2, 3.3.3, 3.3.4 (L2) |
| BRW-02 | 3.5.1, 3.5.3 (L1) |
| BRW-03 | 3.4.3, 3.4.6 (L2) |
| BRW-04 | 3.4.4, 3.4.5 (L2) |
| BRW-05 | 3.4.1 (L1) |
| BRW-06 | 3.4.2 (L1), 3.7.2 (L2) |
| BRW-07 | 14.3.2 (L2) |
| CFG-01 | 13.3.1 (L2) |
| CFG-02 | Secrets Management Cheat Sheet; 13.3.1 (L2) |
| CFG-03 | 13.4.1 (L1), 13.4.2, 13.4.3, 13.4.5, 15.2.3 (L2) |
| CFG-04 | 13.2.3, 13.3.2 (L2) |
| NET-01 | 12.1.1, 12.2.2 (L1) |
| NET-02 | 15.3.4 (L2) |
| NET-03 | 12.2.1 (L1), 12.3.1 (L2) |
| DEP-01 | 15.1.1, 15.2.1 (L1), 15.1.2 (L2) |
| AUD-01 | 16.3.1, 16.3.2 (L2) |
| AUD-02 | 16.4.2 (L2, logs protected from unauthorized access and not modifiable); Logging Cheat Sheet. Separate audit record of administration actions is a kit decision, not an ASVS requirement |
| AUD-03 | 16.2.5, 16.4.1 (L2) |
| ABU-01 | 6.3.1 (L1), 2.4.1 (L2); Credential Stuffing and Bot Management cheat sheets |
| ABU-02 | 6.3.8 (L3); Authentication and Forgot Password cheat sheets |
| ABU-03 | 6.1.1 (L1); Authentication Cheat Sheet |
| ABU-04 | Forgot Password Cheat Sheet |
| ABU-05 | 2.4.1 (L2); Denial of Service Cheat Sheet |
| ABU-06 | Forgot Password and Denial of Service cheat sheets |
| ABU-07 | OWASP Automated Threats; Bot Management Cheat Sheet |
| AI-01 | LLM01:2026 Prompt Injection |
| AI-02 | LLM03:2026 Excessive Agency |
| AI-03 | LLM10:2026 Improper Output Handling |
| AI-04 | LLM02:2026 Sensitive Information Disclosure; LLM08:2026 Hidden Context Exposure; LLM09:2026 Vector and Embedding Weaknesses |
| AI-05 | LLM06:2026 Unbounded Consumption |

## Notes

- ASVS 5.0 has no requirement for forwarded headers beyond 15.3.4, none for security headers in L1 (CSP, `nosniff`, `Referrer-Policy` and `frame-ancestors` are L2), and none for demo accounts (6.3.2 and 15.2.3 are the closest). The baseline requires them for every app.
- ASVS 5.0 puts the same response whether or not the account exists at L3 (6.3.8); the baseline requires it for every app in the abuse section.
- The `__Host-` rules come from the Session Management and CSRF cheat sheets and ASVS 3.3.1 and 3.3.3, not from RFC 6265bis.
- ASVS 5.0 has no AI chapter; the AI rows cite the Top 10 for LLM Applications 2026. The API Security Top 10 is not used.
- ASVS 2.4.1 (anti-automation, L2) and 6.1.1 / 6.3.1 (L1) back the abuse rows; the 6.3.8 level (L3) is stated in ABU-02.
