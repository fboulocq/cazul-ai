---
name: dotnet-benchmark-performance
description: .NET companion to benchmark-performance (BenchmarkDotNet or a BCL harness). Use when there is a performance question to measure in a .NET app, together with benchmark-performance.
---

# .NET benchmark performance

Companion to skill `benchmark-performance` (plugin `cazul-ai-performance`); use it together with that skill, which owns the question, the `BM-01` card, the protocol, validation, states, report template and constraints. This one adds the .NET instruments.

## What to add at each step

2. **Choose the instrument:**

   | Scenario | .NET instrument |
   |---|---|
   | Algorithm, serialization, allocations, pure function | BenchmarkDotNet, if the repo already has it |
   | SQL or EF with writes | Console [harness](assets/harness/README.md) plus a disposable database; BenchmarkDotNet repeats runs on its own, dangerous with writes |
   | Real HTTP API, worker or broker | HTTP or isolated harness, or an approved load tool |

   Do not add NuGet sources or packages to the app to measure.
6. **Report:** in the base template, `Tool` is BenchmarkDotNet, the BCL harness or another existing one.
7. **Compare:** besides CPU, memory, allocations, GC and SQL queries, `WorkingSet64` at the end is not the peak, and GC allocations are not live memory.

## Tools

- **BCL harness** in [assets/harness](assets/harness/README.md): a skeleton with no external NuGet packages that fails until a real scenario is plugged in. If you change the runner, run [test-harness.ps1](assets/test-harness.ps1).
- **Microsoft Learn MCP** for the real version; without it, the official site:
  [.NET diagnostics](https://learn.microsoft.com/dotnet/core/diagnostics/) ·
  [dotnet-counters](https://learn.microsoft.com/dotnet/core/diagnostics/dotnet-counters) ·
  [EF Core bulk updates](https://learn.microsoft.com/ef/core/performance/efficient-updating) ·
  [BenchmarkDotNet](https://benchmarkdotnet.org/).
