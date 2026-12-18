#requires -Version 5.1
<# Smoke test with no Pester or .NET SDK. It does not change the repository. #>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$directory = Join-Path ([System.IO.Path]::GetTempPath()) ('cobertura-test-' + [guid]::NewGuid().ToString('N'))
$script = Join-Path $PSScriptRoot 'summarize_cobertura.ps1'
[void][System.IO.Directory]::CreateDirectory($directory)
try {
    $valid = Join-Path $directory 'valid.xml'
    $invalid = Join-Path $directory 'empty.xml'
    [System.IO.File]::WriteAllText($valid, '<coverage lines-covered="80" lines-valid="100" />', [System.Text.Encoding]::UTF8)
    [System.IO.File]::WriteAllText($invalid, '<coverage lines-covered="0" lines-valid="0" />', [System.Text.Encoding]::UTF8)
    $validResult = @(& $script -Report $valid)
    if ($LASTEXITCODE -ne 0 -or ($validResult -join ' ') -notmatch '80/100 \(80\.00 %\)') {
        throw 'Could not read the valid report.'
    }
    $null = & $script -Report $invalid 2>&1
    if ($LASTEXITCODE -ne 2) {
        throw 'The report with no instrumentable lines was not rejected.'
    }
    Write-Output 'OK: two cases of summarize_cobertura.ps1'
    exit 0
}
catch {
    [Console]::Error.WriteLine("FAIL: $($_.Exception.Message)")
    exit 1
}
finally {
    if ([System.IO.Directory]::Exists($directory)) {
        [System.IO.Directory]::Delete($directory, $true)
    }
}
