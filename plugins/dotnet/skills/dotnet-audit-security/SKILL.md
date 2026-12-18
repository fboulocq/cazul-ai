---
name: dotnet-audit-security
description: .NET companion to audit-security (ASP.NET Core, EF Core, Secret Manager). Use when a security review is requested or there is a risk in a .NET app, together with audit-security.
---

# .NET audit security

Companion to skill `audit-security` (plugin `cazul-ai-security`); use it together with that skill, which owns the method, surfaces, findings (`SEC-01`), plan, delivery and constraints. This one adds .NET.

## What to add at each step

2. **Get context:** read the real SDK, TFM and packages (`global.json`, `*.csproj`, `Directory.Packages.props`); security behavior changes between versions.
3. **Trace the flow:** the control can live in a global policy (`FallbackPolicy`), an authorization handler, a filter, an endpoint group (`MapGroup(...).RequireAuthorization()`) or a middleware. Look there before concluding it is missing.
4. **Surfaces:**

   | Surface | In .NET, check |
   |---|---|
   | Authorization | A missing `[Authorize]` does not prove the control is missing: check policy, handler and group. Resource-based authorization with `IAuthorizationService` and a tenant filter on queries |
   | Inputs | `FromSqlRaw` is not injection by itself: check what is interpolated. `FromSqlInterpolated` and `FromSql` parameterize; `FromSqlRaw` with an interpolated string does not |
   | Browser | ASP.NET authentication cookies, antiforgery on cookie endpoints, CORS policy (`AllowAnyOrigin` with credentials is invalid; how the policy is built) |
   | Secrets | Secret Manager is for development and does not encrypt; in deployment, the store the project uses |
   | Transport | `UseForwardedHeaders` and trusted proxies (`KnownProxies`/`KnownNetworks`), `UseHttpsRedirection` and HSTS depending on where TLS ends |
   | Resource abuse | ASP.NET Core rate limiting (`AddRateLimiter`), request and form size limits |

## Tools

**Microsoft Learn MCP** for the real version; without it, the official site:
[ASP.NET Core security](https://learn.microsoft.com/aspnet/core/security/) ·
[resource-based authorization](https://learn.microsoft.com/aspnet/core/security/authorization/resource-based) ·
[app secrets](https://learn.microsoft.com/aspnet/core/security/app-secrets) ·
[CORS](https://learn.microsoft.com/aspnet/core/security/cors) ·
[antiforgery](https://learn.microsoft.com/aspnet/core/security/anti-request-forgery) ·
[SQL in EF Core](https://learn.microsoft.com/ef/core/querying/sql-queries#passing-parameters) ·
[rate limiting](https://learn.microsoft.com/aspnet/core/performance/rate-limit) ·
[file uploads](https://learn.microsoft.com/aspnet/core/mvc/models/file-uploads).
