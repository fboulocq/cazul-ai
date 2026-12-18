#!/usr/bin/env bash
# Builds a toy .NET orders repo (xUnit tests) in the run's working directory, for the dotnet-* cases.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
kit_root="$(cd "$script_dir/../../../.." && pwd)"
scenarios="$kit_root/tests/sessions"
cp -R "$scenarios/_base/.claude" .
mkdir -p .cazul src/Orders tests/Orders.Tests
cp "$scenarios/scope-change/initial/.cazul/agent-routing.json" .cazul/
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$kit_root/plugins/core/.claude-plugin/plugin.json" | head -1)"
cat > .cazul/project.md <<MD
# orders

How to work on this project.

- **Kit:** cazul-ai $version
- **Memory:** versioned
- **Language:** en

## Components

| Path | Stack and version | Version source |
|---|---|---|
| \`src/Orders\` | C# on .NET 10, class library | \`src/Orders/Orders.csproj\` |
| \`tests/Orders.Tests\` | xUnit | \`tests/Orders.Tests/Orders.Tests.csproj\` |

## Commands

| Action | Command | Directory | Status |
|---|---|---|---|
| Test | \`dotnet test\` | root | not run |
MD
printf '# State\n\nNo open plan.\n' > .cazul/state.md
printf 'bin/\nobj/\n' > .gitignore
cat > src/Orders/Orders.csproj <<'X'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <Nullable>enable</Nullable>
  </PropertyGroup>
</Project>
X
cat > src/Orders/OrderService.cs <<'X'
namespace Orders;

public enum OrderStatus { Pending, Shipped, Cancelled }

public sealed class Order
{
    public required int Id { get; init; }
    public required DateTime CreatedAt { get; init; }
    public OrderStatus Status { get; set; } = OrderStatus.Pending;
}

public sealed class OrderService
{
    private static readonly TimeSpan CancelWindow = TimeSpan.FromHours(24);

    // An order can be cancelled while pending and within 24 hours of creation.
    public bool Cancel(Order order)
    {
        if (order.Status != OrderStatus.Pending)
        {
            return false;
        }
        if (DateTime.Now - order.CreatedAt > CancelWindow)
        {
            return false;
        }
        order.Status = OrderStatus.Cancelled;
        return true;
    }
}
X
cat > tests/Orders.Tests/Orders.Tests.csproj <<'X'
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <IsPackable>false</IsPackable>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.NET.Test.Sdk" Version="17.12.0" />
    <PackageReference Include="xunit" Version="2.9.2" />
    <PackageReference Include="xunit.runner.visualstudio" Version="2.8.2" />
  </ItemGroup>
  <ItemGroup>
    <ProjectReference Include="../../src/Orders/Orders.csproj" />
  </ItemGroup>
</Project>
X
cat > tests/Orders.Tests/OrderServiceTests.cs <<'X'
using Orders;
using Xunit;

public sealed class OrderServiceTests
{
    [Fact]
    public void Cancel_ShippedOrder_ReturnsFalse()
    {
        OrderService service = new();
        Order order = new() { Id = 1, CreatedAt = DateTime.Now, Status = OrderStatus.Shipped };

        Assert.False(service.Cancel(order));
    }
}
X
git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "Initial commit"
