#requires -Version 7.0
<#
.SYNOPSIS
    Render the SVG directions and HTML social cards using a headless browser on Windows.
    LibreOffice can render the SVG directions.
.EXAMPLE
    pwsh -NoProfile -File docs/plans/2026-12-15-readme-showcase/prototype/images/codex/render.ps1
.EXAMPLE
    pwsh -NoProfile -File docs/plans/2026-12-15-readme-showcase/prototype/images/codex/render.ps1 -Renderer LibreOffice
.EXAMPLE
    pwsh -NoProfile -File docs/plans/2026-12-15-readme-showcase/prototype/images/codex/render.ps1 -SocialOnly
#>

param(
    [ValidateSet('Browser', 'LibreOffice')]
    [string]$Renderer = 'Browser',
    [string]$ExecutablePath,
    [switch]$SocialOnly
)

$ErrorActionPreference = 'Stop'
if ($SocialOnly -and $Renderer -ne 'Browser') {
    throw 'The HTML social cards require the browser renderer.'
}

if ($ExecutablePath) {
    $program = (Get-Item -LiteralPath $ExecutablePath).FullName
}
else {
    $executables = @('Microsoft/Edge/Application/msedge.exe', 'Google/Chrome/Application/chrome.exe')
    if ($Renderer -eq 'LibreOffice') { $executables = @('LibreOffice/program/soffice.com') }
    $installRoots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)
    $candidates = foreach ($executable in $executables) {
        foreach ($root in $installRoots) {
            if ($root) {
                $candidate = Join-Path $root $executable
                if (Test-Path -LiteralPath $candidate -PathType Leaf) { $candidate }
            }
        }
    }
    $program = $candidates | Select-Object -First 1
}
if (-not $program) {
    throw "$Renderer was not found in the standard Windows installation paths. Specify its executable with -ExecutablePath."
}

$svgImages = @(
    @{ Name = 'a-header'; Extension = 'svg'; Height = 208 }
    @{ Name = 'a-social'; Extension = 'svg'; Height = 640 }
    @{ Name = 'b-header'; Extension = 'svg'; Height = 224 }
    @{ Name = 'b-social'; Extension = 'svg'; Height = 640 }
)
$socialImages = @(
    @{ Name = 'g-social'; Extension = 'html'; Height = 640 }
    @{ Name = 'h-social'; Extension = 'html'; Height = 640 }
)
$images = if ($SocialOnly) { $socialImages }
elseif ($Renderer -eq 'Browser') { $svgImages + $socialImages }
else { $svgImages }

$width = 1280
$stagingName = '.render-' + [guid]::NewGuid().ToString('N').Substring(0, 8)
$stagingPath = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $stagingName))
$stagingDirectory = [IO.Directory]::CreateDirectory($stagingPath)
$previousTemp = $env:TEMP
$previousTmp = $env:TMP

try {
    $env:TEMP = $stagingPath
    $env:TMP = $stagingPath

    foreach ($image in $images) {
        $source = Get-Item -LiteralPath (Join-Path $PSScriptRoot "$($image.Name).$($image.Extension)")
        $screenshot = Join-Path $stagingPath "$($image.Name).png"
        $profile = Join-Path $stagingPath 'profile'
        if ($Renderer -eq 'LibreOffice') {
            $profileUri = [uri]::new($profile).AbsoluteUri
            $options = @{
                PixelWidth = @{ type = 'long'; value = "$width" }
                PixelHeight = @{ type = 'long'; value = "$($image.Height)" }
                Translucent = @{ type = 'boolean'; value = 'false' }
            } | ConvertTo-Json -Depth 3 -Compress
            $arguments = @(
                "-env:UserInstallation=$profileUri"
                '--headless', '--nologo', '--norestore'
                '--convert-to', "png:draw_png_Export:$options"
                '--outdir', $stagingPath
                $source.FullName
            )
            $renderLog = & $program @arguments 2>&1
            $exitCode = $LASTEXITCODE
        }
        else {
            $startInfo = [Diagnostics.ProcessStartInfo]::new($program)
            $startInfo.WorkingDirectory = $stagingPath
            $startInfo.UseShellExecute = $false
            $startInfo.CreateNoWindow = $true
            $startInfo.RedirectStandardError = $true
            $arguments = @(
                '--headless'
                "--screenshot=$screenshot"
                "--window-size=$width,$($image.Height)"
                '--hide-scrollbars'
                '--default-background-color=00000000'
                '--force-device-scale-factor=1'
                '--no-first-run'
                '--no-default-browser-check'
                '--disable-background-networking'
                '--disable-component-update'
                '--disable-sync'
                '--no-proxy-server'
                '--host-resolver-rules=MAP * ~NOTFOUND'
                "--user-data-dir=$profile"
                [uri]::new($source.FullName).AbsoluteUri
            )
            foreach ($argument in $arguments) { $startInfo.ArgumentList.Add($argument) }

            $process = [Diagnostics.Process]::Start($startInfo)
            try {
                $errorLog = $process.StandardError.ReadToEndAsync()
                if (-not $process.WaitForExit(30000)) {
                    $process.Kill($true)
                    $process.WaitForExit()
                    throw "Browser timed out rendering $($source.Name)."
                }
                $exitCode = $process.ExitCode
                $renderLog = $errorLog.GetAwaiter().GetResult().Trim()
            }
            finally {
                $process.Dispose()
            }
        }
        if ($exitCode -ne 0 -or -not (Test-Path -LiteralPath $screenshot -PathType Leaf)) {
            throw "Could not render $($source.Name) (exit code $exitCode). $($renderLog -join ' ')"
        }

        # The PNG signature and IHDR precede two big-endian dimensions.
        $png = [IO.File]::ReadAllBytes($screenshot)
        if ($png.Length -lt 33 -or [BitConverter]::ToString($png, 0, 16) -ne '89-50-4E-47-0D-0A-1A-0A-00-00-00-0D-49-48-44-52') {
            throw "$($image.Name).png has an invalid PNG header."
        }
        $actualWidth = [Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($png, 16))
        $actualHeight = [Net.IPAddress]::NetworkToHostOrder([BitConverter]::ToInt32($png, 20))
        if ($actualWidth -ne $width -or $actualHeight -ne $image.Height) {
            throw "$($image.Name).png is ${actualWidth}x${actualHeight}. Expected ${width}x$($image.Height)."
        }
        if ($png.Length -ge 1000000) {
            throw "$($image.Name).png must be under 1 MB. Actual size is $($png.Length) bytes."
        }
        $image.Size = $png.Length
    }

    foreach ($image in $images) {
        $name = "$($image.Name).png"
        Copy-Item -LiteralPath (Join-Path $stagingPath $name) -Destination (Join-Path $PSScriptRoot $name)
        Write-Output "$name — ${width}x$($image.Height), $($image.Size) bytes"
    }
}
finally {
    $env:TEMP = $previousTemp
    $env:TMP = $previousTmp
    if ($stagingDirectory.Parent.FullName -eq $PSScriptRoot -and $stagingDirectory.Name -eq $stagingName) {
        Remove-Item -LiteralPath $stagingDirectory.FullName -Recurse -Force
    }
}
