---
name: dotnet-archive-and-purge
description: .NET companion to archive-and-purge (EF Core, SQL Server). Use when old data must be archived or purged from transactional tables in a .NET app, together with archive-and-purge.
---

# .NET archive and purge

Companion to skill `archive-and-purge` (plugin `cazul-ai-data`); use it together with that skill, which owns the steps, risk, policy, method table, tests and constraints. This one adds .NET, EF Core and SQL Server.

## What to add at each step

3. **Delete method:** for EF Core and SQL Server, read the rows «EF Core `ExecuteDelete`» and «Raw SQL batched, SQL Server» of the method table.
5. **Batches.** Measure the size with skill `dotnet-benchmark-performance`.
   - **Archive:** keyset with a watermark; advance to the highest *selected* ID, even if the whole batch was skipped.

     ```csharp
     List<long> candidateIds = await dbContext.OrderHeaders
         .AsNoTracking()
         .Where(order =>
             order.CreatedAtUtc < cutoffUtc &&
             order.Id > lastSelectedId)
         .OrderBy(order => order.Id)
         .Take(batchSize)
         .Select(order => order.Id)
         .ToListAsync(cancellationToken);
     ```

   - **Purge:** never `Skip`; ask again for the first expired rows on each batch.
6. **Transaction per batch:** `Task.Delay` and pauses go **outside** the transaction. `CancellationToken` on queries, commands and waits. `ExecuteDeleteAsync` does not group several statements in one transaction: open it explicitly.
8. **Coordinate the run:** schedule, scopes, cancellation and health with skill `dotnet-background-services`. Configuration with `IOptions` and `ValidateOnStart` (`BatchSize > 0`, valid retention and cron); [per-operation section example](assets/config-example.md). Logs and alerts: skill `dotnet-logging-conventions`.
9. **Test** with skill `dotnet-testing-conventions`; end to end against **real SQL Server** in a disposable database.

## False guarantees (.NET)

- `ExecuteDeleteAsync` bypasses the ChangeTracker and does not group statements in a transaction.
- `Interlocked` or a `SemaphoreSlim` protect a single process.
- An in-memory `Channel<T>` is not a durable queue: it is lost on restart.

## Tools

**Microsoft Learn MCP** for the real .NET, EF Core and provider version; without it, the official site:
[ExecuteDelete](https://learn.microsoft.com/ef/core/saving/execute-insert-update-delete) ·
[transactions](https://learn.microsoft.com/ef/core/saving/transactions) ·
[keyset pagination](https://learn.microsoft.com/ef/core/querying/pagination) ·
[scoped in BackgroundService](https://learn.microsoft.com/dotnet/core/extensions/scoped-service) ·
[Channels](https://learn.microsoft.com/dotnet/core/extensions/channels) ·
[Options](https://learn.microsoft.com/dotnet/core/extensions/options).
