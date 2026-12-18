---
name: dotnet-audit-logging
description: .NET companion to audit-logging (ILogger, Serilog). Use when evaluating the logging of a .NET service, together with audit-logging; for a code change, dotnet-logging-conventions.
---

# .NET audit logging

Companion to skill `audit-logging` (plugin `cazul-ai-operations`); use it together with that skill, which owns the depths, trace, findings (`LOG-01`), plan, delivery and constraints. This one adds .NET.

## What to add at each step

2. **Get context:**
   - Real versions (`*.csproj`) and entry points: endpoints, consumers, hosted services, jobs.
   - Use of `ILogger`, `BeginScope`, `LoggerMessage`, `EventId`, `Activity`, Serilog or another provider.
   - Provider configuration (`appsettings`, sinks) only to know what reaches the destination.
4. **Check** against skill `dotnet-logging-conventions`, with these .NET axes:
   - Exception: the whole `Exception` object, not only `ex.Message`.
   - Correlation: `TraceId`, scopes and `Activity`; do not assume `TraceId` crosses the broker on its own.
6. **Plan:** the tests capture `ILogger` and check message, properties, level and event ID, on success and on failure.

## Tools

**Microsoft Learn MCP** for the real version (say whether you consulted it); without it, the official site:
[logging in .NET](https://learn.microsoft.com/dotnet/core/extensions/logging) ·
[source generation](https://learn.microsoft.com/dotnet/core/extensions/logger-message-generator) ·
[observability with OpenTelemetry](https://learn.microsoft.com/dotnet/core/diagnostics/observability-with-otel) ·
[distributed tracing](https://learn.microsoft.com/dotnet/core/diagnostics/distributed-tracing-concepts).
