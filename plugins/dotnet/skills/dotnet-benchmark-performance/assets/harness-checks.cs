using System.Text.Json;

internal static class HarnessChecks
{
    private static async Task<int> Main()
    {
        try
        {
            CheckOptions();
            await CheckSuccessAsync();
            await CheckPartialPreparationAsync();
            await CheckCancellationAsync();
            await CheckValidationFailureAsync();
            await CheckCleanupFailureAsync();
            await CheckBothFailuresAsync();
            await CheckCleanupTimeoutAsync();
            await CheckValidationOutsideMeasurementsAsync();
            Console.WriteLine("OK: arguments and 8 harness scenarios; synthetic in-memory data only.");
            return 0;
        }
        catch (Exception exception)
        {
            Console.Error.WriteLine(exception);
            return 1;
        }
    }

    private static void Require(bool condition, string message)
    {
        if (!condition)
        {
            throw new InvalidOperationException(message);
        }
    }

    private static RunOptions Options(int repetitions = 1, int timeout = 2000, int cleanupTimeout = 2000) =>
        new(1000, repetitions, timeout, cleanupTimeout);

    private static void CheckOptions()
    {
        string[] valid = ["--records", "1000", "--repetitions", "3", "--timeout-ms", "30000", "--cleanup-timeout-ms", "10000"];
        Require(Program.TryParseOptions(valid, out RunOptions? parsed) && parsed?.Repetitions == 3, "Valid arguments rejected.");
        Require(!Program.TryParseOptions([], out _), "Required limits are missing.");
        foreach (string invalid in new[] { "0", "-1", "abc" })
        {
            string[] arguments = (string[])valid.Clone();
            arguments[5] = invalid;
            Require(!Program.TryParseOptions(arguments, out _), "Invalid timeout accepted.");
        }

        string[] duplicate = (string[])valid.Clone();
        duplicate[6] = "--timeout-ms";
        Require(!Program.TryParseOptions(duplicate, out _), "Duplicate flag accepted.");
        string[] unknown = (string[])valid.Clone();
        unknown[6] = "--unknown";
        Require(!Program.TryParseOptions(unknown, out _), "Unknown flag accepted.");
        string[] volume = (string[])valid.Clone();
        volume[1] = "999";
        Require(!Program.TryParseOptions(volume, out _), "Volume outside the template accepted.");
    }

    private static async Task CheckSuccessAsync()
    {
        FakeScenario scenario = new();
        StringWriter output = new();
        StringWriter error = new();
        int result = await Program.RunAsync(scenario, Options(3), output, error, CancellationToken.None);
        string[] lines = output.ToString().Split(Environment.NewLine, StringSplitOptions.RemoveEmptyEntries);
        Require(result == 0 && lines.Length == 3, "Valid samples are missing.");
        Require(scenario.Executions == 3 && scenario.Cleanups == 3 && !scenario.ResourceExists, "Wrong repetitions or cleanup.");
        foreach (string line in lines)
        {
            using JsonDocument sample = JsonDocument.Parse(line);
            Require(sample.RootElement.GetProperty("completed").GetInt32() == 1000, "Wrong functional result.");
        }

        Require(error.ToString().Length == 0, "Unexpected errors on success.");
    }

    private static async Task CheckPartialPreparationAsync()
    {
        FakeScenario scenario = new() { FailPrepare = true };
        StringWriter output = new();
        StringWriter error = new();
        int result = await Program.RunAsync(scenario, Options(3), output, error, CancellationToken.None);
        Require(result == 1 && scenario.Cleanups == 1 && scenario.Executions == 0 && !scenario.ResourceExists, "Partial preparation not cleaned up.");
        Require(output.ToString().Length == 0, "A sample of a failed preparation was published.");
    }

    private static async Task CheckCancellationAsync()
    {
        FakeScenario scenario = new() { WaitForCancellation = true };
        StringWriter output = new();
        StringWriter error = new();
        int result = await Program.RunAsync(scenario, Options(timeout: 50), output, error, CancellationToken.None);
        Require(result == 1 && scenario.Cleanups == 1 && !scenario.CleanupStartedCancelled && !scenario.ResourceExists, "Cancellation does not leave an independent cleanup.");
        Require(output.ToString().Length == 0, "A cancelled run was published.");
    }

    private static async Task CheckValidationFailureAsync()
    {
        FakeScenario scenario = new() { FailValidation = true };
        StringWriter output = new();
        int result = await Program.RunAsync(scenario, Options(), output, new StringWriter(), CancellationToken.None);
        Require(result == 1 && output.ToString().Length == 0 && scenario.Cleanups == 1, "A failed validation produced a sample.");
    }

    private static async Task CheckCleanupFailureAsync()
    {
        FakeScenario scenario = new() { FailCleanup = true };
        StringWriter output = new();
        int result = await Program.RunAsync(scenario, Options(3), output, new StringWriter(), CancellationToken.None);
        Require(result == 1 && output.ToString().Length == 0 && scenario.Executions == 1, "A failed cleanup did not stop the repetitions.");
    }

    private static async Task CheckBothFailuresAsync()
    {
        FakeScenario scenario = new() { FailPrepare = true, FailCleanup = true };
        StringWriter error = new();
        int result = await Program.RunAsync(scenario, Options(), new StringWriter(), error, CancellationToken.None);
        Require(result == 1 && error.ToString().Contains("prepare failure") && error.ToString().Contains("cleanup failure"), "The original or the cleanup error was lost.");
    }

    private static async Task CheckCleanupTimeoutAsync()
    {
        FakeScenario scenario = new() { WaitDuringCleanup = true };
        StringWriter output = new();
        int result = await Program.RunAsync(scenario, Options(cleanupTimeout: 50), output, new StringWriter(), CancellationToken.None);
        Require(result == 1 && output.ToString().Length == 0, "A timed-out cleanup allowed a favorable result.");
    }

    private static async Task CheckValidationOutsideMeasurementsAsync()
    {
        FakeScenario scenario = new() { AllocateDuringValidation = true };
        StringWriter output = new();
        int result = await Program.RunAsync(scenario, Options(), output, new StringWriter(), CancellationToken.None);
        Require(result == 0 && scenario.ValidationBuffer is not null, "Validation with allocation was not exercised.");
        using JsonDocument sample = JsonDocument.Parse(output.ToString());
        long allocated = sample.RootElement.GetProperty("allocatedBytesDelta").GetInt64();
        Require(allocated < FakeScenario.ValidationAllocationSize, "The validation allocation polluted the run metric.");
        GC.KeepAlive(scenario.ValidationBuffer);
    }
}

internal sealed class FakeScenario : IBenchmarkScenario
{
    internal const int ValidationAllocationSize = 32 * 1024 * 1024;
    internal bool FailPrepare { get; init; }
    internal bool WaitForCancellation { get; init; }
    internal bool FailValidation { get; init; }
    internal bool FailCleanup { get; init; }
    internal bool WaitDuringCleanup { get; init; }
    internal bool AllocateDuringValidation { get; init; }
    internal bool ResourceExists { get; private set; }
    internal bool CleanupStartedCancelled { get; private set; }
    internal int Executions { get; private set; }
    internal int Cleanups { get; private set; }
    internal byte[]? ValidationBuffer { get; private set; }

    public Task PrepareAsync(int records, CancellationToken cancellationToken)
    {
        ResourceExists = true;
        if (FailPrepare)
        {
            throw new InvalidOperationException("prepare failure");
        }

        return Task.CompletedTask;
    }

    public async Task<int> ExecuteAsync(int records, CancellationToken cancellationToken)
    {
        Executions++;
        if (WaitForCancellation)
        {
            await Task.Delay(Timeout.Infinite, cancellationToken);
        }

        return records;
    }

    public Task ValidateAsync(int expected, int actual, CancellationToken cancellationToken)
    {
        if (FailValidation || actual != expected)
        {
            throw new InvalidOperationException("validation failure");
        }

        if (AllocateDuringValidation)
        {
            ValidationBuffer = GC.AllocateUninitializedArray<byte>(ValidationAllocationSize);
        }

        return Task.CompletedTask;
    }

    public async Task CleanupAsync(CancellationToken cancellationToken)
    {
        Cleanups++;
        CleanupStartedCancelled = cancellationToken.IsCancellationRequested;
        if (FailCleanup)
        {
            throw new InvalidOperationException("cleanup failure");
        }

        if (WaitDuringCleanup)
        {
            await Task.Delay(Timeout.Infinite, cancellationToken);
        }

        ResourceExists = false;
    }
}
