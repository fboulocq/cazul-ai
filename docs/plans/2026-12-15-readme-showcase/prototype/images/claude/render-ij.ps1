#requires -Version 7.0
<#
.SYNOPSIS
    Renders the prototype images of directions I and J, and their mark options, next to this script, with installed Edge or Chrome.
.DESCRIPTION
    Same as render.ps1, plus an optional query string per image: the header files pick their mark option with ?mark=.
.EXAMPLE
    pwsh -NoProfile -File docs/plans/2026-12-15-readme-showcase/prototype/images/claude/render-ij.ps1
#>

$ErrorActionPreference = 'Stop'
$browserDirectories = @('Microsoft/Edge/Application/msedge.exe', 'Google/Chrome/Application/chrome.exe')
$installRoots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)
$browser = foreach ($browserPath in $browserDirectories) {
    foreach ($root in $installRoots) {
        if ($root) {
            $candidate = Join-Path $root $browserPath
            if (Test-Path -LiteralPath $candidate -PathType Leaf) { $candidate }
        }
    }
}
$browser = $browser | Select-Object -First 1
if (-not $browser) {
    [Console]::Error.WriteLine('Microsoft Edge or Google Chrome was not found in the standard Windows installation paths.')
    exit 1
}

$assetsDirectory = $PSScriptRoot
$images = @(
    @{ Source = 'i-header.html'; Query = '';            Output = 'i-header.png';      Width = 1280; Height = 220 }
    @{ Source = 'i-header.html'; Query = '?mark=sun';   Output = 'i-header-sun.png';  Width = 1280; Height = 220 }
    @{ Source = 'i-header.html'; Query = '?mark=type';  Output = 'i-header-type.png'; Width = 1280; Height = 220 }
    @{ Source = 'i-social.html'; Query = '';            Output = 'i-social.png';      Width = 1280; Height = 640 }
    @{ Source = 'j-header.html'; Query = '';            Output = 'j-header.png';      Width = 1280; Height = 200 }
    @{ Source = 'j-header.html'; Query = '?mark=sun';   Output = 'j-header-sun.png';  Width = 1280; Height = 200 }
    @{ Source = 'j-header.html'; Query = '?mark=type';  Output = 'j-header-type.png'; Width = 1280; Height = 200 }
    @{ Source = 'j-social.html'; Query = '';            Output = 'j-social.png';      Width = 1280; Height = 640 }
)
$sizeLimitBytes = 1000000
$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$stagingDirectory = $null

try {
    $stagingDirectory = [IO.Directory]::CreateDirectory((Join-Path $tempRoot "cazul-ai-images-$([guid]::NewGuid())"))
    Write-Output "Rendering with $([IO.Path]::GetFileName($browser))."

    foreach ($image in $images) {
        $source = Get-Item -LiteralPath (Join-Path $assetsDirectory $image.Source)
        $sourceUri = [uri]::new($source.FullName).AbsoluteUri + $image.Query
        $screenshot = Join-Path $stagingDirectory.FullName $image.Output
        $browserProfile = Join-Path $stagingDirectory.FullName 'profile'
        $startInfo = [System.Diagnostics.ProcessStartInfo]::new($browser)
        $startInfo.WorkingDirectory = $stagingDirectory.FullName
        $startInfo.UseShellExecute = $false
        $startInfo.CreateNoWindow = $true
        $startInfo.RedirectStandardError = $true
        $arguments = @(
            '--headless'
            "--screenshot=$screenshot"
            "--window-size=$($image.Width),$($image.Height)"
            '--hide-scrollbars'
            '--default-background-color=00000000'
            '--force-device-scale-factor=1'
            '--no-first-run'
            '--disable-background-networking'
            "--user-data-dir=$browserProfile"
            $sourceUri
        )
        foreach ($argument in $arguments) { $startInfo.ArgumentList.Add($argument) }

        $process = [System.Diagnostics.Process]::Start($startInfo)
        try {
            $browserLog = $process.StandardError.ReadToEndAsync()
            if (-not $process.WaitForExit(30000)) {
                $process.Kill($true)
                throw "Browser timed out rendering $($image.Source) after 30 seconds."
            }
            if ($process.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $screenshot -PathType Leaf)) {
                throw "Could not render $($image.Source) (exit code $($process.ExitCode)). $($browserLog.GetAwaiter().GetResult().Trim())"
            }
        }
        finally {
            $process.Dispose()
        }

        $image.SizeBytes = (Get-Item -LiteralPath $screenshot).Length
        if ($image.SizeBytes -ge $sizeLimitBytes) {
            throw "$($image.Output) is $($image.SizeBytes) bytes. The limit is under $sizeLimitBytes bytes."
        }

        # The PNG signature and IHDR precede the two big-endian dimensions.
        $png = [IO.File]::ReadAllBytes($screenshot)
        if ($png.Length -lt 33 -or [BitConverter]::ToString($png, 0, 16) -ne '89-50-4E-47-0D-0A-1A-0A-00-00-00-0D-49-48-44-52') {
            throw "$($image.Output) does not have a valid PNG header."
        }
        $width = [System.Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($png, 16))
        $height = [System.Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($png, 20))
        if ($width -ne $image.Width -or $height -ne $image.Height) {
            throw "$($image.Output) is ${width}x${height}. Expected $($image.Width)x$($image.Height)."
        }
    }

    foreach ($image in $images) {
        $screenshot = Join-Path $stagingDirectory.FullName $image.Output
        Copy-Item -LiteralPath $screenshot -Destination (Join-Path $assetsDirectory $image.Output)
        Write-Output "$($image.Output): $($image.Width)x$($image.Height), $($image.SizeBytes) bytes"
    }
}
catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}
finally {
    if ($stagingDirectory -and $stagingDirectory.Parent.FullName -eq [IO.Path]::TrimEndingDirectorySeparator($tempRoot)) {
        Remove-Item -LiteralPath $stagingDirectory.FullName -Recurse -Force
    }
}
