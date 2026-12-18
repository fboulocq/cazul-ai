# BCL harness: a template to adapt

Copy it as a standalone project, with an SDK compatible with the repo's `TargetFramework`. The base uses `net10.0` as an example; do not add it to the production solution by routine.

Replace `ScenarioNotConfigured` with an `IBenchmarkScenario` that uses the app's REAL path against an authorized target. The stub fails without emitting samples. A run of the synthetic checks is not a benchmark of the app.

Syntax example, with illustrative values that must be agreed:

```powershell
dotnet run -c Release -- --records 1000 --repetitions 3 --timeout-ms 30000 --cleanup-timeout-ms 10000
```

- All four parameters are required. The template allows the volumes 1000 / 10000 / 100000; their presence does not authorize running them.
- The operation timeout covers preparing, running and validating each repetition. Ctrl+C requests cancellation.
- `CleanupAsync` is attempted even if `PrepareAsync` fails halfway. The adapter identifies the resources it owns before creating them and cleans up only those, idempotently. Cleanup has its own token and deadline; a cleanup error keeps the original failure and stops further repetitions.
- Cancellation is cooperative: adapters must honor the token. The runner does not guarantee ending a method that ignores it, nor does it roll back effects. A failed cleanup is reported for explicit recovery, with no destructive retries.
- Time, CPU, allocations and final working set are captured around `ExecuteAsync`, before validating. They are approximate process observations with instrumentation overhead, not perfect isolation of a concurrent operation. Final working set is not the peak; GC allocations are not live memory. Warmup goes outside the measurement, with a safe reset.
- JSON is emitted only after the repetition validated and cleaned up. A partial or stopped result is never presented as a favorable comparison.

To check the runner after changing it, run [test-harness.ps1](../test-harness.ps1). It creates a BCL project in Temp, builds it with `dotnet` and runs synthetic scenarios with no external services. Check artifacts stay in Temp, not in the package.
