using System.Diagnostics;
using System.Text.Json;

internal interface IBenchmarkScenario
{
    Task PrepareAsync(int records, CancellationToken cancellationToken);
    Task<int> ExecuteAsync(int records, CancellationToken cancellationToken);
    Task ValidateAsync(int expected, int actual, CancellationToken cancellationToken);

    // Idempotent; safe even after a partial preparation.
    // Clean up only owned resources, identified before creating them.
    Task CleanupAsync(CancellationToken cancellationToken);
}

internal sealed class ScenarioNotConfigured : IBenchmarkScenario
{
    public Task PrepareAsync(int records, CancellationToken cancellationToken) =>
        throw new InvalidOperationException("Configure a real scenario and an authorized environment before measuring.");

    public Task<int> ExecuteAsync(int records, CancellationToken cancellationToken) =>
        throw new InvalidOperationException("No real scenario is configured.");

    public Task ValidateAsync(int expected, int actual, CancellationToken cancellationToken) =>
        throw new InvalidOperationException("No validation oracle is configured.");

    public Task CleanupAsync(CancellationToken cancellationToken) => Task.CompletedTask;
}

internal sealed record RunOptions(
    int Records,
    int Repetitions,
    int TimeoutMilliseconds,
    int CleanupTimeoutMilliseconds);

internal static class Program
{
    private static async Task<int> Main(string[] arguments)
    {
        if (!TryParseOptions(arguments, out RunOptions? options) || options is null)
        {
            Console.Error.WriteLine(
                "Usage: --records 1000|10000|100000 --repetitions N " +
                "--timeout-ms N --cleanup-timeout-ms N (all positive and authorized).");
            return 2;
        }

        // Plug in an authorized adapter explicitly; the stub emits no samples.
        IBenchmarkScenario scenario = new ScenarioNotConfigured();
        using CancellationTokenSource cancellation = new();
        ConsoleCancelEventHandler cancelHandler = (_, eventArgs) =>
        {
            eventArgs.Cancel = true;
            cancellation.Cancel();
        };

        Console.CancelKeyPress += cancelHandler;
        try
        {
            return await RunAsync(scenario, options, Console.Out, Console.Error, cancellation.Token);
        }
        finally
        {
            Console.CancelKeyPress -= cancelHandler;
        }
    }

    internal static bool TryParseOptions(string[] arguments, out RunOptions? options)
    {
        options = null;
        if (arguments.Length != 8)
        {
            return false;
        }

        HashSet<string> allowed = new(StringComparer.Ordinal)
        {
            "--records", "--repetitions", "--timeout-ms", "--cleanup-timeout-ms"
        };
        Dictionary<string, int> values = new(StringComparer.Ordinal);
        for (int index = 0; index < arguments.Length; index += 2)
        {
            if (!allowed.Contains(arguments[index]) ||
                !int.TryParse(arguments[index + 1], out int value) ||
                value <= 0 ||
                !values.TryAdd(arguments[index], value))
            {
                return false;
            }
        }

        int records = values["--records"];
        if (records is not (1000 or 10000 or 100000))
        {
            return false;
        }

        options = new RunOptions(
            records, values["--repetitions"], values["--timeout-ms"], values["--cleanup-timeout-ms"]);
        return true;
    }

    internal static async Task<int> RunAsync(
        IBenchmarkScenario scenario,
        RunOptions options,
        TextWriter output,
        TextWriter error,
        CancellationToken cancellationToken)
    {
        for (int iteration = 1; iteration <= options.Repetitions; iteration++)
        {
            Exception? failure = null;
            string? sampleJson = null;
            using CancellationTokenSource operation = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
            operation.CancelAfter(options.TimeoutMilliseconds);

            try
            {
                operation.Token.ThrowIfCancellationRequested();
                await scenario.PrepareAsync(options.Records, operation.Token);
                operation.Token.ThrowIfCancellationRequested();

                // Warmup and preparation stay outside; sample everything before validating.
                using Process process = Process.GetCurrentProcess();
                process.Refresh();
                TimeSpan cpuBefore = process.TotalProcessorTime;
                long allocatedBefore = GC.GetTotalAllocatedBytes(false);
                Stopwatch stopwatch = Stopwatch.StartNew();

                int completed = await scenario.ExecuteAsync(options.Records, operation.Token);

                stopwatch.Stop();
                process.Refresh();
                TimeSpan cpuAfter = process.TotalProcessorTime;
                long allocatedAfter = GC.GetTotalAllocatedBytes(false);
                long workingSetAtEnd = process.WorkingSet64;
                operation.Token.ThrowIfCancellationRequested();

                await scenario.ValidateAsync(options.Records, completed, operation.Token);
                operation.Token.ThrowIfCancellationRequested();

                // Anonymous type: var keeps the type information, with no artificial object.
                var sample = new
                {
                    records = options.Records,
                    iteration,
                    elapsedMilliseconds = stopwatch.Elapsed.TotalMilliseconds,
                    completed,
                    cpuMilliseconds = (cpuAfter - cpuBefore).TotalMilliseconds,
                    allocatedBytesDelta = allocatedAfter - allocatedBefore,
                    workingSetBytesAtEnd = workingSetAtEnd,
                    environment = Environment.Version.ToString()
                };
                sampleJson = JsonSerializer.Serialize(sample);
            }
            catch (Exception exception)
            {
                failure = exception;
            }
            finally
            {
                // Own token: cancelling the work does not cancel the required cleanup.
                using CancellationTokenSource cleanup = new(options.CleanupTimeoutMilliseconds);
                try
                {
                    await scenario.CleanupAsync(cleanup.Token);
                    cleanup.Token.ThrowIfCancellationRequested();
                }
                catch (Exception cleanupException)
                {
                    await error.WriteLineAsync(
                        $"Incomplete cleanup: {cleanupException.GetType().Name}: {cleanupException.Message}");
                    failure ??= cleanupException;
                }
            }

            if (failure is not null)
            {
                await error.WriteLineAsync(
                    $"Benchmark stopped: {failure.GetType().Name}: {failure.Message}");
                return 1;
            }

            // Publish only after a successful validation and cleanup.
            await output.WriteLineAsync(sampleJson);
        }

        return 0;
    }
}
