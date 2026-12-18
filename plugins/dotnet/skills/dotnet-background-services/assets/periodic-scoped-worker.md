# Example: periodic worker with a scope per iteration

**A pattern example, not universal code.** It assumes `IInventoryRefreshJob` and its implementation already exist and that the five-minute interval is approved. The `BackgroundService` keeps going after a failed run; for critical work the exception may need to stop the host.

```csharp
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

public interface IInventoryRefreshJob
{
    Task RunAsync(CancellationToken cancellationToken);
}

public sealed class InventoryRefreshWorker : BackgroundService
{
    private static readonly TimeSpan RefreshInterval = TimeSpan.FromMinutes(5);
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<InventoryRefreshWorker> _logger;

    public InventoryRefreshWorker(
        IServiceScopeFactory scopeFactory,
        ILogger<InventoryRefreshWorker> logger)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using PeriodicTimer timer = new(RefreshInterval);

        try
        {
            while (await timer.WaitForNextTickAsync(stoppingToken))
            {
                try
                {
                    await using AsyncServiceScope scope =
                        _scopeFactory.CreateAsyncScope();
                    IInventoryRefreshJob job = scope.ServiceProvider
                        .GetRequiredService<IInventoryRefreshJob>();

                    await job.RunAsync(stoppingToken);
                }
                catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
                {
                    break;
                }
                catch (Exception exception)
                {
                    _logger.LogError(
                        exception,
                        "Periodic inventory refresh failed");
                }
            }
        }
        catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
        {
            // Shutdown requested by the host.
        }
    }
}
```

**Check before using:** `AddHostedService<InventoryRefreshWorker>()`, `AddScoped<IInventoryRefreshJob, ...>()`, the source of the interval, when the first run must happen and the failure policy. If the job is critical, do not blindly copy the `catch (Exception)` that moves on to the next tick.

**Do not use `PeriodicTimer` as a guarantee of exact calendar runs or as durable storage.** The business logic stays outside the loop, so it can be unit tested without real timers.
