---
name: dotnet-datetime-conventions
description: .NET companion to datetime-conventions (TimeProvider, DateTimeOffset, datetime2). Use when .NET code reads the clock, converts zones, stores dates or schedules, together with datetime-conventions.
---

# .NET date and time

Companion to skill `datetime-conventions` (plugin `cazul-ai-operations`); use it together with that skill, which owns the rules, test cases and constraints. This one adds the .NET types and APIs. Check the TFM before choosing APIs. To decide a clock, a zone conversion or a column or DTO change, read the relevant section of the [detail](assets/dotnet-time.md).

## What to add at each step

1. **Clock:**
   - Logic does not call `DateTime.Now`, `DateTime.UtcNow`, `DateTimeOffset.Now` or `DateTimeOffset.UtcNow`: it uses an injectable abstraction. Reuse the existing one (`TimeProvider` since .NET 8, `IDateTimeProvider`).
   - Business wall-clock time = `Now`, instant = `UtcNow`. For durations, `GetTimestamp` and `GetElapsedTime` of `TimeProvider`, or `Stopwatch`.
   - A frozen `TimeProvider` does not drive timers or waits: inject the same `TimeProvider` wherever timers exist.
2. **Business zone:**
   - `TimeZoneInfo.Local` only as a documented fallback.
   - Received wall-clock time: detect nonexistent or ambiguous hours with `IsInvalidTime` and `IsAmbiguousTime`.
   - Zone IDs differ between Windows and Linux; see the [detail](assets/dotnet-time.md).
3. **What each date stores:**

   | Data | Type |
   |---|---|
   | Technical instant (audit, events) | `DateTime` in UTC |
   | Business wall-clock time | `DateTime` in the business zone, declared in the contract |
   | Date without time | `DateOnly`, if target, provider and consumer support it |
   | Time of day | `TimeOnly` |
   | Duration | `TimeSpan` |

   `DateTime` is this pack's preference; Microsoft recommends `DateTimeOffset` as the general type. Use `DateTimeOffset` when the offset must be kept or the contract already uses it.
4. **Convert:** `SpecifyKind` changes the label, it does not convert. `ConvertTimeFromUtc`, `.UtcDateTime` and `.DateTime`: see the [detail](assets/dotnet-time.md).
5. **Persist and transport:** SQL Server `datetime2` keeps no offset or `Kind`: when reading, restore UTC (for example with an EF value converter) only on columns the contract defines as UTC. In JSON, a UTC instant carries `Z`; a wall-clock time, never a false `Z`.
6. **Schedule by clock time:** CRON, zone, daylight-saving hours and missed turns: skill `dotnet-background-services`.
7. **Test** with skill `dotnet-testing-conventions`, with `FakeTimeProvider`, or a simple double if only a fixed instant is needed.

## Constraints

- Do not add packages (`Microsoft.Bcl.TimeProvider`, `FakeTimeProvider`) without need and permission. When they are needed: [detail](assets/dotnet-time.md).
