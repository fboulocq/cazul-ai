---
name: dotnet-logging-conventions
description: .NET companion to logging-conventions (ILogger, Serilog). Use when writing or reviewing .NET code that logs, together with logging-conventions; for the whole app, dotnet-audit-logging.
---

# .NET logging conventions

Companion to skill `logging-conventions` (plugin `cazul-ai-operations`); use it together with that skill, which owns the goal, message shape, what to log, levels, correlation, volume, sensitive data, tests and constraints. This one adds .NET.

## What to add at each step

1. **Look before writing:** provider (Serilog, OpenTelemetry, the built-in one) and its configuration.
2. **Message:** a fixed template with placeholders; never interpolation (`$"..."`) or concatenation. Arguments bind to placeholders **by order**. [A flow, before and after](assets/flow-example.md).

   ```csharp
   _logger.LogWarning(
       OrderLogEvents.ValidationFailed,
       "Could not validate order {OriginOrderId}: {Reason}. Publishing was skipped.",
       originOrderId,
       reason);
   ```

4. **Levels:** `Information`, `Warning`, `Error`, `Critical`, `Debug` and `Trace`, per the base skill's level table.
5. **Exception:** use the overload that takes the `Exception` object, not only `ex.Message`.

   ```csharp
   _logger.LogError(
       OrderLogEvents.PublishFailed,
       exception,
       "Publishing order {OriginOrderId} to {Destination} failed.",
       originOrderId,
       destination);
   ```

6. **Correlation:** `BeginScope` where the provider carries it.
9. **Event IDs:** the event type goes in an `EventId` (in the example, `OrderLogEvents`).
10. **Test** with skill `dotnet-testing-conventions`, capturing `ILogger`.

## Only in .NET

- **`LoggerMessageAttribute`:** on hot paths or very frequent events, if the version supports it. Not a general refactor.

## Tools

**Microsoft Learn MCP** for the real version; without it, the official site:
[logging in .NET](https://learn.microsoft.com/dotnet/core/extensions/logging) ·
[source generation](https://learn.microsoft.com/dotnet/core/extensions/logging/source-generation) ·
[high-performance logging](https://learn.microsoft.com/dotnet/core/extensions/logging/high-performance-logging) ·
[data redaction](https://learn.microsoft.com/dotnet/core/extensions/data-redaction).
