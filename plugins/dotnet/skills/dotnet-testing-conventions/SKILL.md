---
name: dotnet-testing-conventions
description: .NET companion to testing-conventions for xUnit and Moq (doubles, fixtures, clock, async, persistence). Use when writing or reviewing .NET tests, together with testing-conventions.
---

# .NET testing conventions

Companion to skill `testing-conventions` (plugin `cazul-ai`, the core); use it together with that skill, which owns the steps, assertions, test strategy and constraints. This one adds .NET.

## Rules

- The framework the repo adopted. If there is none, propose xUnit, Moq and xUnit asserts, without installing them.
- Class `{EntryPoint}Tests`; method `Method_Scenario_ExpectedResult`, unless the repo has another convention.
- `Fact` and `Theory` with a clear `DisplayName`, in the project's `Docs language` (skill `ground-rules`).
- Complex `Theory` data with `TheoryData` and small builders next to the suite.
- Strict Moq for dependencies whose interaction matters. Set up only what the contract uses; no `VerifyAll` or counts of incidental calls.
- Explicit types (skill `dotnet-conventions`, if the project adopted it).

## Doubles

| Dependency | Use |
|---|---|
| `IOptions<T>` | `Options.Create(...)` with the real object |
| `ILogger` not under test | `NullLogger<T>.Instance` |
| `ILogger` that is a contract | An existing capturer or `FakeLogger` (testing package; only if present or authorized) |
| Clock | The one the repo already uses; `FakeTimeProvider` if it is `TimeProvider` |

## xUnit fixtures

| Need | Mechanism |
|---|---|
| Fresh state per test | Class constructor; `IAsyncLifetime` if setup is async |
| Expensive resource per class | `IClassFixture<T>` |
| Resource shared across classes | Collection fixture |

Do not share a mutable `DbContext` across the suite.

The signature depends on the installed xUnit version, not the SDK:

| `IAsyncLifetime` | xUnit v2 | xUnit v3 |
|---|---|---|
| `InitializeAsync` | `Task` | `ValueTask` |
| `DisposeAsync` | `Task` | `ValueTask` (inherits from `IAsyncDisposable`) |

## Async

- Tests are `async Task`; never `async void`, `.Result` or `.Wait()`.
- Concurrency with controlled signals (`TaskCompletionSource`), not `Thread.Sleep`.
- Cancellation with `Assert.ThrowsAsync<OperationCanceledException>` or `ThrowsAnyAsync` per the contract: `TaskCanceledException` derives from the former.
- Deciding what a date means (zone, column, DTO) belongs to skill `dotnet-datetime-conventions`; freezing the clock does not need it.

## Persistence

- Application logic is tested by controlling the persistence boundary that already exists.
- SQL, constraints, transactions or query translation: an integration test with the real engine in an isolated environment.
- EF InMemory has no relational semantics and SQLite can differ from the production provider; do not use them to test repositories.

## Tools

- **Microsoft Learn MCP**; without it, learn.microsoft.com:
  [unit testing best practices](https://learn.microsoft.com/dotnet/core/testing/unit-testing-best-practices) ·
  [testing with FakeTimeProvider](https://learn.microsoft.com/dotnet/core/extensions/timeprovider-testing) ·
  [FakeLogger](https://learn.microsoft.com/dotnet/api/microsoft.extensions.logging.testing.fakelogger-1) ·
  [EF Core testing strategies](https://learn.microsoft.com/ef/core/testing/choosing-a-testing-strategy).
- **xUnit:** [shared context](https://xunit.net/docs/shared-context) and [v2 to v3 migration](https://xunit.net/docs/getting-started/v3/migration).

## Constraints

- Do not migrate xUnit v2 to v3 or add packages as part of writing a test.
- Do not add a repository layer or another provider just to be able to test.
- Do not apply these rules to other stacks.
