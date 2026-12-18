---
name: dotnet-background-services
description: .NET companion to background-jobs-conventions (BackgroundService, PeriodicTimer, Channel). Use when a .NET change runs work in the background, together with background-jobs-conventions.
---

# .NET background services

Companion to skill `background-jobs-conventions` (plugin `cazul-ai-operations`); use it together with that skill, which owns the questions on the job, overlap, durability, cancellation, failures, tests and constraints. This one adds .NET. For archiving and purging, `dotnet-archive-and-purge`.

## What to add at each step

2. **Host and schedule.** No Quartz, Hangfire, Cronos or broker without a requirement and permission:

   | Need | In .NET | Watch |
   |---|---|---|
   | Continuous loop or consumer | `BackgroundService` | Scope per work item, cancellation, capacity |
   | Interval | `BackgroundService` + `PeriodicTimer` | Ticks are not calendar times and are not recovered |
   | Business time of day | A CRON library the repo already has | Time zone, daylight saving, missed turns |
   | Single-process queue | Bounded `Channel<T>` | Lost on restart |
   | Finite task at startup | `IHostedService` | Do not block startup |

3. **Structure.** The hosted service is a singleton with no scope: create `CreateAsyncScope()` per work item and resolve `DbContext` and repositories there. `ExecuteAsync` stays thin: schedule and scope. [Periodic worker example](assets/periodic-scoped-worker.md).
4. **Overlap and durability.**
   - `SemaphoreSlim` or `Interlocked` protect a single process.
   - Bounded `Channel<T>`: `WriteAsync` waits for room, `TryWrite` can return `false`. A `202` from an in-memory queue means accepted, not processed.
5. **Time** (clock and conversions: skill `dotnet-datetime-conventions`):
   - `Task.Delay` after the work is a pause after finishing, not an exact interval.
   - `PeriodicTimer` does not overlap if the loop awaits the work, but it coalesces missed ticks.
   - CRON: 5- or 6-field format; never `TimeZoneInfo.Local` silently.
6. **Cancellation and failures.**
   - `OperationCanceledException` is a normal shutdown only if the host token is cancelled.
   - Since .NET 6, an unhandled exception stops the host; switching to `Ignore` needs a reason.
7. **Operation:** logs per `dotnet-logging-conventions`; liveness and readiness with ASP.NET Core health checks.
8. **Configuration** with `IOptions` and `ValidateOnStart`.
9. **Test** with skill `dotnet-testing-conventions`.

## Tools

**Microsoft Learn MCP** for the real version; without it, the official site:
[scoped in BackgroundService](https://learn.microsoft.com/dotnet/core/extensions/scoped-service) ·
[hosted services](https://learn.microsoft.com/aspnet/core/fundamentals/host/hosted-services) ·
[IHostedService](https://learn.microsoft.com/dotnet/core/extensions/timer-service) ·
[Channels](https://learn.microsoft.com/dotnet/core/extensions/channels) ·
[host exceptions](https://learn.microsoft.com/dotnet/core/compatibility/core-libraries/6.0/hosting-exception-handling) ·
[Options](https://learn.microsoft.com/dotnet/core/extensions/options) ·
[health checks](https://learn.microsoft.com/aspnet/core/host-and-deploy/health-checks) ·
[PeriodicTimer](https://learn.microsoft.com/dotnet/api/system.threading.periodictimer.waitfornexttickasync).
