# Example: periodic worker with a scope per iteration

A pattern, not universal code (pseudocode). It assumes `RefreshJob` exists and the five-minute interval is approved. This worker keeps going after a failed run; for critical jobs it may be right for the error to stop the process.

```text
class RefreshWorker:
    interval = 5 minutes

    run(shutdownSignal):
        timer = periodicTimer(interval)
        while timer.waitForNextTick(shutdownSignal):      # ends when shutdown is signaled
            try:
                scope = newDependencyScope()               # fresh per unit of work
                scope.resolve(RefreshJob).run(shutdownSignal)
                log("refresh ok", duration, counts)
            catch Cancelled when shutdownSignal.isRaised:
                break                                      # normal shutdown
            catch error:
                log("refresh failed", error)               # next turn; decide per error type
            finally:
                scope.dispose()
```

What it shows:

- The worker holds no connections or per-work state; the scope is created and disposed on each tick.
- The loop awaits the work, so ticks do not overlap within this process. Across replicas it needs a lease (skill `resilience-recovery`).
- Only the shutdown signal ends the loop; any other error is logged and the next turn runs.
