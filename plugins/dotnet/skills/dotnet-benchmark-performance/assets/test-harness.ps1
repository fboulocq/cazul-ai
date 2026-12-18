#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$skillRoot = Split-Path -Parent $PSScriptRoot
$harnessRoot = Join-Path $skillRoot 'assets/harness'
$testRoot = Join-Path ([IO.Path]::GetTempPath()) ('skills-harness-check-' + [guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($testRoot) | Out-Null
Copy-Item -LiteralPath (Join-Path $harnessRoot 'Program.cs') -Destination (Join-Path $testRoot 'Program.cs')
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'harness-checks.cs') -Destination (Join-Path $testRoot 'Checks.cs')
[xml] $project = [IO.File]::ReadAllText((Join-Path $harnessRoot 'BenchmarkHarness.csproj'))
$target = $project.Project.PropertyGroup.TargetFramework
$source = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>$target</TargetFramework>
    <ImplicitUsings>enable</ImplicitUsings>
    <Nullable>enable</Nullable>
    <StartupObject>HarnessChecks</StartupObject>
    <TreatWarningsAsErrors>true</TreatWarningsAsErrors>
  </PropertyGroup>
</Project>
"@
$projectPath = Join-Path $testRoot 'HarnessChecks.csproj'
[IO.File]::WriteAllText($projectPath, $source, (New-Object Text.UTF8Encoding($false)))
# Temporary BCL project: it does not change NuGet sources or the user's configuration.
$configPath = Join-Path $testRoot 'NuGet.Config'
[IO.File]::WriteAllText($configPath, '<configuration><packageSources><clear /></packageSources></configuration>')
Write-Output "Isolated checks: $testRoot"
Push-Location -LiteralPath $testRoot
try {
    & dotnet restore $projectPath --configfile $configPath --nologo
    if ($LASTEXITCODE -ne 0) { throw 'Local restore failed; check the SDK and target packs.' }
    & dotnet build $projectPath -c Release --no-restore --nologo
    if ($LASTEXITCODE -ne 0) { throw 'Checks build failed.' }
    & dotnet run --project $projectPath -c Release --no-build --no-restore
    if ($LASTEXITCODE -ne 0) { throw 'Behavior checks failed.' }
}
finally {
    Pop-Location
}
Write-Output 'No database, API or broker was accessed; artifacts only in Temp.'
