#requires -Version 5.1
<#
Summarizes ONE Cobertura XML file. It does not add several reports or compute diff coverage.
Usage: powershell -NoProfile -File .\assets\summarize_cobertura.ps1 .\TestResults\coverage.cobertura.xml
Exit codes: 0 measured, 2 not measured.
#>
[CmdletBinding()]
param([Parameter(Mandatory = $true, Position = 0)] [string] $Report)
$ErrorActionPreference = 'Stop'
try {
    $fullPath = [System.IO.Path]::GetFullPath($Report)
    $xml = New-Object System.Xml.XmlDocument
    $xml.XmlResolver = $null
    $xml.Load($fullPath)
    $coverage = $xml.DocumentElement
    if ($null -eq $coverage -or $coverage.LocalName -cne 'coverage') {
        throw 'The report has no Cobertura <coverage> root.'
    }
    $validString = $coverage.GetAttribute('lines-valid')
    $coveredString = $coverage.GetAttribute('lines-covered')
    $culture = [System.Globalization.CultureInfo]::InvariantCulture
    $valid = [int]::Parse($validString, $culture)
    $covered = [int]::Parse($coveredString, $culture)
    if ($valid -le 0 -or $covered -lt 0 -or $covered -gt $valid) {
        throw 'Invalid counters or no instrumentable lines.'
    }
    $percentage = ([double]$covered * 100.0 / $valid).ToString('F2', $culture)
    Write-Output "Lines: $covered/$valid ($percentage %) - single report"
    exit 0
}
catch {
    [Console]::Error.WriteLine("NOT MEASURED: $($_.Exception.Message)")
    exit 2
}
