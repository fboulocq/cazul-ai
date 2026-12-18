---
name: dotnet-improve-test-coverage
description: .NET companion to improve-test-coverage (coverlet, Cobertura). Use when asked to measure .NET test coverage, raise it to a target or check a threshold, together with improve-test-coverage.
---

# .NET improve test coverage

Companion to skill `improve-test-coverage` (plugin `cazul-ai-quality`); use it together with that skill, which owns the modes, what the number means, prioritization, delivery, the CI threshold and constraints. This one adds the .NET tools.

## What to add at each step

3. **Real tooling:** read SDK, `global.json`, `.csproj`, runner (VSTest or Microsoft.Testing.Platform), installed collectors, feeds and CI gates. Check `dotnet test --help`; do not mix flags of the two runners. With `coverlet.collector` installed:

   ```powershell
   dotnet test .\tests\App.UnitTests\App.UnitTests.csproj `
       --configuration Release `
       --collect:"XPlat Code Coverage"
   ```

   With no collector available, «not measured»; no NuGet packages or global tools without permission.
4. **Baseline:** to summarize one Cobertura report, [summarize_cobertura.ps1](assets/summarize_cobertura.ps1) `<report path>`.
6. **Improve** with skill `dotnet-testing-conventions`.
7. **Deliver:** passed, failed and skipped tests come from the `dotnet test` result.

## Threshold in CI

- If CI is centralized (Azure DevOps, SonarQube), check who controls the Quality Gate and whether it imports the runner's coverage.
- Do not commit `TestResults`.

## Tools

- [summarize_cobertura.ps1](assets/summarize_cobertura.ps1): summarizes **one** Cobertura report; exits with 2 if it cannot measure. If you change it, run [its test](assets/test_summarize_cobertura.ps1).
- **Microsoft Learn MCP** for the real version; without it, the official site:
  [coverage in .NET](https://learn.microsoft.com/dotnet/core/testing/unit-testing-code-coverage) ·
  [coverage with Microsoft.Testing.Platform](https://learn.microsoft.com/dotnet/core/testing/microsoft-testing-platform-code-coverage) ·
  [dotnet-coverage](https://learn.microsoft.com/dotnet/core/additional-tools/dotnet-coverage).
