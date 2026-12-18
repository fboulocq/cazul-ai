---
name: dotnet-conventions
description: The author's opinionated C#/.NET conventions (explicit types, vertical layout, sealed, versioning, EF Core), on top of code-readability. Use when writing or reviewing a .NET component.
---

# .NET conventions

The author's own view of C# and .NET, not a standard: adopt it, adapt it or leave it out. The repo's conventions win. It adds to skill `code-readability`.

## Code

- Explicit types by default. `var` only with a technical reason (for example, anonymous types).
- No `object`, `dynamic`, casts or artificial classes to avoid `var`.
- **Always vertical:** LINQ chains, Fluent API and builders, long argument lists and conditions, one item per line.
- Classes `sealed` by default, unless something must inherit from them (a base class, a framework or a mock that requires it).

## Versioning

- Before changing the version, find which source wins: `.csproj`, `Directory.Build.props`, CI or a tool. A file imported later can override `Directory.Build.props`.
- `<Version>`, `<PackageVersion>`, `<AssemblyVersion>`, `<FileVersion>` and `<InformationalVersion>` are not interchangeable; follow the repo's policy for each.
- Change it in one source and check that the built package or assembly picks it up. Changelog and bump: skill `changelog-conventions`.

## EF Core

- `HasMaxLength` configures the schema, it does not validate: EF does not reject a long text before sending it to the database. The model and the validator reuse the same constant.
- `nvarchar(max)` is a decision with a written reason, not the default.
- When the mapping changes, review the generated migration and the snapshot. Changing a constant does not change a deployed database.
- A metadata test checks the mapping; if the criterion depends on SQL Server, use an integration test.
- EF Core uses `DeleteBehavior.Cascade` by default on required relationships, and the migration turns it into `ON DELETE CASCADE`. Declare `OnDelete(...)` on every relationship.
- The rule and its reason are in skill `domain-modeling-conventions`: cascade only on small, bounded children; on growing tables, `Restrict` or `NoAction` (or `ClientCascade` if only tracked entities must go) plus a batched purge (skills `archive-and-purge` and `dotnet-archive-and-purge`).
- It is a deliberate decision in small projects too. If the human still picks a database cascade, apply it with the risk written in the decision: index on the FK, and SQL Server rejects cycles and multiple cascade paths (error 1785).
- Never a database cascade together with soft delete (query filters): it can really delete rows that should only be marked as deleted.

## Tools

- **Microsoft Learn MCP** for the real version; without it, learn.microsoft.com.
- Third-party libraries: the author's official documentation.

## Related skills

| What you touch | Skill |
|---|---|
| Tests | `dotnet-testing-conventions` |
| Purging or archiving data | `dotnet-archive-and-purge` |
| Logs | `dotnet-logging-conventions` |
| Date and time | `dotnet-datetime-conventions` |
| Workers or jobs | `dotnet-background-services` |

## Constraints

- Do not reformat code outside the scope.
- Do not apply these rules to other stacks.
