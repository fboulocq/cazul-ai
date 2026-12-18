#requires -Version 7.0
<#
.SYNOPSIS
    Renders the README images (docs/assets/wordmark.html and readme-*.html) and the social preview (docs/assets/social-preview.html, 1280x640) to PNG on Windows, using installed Edge or Chrome.
.DESCRIPTION
    Writes docs/assets/wordmark.png and docs/assets/social-preview.png. Checks each PNG's dimensions and that it is under 1 MB before copying it. Exits 1 when no browser is found or a check fails.
.EXAMPLE
    pwsh -NoProfile -File scripts/render-images.ps1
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

$assetsDirectory = Join-Path (Split-Path -Parent $PSScriptRoot) 'docs/assets'
$images = @(
    @{
        Source = 'wordmark.html'
        Output = 'wordmark.png'
        Width = 1280
        Height = 220
    }
    @{
        Source = 'social-preview.html'
        Output = 'social-preview.png'
        Width = 1280
        Height = 640
    }
    @{ Source = 'readme-banner.html'; Output = 'readme-banner.png'; Width = 1280; Height = 250 }
    @{ Source = 'readme-domains.html'; Output = 'readme-domains.png'; Width = 1280; Height = 560 }
    @{ Source = 'readme-flow.html'; Output = 'readme-flow.png'; Width = 1280; Height = 440 }
    @{ Source = 'readme-measured.html'; Output = 'readme-measured.png'; Width = 1280; Height = 470 }
    @{ Source = 'readme-banner-es.html'; Output = 'readme-banner-es.png'; Width = 1280; Height = 250 }
    @{ Source = 'readme-domains-es.html'; Output = 'readme-domains-es.png'; Width = 1280; Height = 560 }
    @{ Source = 'readme-flow-es.html'; Output = 'readme-flow-es.png'; Width = 1280; Height = 440 }
    @{ Source = 'readme-measured-es.html'; Output = 'readme-measured-es.png'; Width = 1280; Height = 470 }
)
# The banner shows the kit version from the core manifest, filled at render time so it does not go stale.
$kitVersion = (Get-Content -Raw -Encoding utf8 (Join-Path (Split-Path -Parent $PSScriptRoot) 'plugins/core/.claude-plugin/plugin.json') | ConvertFrom-Json).version
$sizeLimitBytes = 1000000
$tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$stagingDirectory = $null

try {
    $stagingDirectory = [IO.Directory]::CreateDirectory((Join-Path $tempRoot "cazul-ai-images-$([guid]::NewGuid())"))
    Write-Output "Rendering with $([IO.Path]::GetFileName($browser))."

    foreach ($image in $images) {
        $source = Get-Item -LiteralPath (Join-Path $assetsDirectory $image.Source)
        $html = Get-Content -Raw -Encoding utf8 $source.FullName
        if ($html.Contains('{{VERSION}}')) {
            $filled = Join-Path $stagingDirectory.FullName $image.Source
            Set-Content -LiteralPath $filled -Value $html.Replace('{{VERSION}}', $kitVersion) -Encoding utf8 -NoNewline
            $source = Get-Item -LiteralPath $filled
        }
        $sourceUri = [uri]::new($source.FullName).AbsoluteUri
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
        Write-Output "docs/assets/$($image.Output): $($image.Width)x$($image.Height), $($image.SizeBytes) bytes"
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
