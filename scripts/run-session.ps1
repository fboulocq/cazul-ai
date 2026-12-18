<#
.SYNOPSIS
    Kit internal use: tests skills in a new `claude -p` session over a toy repo.

.DESCRIPTION
    Copies a scenario from tests/sessions/<scenario>/ to a new folder, builds a Git repo there
    and opens the session with the request (request.txt) on stdin. Returns the path of the copy.

    A scenario has:
      initial/         files of the toy repo (initial commit).
                       With `.cazul/project.md`, the text {{kit-version}} is replaced with the kit version
                       (the one in plugins/core/.claude-plugin/plugin.json), so the start hook does not warn that it fell behind.
      steps/NN-name/   optional; each step is copied on top and committed in order, with the step name as message.
      request.txt      what the session is asked.
      scenario.json    session options; fields the script does not know are ignored.
                         model           value of --model (default sonnet). An Opus model requires -AllowOpus.
                         maxTokens       session consumption limit, in tokens (default 150000; -MaxTokens overrides it).
                         permissionMode  value of --permission-mode (if missing, not passed).
                         base            true: tests/sessions/_base/ is copied before initial/ (files shared by several
                                         scenarios, among them the autocompact already set); initial/ overrides the base.
                                         Default false.
                         tools           list for --allowedTools (if missing, not passed).
                         options         object with the kit /config options; goes through --settings (if missing, not passed).
                         noSkills        true: the session does not need to load any kit skill (those it loads still
                                         have to come from the kit folder). Default false.
                         allow           list of permission rules (for example "Bash(pytest*)"); goes through --allowedTools,
                                         together with tools.
                         expected        what should happen; goes to the «Expected» column of the run.md row.

    The session loads the kit from this folder and without the user's configuration. At the end, the script reads the
    transcript: if it is missing, if no cazul-ai:* skill was loaded or if one was read outside the kit folder,
    the run fails (after the session).

    Consumption is counted in tokens (input, cache creation and output of each message, subagents included) reading the
    live output. Cache read is reported apart and does not count toward the limit: each call rereads the whole context and
    would use up the limit in a few messages. If what counts passes the limit, the script kills claude and its child
    processes and the run is incomplete; the transcript is checked anyway, but after a cut its problems only warn.

    Continuing a session that asked: the session kept with -Keep stores its consumption in <copy>/.run-session.json.
    Whoever runs it reads the session's question, writes the answer in a file and continues the same session in the same
    copy with -Resume <copy> -Request <file>; nothing is answered automatically. The limit is counted over the counted tokens,
    summed over all legs. Before opening anything, the script checks that the copy exists, is inside SessionsRoot and has
    .run-session.json, and that the request file exists; otherwise it fails without calling claude and without deleting anything.

    Exit code: 0 complete; 2 incomplete (cut off by the limit); 1 failed (script error or invalid transcript).

.PARAMETER Scenario
    Name of the scenario folder inside ScenariosRoot. Used in a new run; not combined with -Resume.

.PARAMETER Resume
    Path of the copy (the one a run with -Keep printed) whose session is continued. The session id is read from its
    .run-session.json and the scenario is read again from ScenariosRoot. Requires -Request and is not combined with -Scenario.
    The limit is -MaxTokens or, if missing, the saved session's; if the accumulated tokens already reach it, it stops before opening claude.

.PARAMETER Request
    File with what is said to the continued session (the answer to its question). Only with -Resume.

.PARAMETER ScenariosRoot
    Where the scenarios are. Default: the kit's tests/sessions.

.PARAMETER SessionsRoot
    Where the copies are created. Default: the user's local data folder (not Temp: see test-check-skills.ps1).

.PARAMETER ClaudePath
    claude executable; the tests inject a fake one.

.PARAMETER TranscriptsRoot
    Where claude stores transcripts (<folder>/<session_id>.jsonl). Default: ~/.claude/projects.

.PARAMETER MaxTokens
    Consumption limit in tokens; overrides the scenario's maxTokens. Without either, 150000.

.PARAMETER AllowOpus
    Authorizes the scenario to ask for an Opus model. Without this switch, the script stops before opening the session.

.PARAMETER Keep
    Does not delete the copy or its options file at the end, and leaves .run-session.json so it can be continued with -Resume.

.EXAMPLE
    pwsh -NoProfile -File scripts/run-session.ps1 -Scenario my-scenario -Keep

.EXAMPLE
    pwsh -NoProfile -File scripts/run-session.ps1 -Resume <copy> -Request answer.txt -Keep
#>
[CmdletBinding()]
param(
    [string] $Scenario,
    [string] $Resume,
    [string] $Request,
    [string] $ScenariosRoot = (Join-Path (Split-Path -Parent $PSScriptRoot) 'tests/sessions'),
    [string] $SessionsRoot = (Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'cazul-ai-sessions'),
    [string] $ClaudePath = 'claude',
    [string] $TranscriptsRoot = (Join-Path ([Environment]::GetFolderPath('UserProfile')) '.claude/projects'),
    [ValidateRange(1, [int]::MaxValue)]
    [int] $MaxTokens,
    [switch] $AllowOpus,
    [switch] $Keep
)

$ErrorActionPreference = 'Stop'
$kitRoot = Split-Path -Parent $PSScriptRoot
$stateFileName = '.run-session.json'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Test identity only for these commits: it does not touch the person's Git configuration.
function Invoke-Git([string] $folder, [string[]] $gitArgs) {
    $identity = @('-c', 'user.name=Test session', '-c', 'user.email=test-session@example.invalid', '-c', 'commit.gpgsign=false')
    $output = git -C $folder @identity @gitArgs 2>&1
    if ($LASTEXITCODE -ne 0) { throw "git $($gitArgs -join ' ') failed in «$folder»: $output" }
}

function Copy-Contents([string] $from, [string] $to) {
    Get-ChildItem -LiteralPath $from -Force | Copy-Item -Destination $to -Recurse -Force
}

# Each loaded skill leaves a `Skill` call followed by a text «Base directory for this skill: <path>».
# Each path is matched with the last requested skill; returns only the kit's.
function Get-LoadedKitSkills([string] $transcriptPath) {
    $baseDirectoryPrefix = 'Base directory for this skill: '
    $lastSkill = $null
    foreach ($line in Get-Content -LiteralPath $transcriptPath -Encoding utf8) {
        if (-not $line.Trim()) { continue }
        foreach ($item in @((ConvertFrom-Json $line).message.content)) {
            if ($item.type -eq 'tool_use' -and $item.name -eq 'Skill') { $lastSkill = $item.input.skill }
            elseif ($item.type -eq 'text' -and $item.text.StartsWith($baseDirectoryPrefix) -and $lastSkill -like 'cazul-ai:*') {
                $baseDirectory = ($item.text.Substring($baseDirectoryPrefix.Length) -split '\r?\n')[0]
                [pscustomobject]@{ Skill = $lastSkill; BaseDirectory = $baseDirectory }
            }
        }
    }
}

function Test-IsInside([string] $path, [string] $folder) {
    $comparison = if ($IsWindows) { [StringComparison]::OrdinalIgnoreCase } else { [StringComparison]::Ordinal }
    $folderWithSeparator = [IO.Path]::GetFullPath($folder).TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    return [IO.Path]::GetFullPath($path).StartsWith($folderWithSeparator, $comparison)
}

# The transcript lives in <root>/<copy path with non-alphanumerics replaced by «-»>/<session id>.jsonl.
function Get-TranscriptPath([string] $copy, [string] $sessionId) {
    return Join-Path $TranscriptsRoot ($copy -replace '[^a-zA-Z0-9]', '-') "$sessionId.jsonl"
}

function Assert-SkillsComeFromKit([string] $copy, [string] $sessionId, [bool] $allowNoSkills) {
    $transcript = Get-TranscriptPath $copy $sessionId
    if (-not (Test-Path -LiteralPath $transcript)) {
        throw "Failed run: transcript «$transcript» not found (transcripts root: «$TranscriptsRoot»), so it could not be checked that the skills come from the kit."
    }

    $kitSkills = @(Get-LoadedKitSkills $transcript)
    if ($kitSkills.Count -eq 0 -and -not $allowNoSkills) {
        throw 'Failed run: the session loaded no cazul-ai skill, so it cannot be checked that the kit was used.'
    }
    $outsideKit = @($kitSkills | Where-Object { -not (Test-IsInside $_.BaseDirectory $kitRoot) })
    if ($outsideKit.Count -gt 0) {
        $detail = ($outsideKit | ForEach-Object { "$($_.Skill) from «$($_.BaseDirectory)»" }) -join '; '
        throw "Failed run: cazul-ai skills loaded outside «$kitRoot»: $detail."
    }
}

# A `.ps1` executable (the tests' fake claude) is launched with pwsh; any other, by its resolved path.
function Start-ClaudeProcess([string] $claudePath, [string[]] $claudeArguments, [string] $workingDirectory) {
    $startInfo = [Diagnostics.ProcessStartInfo]::new()
    if ($claudePath -like '*.ps1') {
        $startInfo.FileName = [Environment]::ProcessPath
        foreach ($argument in @('-NoProfile', '-File', $claudePath)) { $startInfo.ArgumentList.Add($argument) }
    }
    else {
        $startInfo.FileName = (Get-Command $claudePath -CommandType Application).Source
    }
    foreach ($argument in $claudeArguments) { $startInfo.ArgumentList.Add($argument) }
    $startInfo.WorkingDirectory = $workingDirectory
    $startInfo.UseShellExecute = $false
    # No console of its own: without this, each process the session opens shows up as a new window on Windows.
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardInput = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.StandardInputEncoding = [Text.UTF8Encoding]::new($false)
    $startInfo.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)
    return [Diagnostics.Process]::Start($startInfo)
}

# Consumption of a message: what counts toward the limit (input + cache creation + output) and, apart, the cache read.
# Only `assistant` events are read (subagents' too).
function Get-MessageUsage($streamEvent) {
    if ($streamEvent.type -ne 'assistant' -or -not $streamEvent.message.id) { return $null }
    $usage = $streamEvent.message.usage
    return [pscustomobject]@{
        MessageId       = $streamEvent.message.id
        Tokens          = [long]$usage.input_tokens + [long]$usage.cache_creation_input_tokens + [long]$usage.output_tokens
        CacheReadTokens = [long]$usage.cache_read_input_tokens
    }
}

function Format-TokenCount([long] $countedTokens, [long] $cacheReadTokens) {
    return "$countedTokens + $cacheReadTokens cache read"
}

# Reads claude's output live and sums the consumption; if what counts passes the limit, kills the process with its whole tree.
function Invoke-ClaudeSession([string] $claudePath, [string[]] $claudeArguments, [string] $request, [string] $workingDirectory, [long] $tokenLimit, [long] $priorTokens) {
    $process = Start-ClaudeProcess $claudePath $claudeArguments $workingDirectory
    # The same message arrives in several events with the same id: it is counted once (with the last reported usage).
    $messageUsages = @{}
    $totalTokens = 0
    $totalCacheReadTokens = 0
    $sessionId = $null
    $cutOff = $false
    try {
        $process.StandardInput.Write($request)
        $process.StandardInput.Close()
        while ($null -ne ($line = $process.StandardOutput.ReadLine())) {
            try { $streamEvent = ConvertFrom-Json $line }
            catch { Write-Host $line; continue }
            foreach ($item in @($streamEvent.message.content)) {
                if ($streamEvent.type -eq 'assistant' -and $item.type -eq 'text') { Write-Host $item.text }
            }
            # When continuing a session, the id is not assumed to be kept: the first init event says which one it is.
            if (-not $sessionId -and $streamEvent.type -eq 'system' -and $streamEvent.subtype -eq 'init') { $sessionId = $streamEvent.session_id }
            $messageUsage = Get-MessageUsage $streamEvent
            if (-not $messageUsage) { continue }
            $messageUsages[$messageUsage.MessageId] = $messageUsage
            $totalTokens = ($messageUsages.Values.Tokens | Measure-Object -Sum).Sum
            $totalCacheReadTokens = ($messageUsages.Values.CacheReadTokens | Measure-Object -Sum).Sum
            if ($priorTokens + $totalTokens -gt $tokenLimit) { $cutOff = $true; break }
        }
        if (-not $cutOff) { $process.WaitForExit() }
    }
    finally {
        # Kill($true) also kills child and grandchild processes; without it, they would stay alive.
        if (-not $process.HasExited) { $process.Kill($true) }
        $process.WaitForExit()
        $process.Dispose()
    }
    return [pscustomobject]@{ TotalTokens = $totalTokens; CacheReadTokens = $totalCacheReadTokens; CutOff = $cutOff; SessionId = $sessionId }
}

function Get-GitOutput([string] $folder, [string[]] $gitArgs) {
    $output = git -C $folder @gitArgs 2>&1 | Out-String
    return $output.TrimEnd()
}

function Format-Duration([TimeSpan] $duration) {
    if ($duration.TotalSeconds -lt 60) { return "$([int][Math]::Round($duration.TotalSeconds)) s" }
    return "$([int][Math]::Floor($duration.TotalMinutes)) min $($duration.Seconds) s"
}

# This script's command line with the parameters used, to paste in run.md.
function Format-RunCommand([hashtable] $boundParameters) {
    # In the order the script declares its parameters (the keys of $boundParameters have no order).
    $usedNames = @((Get-Command $PSCommandPath).Parameters.Keys | Where-Object { $boundParameters.ContainsKey($_) })
    $parameterTexts = foreach ($name in $usedNames) {
        $value = $boundParameters[$name]
        if ($value -is [switch]) { "-$name" }
        elseif ("$value" -match '\s') { "-$name '$value'" }
        else { "-$name $value" }
    }
    return "pwsh -NoProfile -File scripts/run-session.ps1 $($parameterTexts -join ' ')"
}

# What is needed to continue the run. Written apart and renamed: a cut halfway does not leave half a JSON.
function Save-RunState([string] $copy, $state) {
    $stateFile = Join-Path $copy $stateFileName
    $pendingFile = "$stateFile.tmp"
    $state | ConvertTo-Json | Set-Content -LiteralPath $pendingFile -Encoding utf8
    Move-Item -LiteralPath $pendingFile -Destination $stateFile -Force
}

# The script only reports; the «Observed» column is filled in by whoever analyzes the run.
function Write-RunSummary($run) {
    $loadedSkills = if (Test-Path -LiteralPath $run.Transcript) {
        @(Get-LoadedKitSkills $run.Transcript | Select-Object -ExpandProperty Skill -Unique)
    }
    else { @() }
    $skillsText = if ($loadedSkills.Count -gt 0) { $loadedSkills -join ', ' } else { 'none' }
    $gitStatus = Get-GitOutput $run.Copy @('status', '--short')
    $gitLog = Get-GitOutput $run.Copy @('log', '--oneline')

    $tokensText = Format-TokenCount $run.TotalTokens $run.CacheReadTokens
    if ($run.IsResume) { $tokensText += " (this leg: $(Format-TokenCount $run.Session.TotalTokens $run.Session.CacheReadTokens))" }
    if ($run.Session.CutOff) { $tokensText += " (cut off at the limit of $($run.TokenLimit))" }
    $expected = if ($run.Settings.expected) { $run.Settings.expected } else { '—' }
    $cells = @($run.Scenario, $run.Command, $expected, '—', (Format-Duration $run.Elapsed), $tokensText) | ForEach-Object { "$_" -replace '\|', '\|' }

    Write-Host ''
    Write-Host '== Run summary =='
    Write-Host "Copy: $($run.Copy)"
    Write-Host "Transcript: $($run.Transcript)"
    Write-Host "Kit skills loaded: $skillsText"
    Write-Host 'git status --short:'
    Write-Host $(if ($gitStatus) { $gitStatus } else { '(no changes)' })
    Write-Host 'git log --oneline:'
    Write-Host $gitLog
    Write-Host 'Row for run.md:'
    Write-Host '| Scenario | Command or tool | Expected | Observed | Time | Tokens |'
    Write-Host '|---|---|---|---|---|---|'
    Write-Host "| $($cells -join ' | ') |"
}

$isResume = [bool] $Resume
if ($isResume) {
    if ($Scenario) { throw '-Resume continues a saved run and is not combined with -Scenario.' }
    if (-not $Request) { throw '-Resume needs -Request <file> with what is said to the session.' }
}
else {
    if ($Request) { throw '-Request is only used with -Resume.' }
    if (-not $Scenario) { throw 'Missing -Scenario (or -Resume <copy> -Request <file> to continue a saved run).' }
}

# When continuing a run, everything is validated before touching anything: an error here does not delete the saved copy.
$priorTokens = 0
$priorCacheReadTokens = 0
if ($isResume) {
    $copy = [IO.Path]::GetFullPath($Resume)
    if (-not (Test-Path -LiteralPath $copy -PathType Container)) { throw "The copy «$copy» does not exist." }
    if (-not (Test-IsInside $copy $SessionsRoot)) { throw "The copy «$copy» is not inside «$SessionsRoot»." }
    $stateFile = Join-Path $copy $stateFileName
    if (-not (Test-Path -LiteralPath $stateFile -PathType Leaf)) {
        throw "The copy «$copy» has no «$stateFileName»: only runs kept with -Keep can be continued."
    }
    if (-not (Test-Path -LiteralPath $Request -PathType Leaf)) { throw "The request file «$Request» does not exist." }
    $state = Get-Content -Raw -Encoding utf8 $stateFile | ConvertFrom-Json
    if (-not $state.scenario -or -not $state.sessionId) { throw "«$stateFile» does not state the scenario or the session id." }
    $scenarioName = $state.scenario
    $sessionId = $state.sessionId
    $priorTokens = [long] $state.tokens
    # A .run-session.json older than this field does not have it: it counts as 0.
    $priorCacheReadTokens = [long] $state.cacheReadTokens
}
else {
    $scenarioName = $Scenario
}

$scenarioFolder = Join-Path $ScenariosRoot $scenarioName
$requiredFiles = if ($isResume) { @('scenario.json') } else { @('initial', 'request.txt', 'scenario.json') }
foreach ($required in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $scenarioFolder $required))) {
        throw "Scenario «$scenarioName» has no «$required» (looked in «$scenarioFolder»)."
    }
}
$settings = Get-Content -Raw -Encoding utf8 (Join-Path $scenarioFolder 'scenario.json') | ConvertFrom-Json
$requestFile = if ($isResume) { $Request } else { Join-Path $scenarioFolder 'request.txt' }
$requestText = Get-Content -Raw -Encoding utf8 $requestFile

$model = if ($settings.model) { $settings.model } else { 'sonnet' }
if ($model -like '*opus*' -and -not $AllowOpus) {
    throw "Scenario «$scenarioName» asks for model «$model» (Opus) and the command does not authorize it: add -AllowOpus to use it."
}
$allowNoSkills = $false
if ($null -ne $settings.PSObject.Properties['noSkills']) {
    if ($settings.noSkills -isnot [bool]) { throw "Scenario «$scenarioName»: «noSkills» must be true or false." }
    $allowNoSkills = $settings.noSkills
}
$useBase = $false
if ($null -ne $settings.PSObject.Properties['base']) {
    if ($settings.base -isnot [bool]) { throw "Scenario «$scenarioName»: «base» must be true or false." }
    $useBase = $settings.base
}
$baseFolder = Join-Path $ScenariosRoot '_base'
if ($useBase -and -not $isResume -and -not (Test-Path -LiteralPath $baseFolder -PathType Container)) {
    throw "Scenario «$scenarioName» asks for «base» and «$baseFolder» does not exist."
}
$allowRules = @()
if ($null -ne $settings.PSObject.Properties['allow']) {
    $allowRules = $settings.allow
    $validRules = $allowRules -is [array] -and @($allowRules | Where-Object { $_ -isnot [string] -or -not $_.Trim() }).Count -eq 0
    if (-not $validRules) { throw "Scenario «$scenarioName»: «allow» must be a list of permission rules (non-empty texts), for example [`"Bash(pytest*)`"]." }
}

$defaultTokenLimit = 150000
$tokenLimit = if ($PSBoundParameters.ContainsKey('MaxTokens')) { $MaxTokens }
elseif ($isResume -and $state.tokenLimit) { [int] $state.tokenLimit }
elseif ($settings.maxTokens) { [int] $settings.maxTokens }
else { $defaultTokenLimit }

# Outside the try: stopping here does not delete the saved copy, even without -Keep.
if ($priorTokens -ge $tokenLimit) {
    throw "The copy «$copy» already accumulates $priorTokens tokens (without cache read) and the limit is ${tokenLimit}: continuing it would cut off right away. Raise the limit with -MaxTokens."
}

if (-not $isResume) {
    # The name carries the date and a guid fragment: an existing copy is never reused.
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $suffix = [guid]::NewGuid().ToString('N').Substring(0, 8)
    $copy = Join-Path $SessionsRoot "$scenarioName-$stamp-$suffix"
    New-Item -ItemType Directory -Path $copy | Out-Null
}
$optionsFile = "$copy.settings.json"
$exitCode = 0
$succeeded = $false

# Everything below can fail with the copy already created: the copy and its options file are deleted by their exact path, unless -Keep is set or a leg continued with -Resume fails.
try {
    if (-not $isResume) {
        if ($useBase) { Copy-Contents $baseFolder $copy }
        Copy-Contents (Join-Path $scenarioFolder 'initial') $copy
        # The version is written here and not in each scenario: so it does not go stale with each kit version.
        $projectFile = Join-Path $copy '.cazul/project.md'
        if (Test-Path -LiteralPath $projectFile -PathType Leaf) {
            $kitVersion = (Get-Content -Raw -Encoding utf8 (Join-Path $kitRoot 'plugins/core/.claude-plugin/plugin.json') | ConvertFrom-Json).version
            $projectText = [IO.File]::ReadAllText($projectFile)
            [IO.File]::WriteAllText($projectFile, $projectText.Replace('{{kit-version}}', $kitVersion), [Text.UTF8Encoding]::new($false))
        }
        Invoke-Git $copy @('init', '--quiet')
        # The state file is the script's, not the session's: it must not show up in the copy's git status.
        Add-Content -LiteralPath (Join-Path $copy '.git/info/exclude') -Value "$stateFileName*" -Encoding utf8
        Invoke-Git $copy @('add', '--all')
        Invoke-Git $copy @('commit', '--quiet', '--allow-empty', '--message', 'Initial state')

        $stepsFolder = Join-Path $scenarioFolder 'steps'
        if (Test-Path -LiteralPath $stepsFolder) {
            foreach ($step in Get-ChildItem -LiteralPath $stepsFolder -Directory | Sort-Object Name) {
                Copy-Contents $step.FullName $copy
                Invoke-Git $copy @('add', '--all')
                Invoke-Git $copy @('commit', '--quiet', '--allow-empty', '--message', $step.Name)
            }
        }
        $sessionId = [guid]::NewGuid().ToString()
    }

    # The kit is loaded from this folder; without the `user` source, the human's configuration and the installed kit stay out.
    # --add-dir lets the session read the kit's assets/, which live outside the copy.
    $sessionArguments = if ($isResume) { @('--resume', $sessionId) } else { @('--session-id', $sessionId) }
    $claudeArgs = @(
        '-p', '--output-format', 'stream-json', '--verbose', '--model', $model,
        '--plugin-dir', (Join-Path $kitRoot 'plugins/core'), '--setting-sources', 'project,local', '--add-dir', $kitRoot
    ) + $sessionArguments
    if ($settings.permissionMode) { $claudeArgs += @('--permission-mode', $settings.permissionMode) }
    # A single list for --allowedTools: `tools` and `allow` add up. The request goes through stdin, so the variadic list swallows nothing.
    $allowedTools = @($settings.tools) + @($allowRules) | Where-Object { $_ }
    if ($allowedTools) { $claudeArgs += @('--allowedTools') + @($allowedTools) }
    if ($settings.options) {
        # File next to the copy, not inside: it does not dirty the toy repo and avoids JSON quotes on the command line.
        if (-not (Test-Path -LiteralPath $optionsFile)) {
            $pluginConfigs = @{ pluginConfigs = @{ 'cazul-ai@inline' = @{ options = $settings.options } } }
            $pluginConfigs | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $optionsFile -Encoding utf8
        }
        $claudeArgs += @('--settings', $optionsFile)
    }

    Write-Output $copy

    # The request goes through stdin: --allowedTools accepts several values and swallows the prompt if passed as an argument.
    $timer = [Diagnostics.Stopwatch]::StartNew()
    $session = Invoke-ClaudeSession $ClaudePath $claudeArgs $requestText $copy $tokenLimit $priorTokens
    $timer.Stop()
    $totalTokens = $priorTokens + $session.TotalTokens
    $totalCacheReadTokens = $priorCacheReadTokens + $session.CacheReadTokens
    if ($session.SessionId) { $sessionId = $session.SessionId }
    $totalTokensText = Format-TokenCount $totalTokens $totalCacheReadTokens
    $sessionTokensNote = if ($isResume) { " (this leg: $(Format-TokenCount $session.TotalTokens $session.CacheReadTokens))" } else { '' }

    # Saved before checking the transcript: even if that check fails, the run can be continued.
    Save-RunState $copy ([ordered]@{
            scenario        = $scenarioName
            sessionId       = $sessionId
            model           = $model
            tokens          = $totalTokens
            cacheReadTokens = $totalCacheReadTokens
            tokenLimit      = $tokenLimit
        })

    if ($session.CutOff) {
        Write-Warning "Incomplete run: the session was cut off after passing the limit of $tokenLimit tokens (consumed up to the cut: $totalTokensText$sessionTokensNote)."
    }
    else {
        Write-Host "Tokens consumed: $totalTokensText$sessionTokensNote (limit: $tokenLimit)."
    }

    try { Assert-SkillsComeFromKit $copy $sessionId $allowNoSkills }
    catch {
        if (-not $session.CutOff) { throw }
        Write-Warning $_.Exception.Message
    }

    Write-RunSummary ([pscustomobject]@{
            Copy            = $copy
            Transcript      = Get-TranscriptPath $copy $sessionId
            Session         = $session
            TotalTokens     = $totalTokens
            CacheReadTokens = $totalCacheReadTokens
            IsResume        = $isResume
            TokenLimit      = $tokenLimit
            Elapsed         = $timer.Elapsed
            Settings        = $settings
            Scenario        = $scenarioName
            Command         = Format-RunCommand $PSBoundParameters
        })
    # A continued leg cut off by the limit keeps the copy even without -Keep: it is the only way to continue it.
    $keepCutOffLeg = $isResume -and $session.CutOff
    if ($Keep -or $keepCutOffLeg) {
        Write-Host "Copy kept at «$copy»."
        Write-Host "To continue the session (if it asked): pwsh -NoProfile -File scripts/run-session.ps1 -Resume '$copy' -Request <file with the answer> -Keep"
        if ($session.CutOff) { Write-Host 'Cut off by the limit: to continue it, add -MaxTokens with a limit higher than the accumulated tokens.' }
    }
    else { Write-Host 'The copy is deleted when the run ends; with -Keep it stays so you can inspect it.' }

    if ($session.CutOff) { $exitCode = 2 }
    $succeeded = -not $keepCutOffLeg
}
catch {
    $copyNote = if ($Keep -or $isResume) { "The copy was kept at «$copy»." } else { 'The copy was deleted; run again with -Keep to inspect it.' }
    throw "$($_.Exception.Message) $copyNote"
}
finally {
    # A continued leg that fails or is cut off by the limit keeps the saved copy, even without -Keep: it is the only way to retry it.
    if (-not $Keep -and ($succeeded -or -not $isResume)) {
        foreach ($createdPath in @($copy, $optionsFile)) {
            if (Test-Path -LiteralPath $createdPath) { Remove-Item -LiteralPath $createdPath -Recurse -Force }
        }
    }
}

exit $exitCode
