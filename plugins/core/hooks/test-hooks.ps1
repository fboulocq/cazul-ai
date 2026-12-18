$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)

$pluginRoot = Split-Path $PSScriptRoot -Parent
$sessionStart = Join-Path $PSScriptRoot 'session-start.sh'
$preCompact = Join-Path $PSScriptRoot 'pre-compact.sh'
$installedVersion = (Get-Content (Join-Path $pluginRoot '.claude-plugin/plugin.json') -Raw | ConvertFrom-Json).version
$maxSeconds = 1.0
$originalPath = $env:PATH

# Claude Code runs the hooks with Git Bash, where `sh` is on the PATH; PowerShell may not have it.
$shell = (Get-Command sh -ErrorAction SilentlyContinue)?.Source
if (-not $shell) { $shell = Join-Path $env:ProgramFiles 'Git/usr/bin/sh.exe' }
if (-not (Test-Path -LiteralPath $shell)) { throw 'Cannot find `sh` (install Git for Windows)' }

# On Linux `sh` is dash, which has no arrays or process substitution: both hooks must parse under a POSIX shell.
$dash = Join-Path (Split-Path $shell -Parent) 'dash.exe'
if (-not (Test-Path -LiteralPath $dash)) { $dash = (Get-Command dash -ErrorAction SilentlyContinue)?.Source }
if ($dash) {
    foreach ($hook in 'session-start.sh', 'pre-compact.sh') {
        & $dash -n (Join-Path $PSScriptRoot $hook)
        if ($LASTEXITCODE -ne 0) { throw "$hook does not parse under dash (POSIX sh)" }
    }
    Write-Host 'OK: both hooks parse under dash (POSIX sh, as on Linux)'
}

$coordinatorLine = 'cazul-ai is active in this project: before the first action on any request in this repo, load skill `coordinator`; a delegated task follows its assignment instead.'

# Setup notices go last, after this header, which is printed only when there is at least one notice.
$noticeHeader = 'cazul-ai: setup notices. Raise them once, at the end of a reply about work in this repo, after its content and questions; never append them to an answer to an unrelated question, and do not repeat them in later replies.'

function Get-SyncLine {
    param([string] $RegisteredVersion)
    return "cazul-ai: ``.cazul/project.md`` records kit version $RegisteredVersion and the installed one is $installedVersion. Without stopping the work, tell the human in one line and suggest skill ``sync-setup``."
}

$brevityLine = 'cazul-ai: be brief (skill `ground-rules`, «Brevity»): to the human, the result first, short and grammatical, with no introduction or recap, and a diagram or worked example if they do not follow or you repeat an explanation; between agents, fragments with every required field; code, commands, paths and errors exact.'

# The brevity line goes right after the language line, so each language variant carries it attached.
$noLanguageLine = "cazul-ai: the project declares no language; reply in the language and register of the human message (voseo if they use it), even if the kit skills are in another language.`n$brevityLine"

function Get-LanguageLine {
    param([string] $Tag)
    return "cazul-ai: talk to the human and write what people read in $Tag (es-AR means voseo); ``.cazul/``, text between agents, identifiers and commits, in English (skill ``ground-rules``, «Language»).`n$brevityLine"
}

function Get-TwoLanguagesLine {
    param([string] $Tag, [string] $DocsTag)
    return "cazul-ai: talk to the human in $Tag and write what people read in the repo (plans, docs, code comments) in $DocsTag; es-AR, in either, means voseo; ``.cazul/``, text between agents, identifiers and commits, in English (skill ``ground-rules``, «Language»).`n$brevityLine"
}

$testRoot = Join-Path ([IO.Path]::GetTempPath()) "hooks-test-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $testRoot | Out-Null

function New-Project {
    param([string] $Name, $ProjectMarkdown, $StateMarkdown)
    $dir = Join-Path $testRoot $Name
    New-Item -ItemType Directory -Path $dir | Out-Null
    if ($null -ne $ProjectMarkdown -or $null -ne $StateMarkdown) {
        New-Item -ItemType Directory -Path (Join-Path $dir '.cazul') | Out-Null
    }
    if ($null -ne $ProjectMarkdown) {
        [IO.File]::WriteAllText((Join-Path $dir '.cazul/project.md'), $ProjectMarkdown)
    }
    if ($null -ne $StateMarkdown) {
        [IO.File]::WriteAllText((Join-Path $dir '.cazul/state.md'), $StateMarkdown)
    }
    return $dir
}

$autocompactVariables = 'CLAUDE_PLUGIN_OPTION_AUTOCOMPACT', 'CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE', 'CLAUDE_CODE_AUTO_COMPACT_WINDOW', 'DISABLE_AUTO_COMPACT', 'CLAUDE_PLUGIN_OPTION_UNATTENDED', 'CLAUDE_PLUGIN_OPTION_START_MODE'

# Each call starts without autocompact variables and sets only those in -Environment.
function Invoke-Hook {
    param([string] $Script, [string] $InputJson, [hashtable] $Environment = @{})
    $env:CLAUDE_PLUGIN_ROOT = $pluginRoot
    $env:PATH = (Split-Path $shell -Parent) + [IO.Path]::PathSeparator + $originalPath
    foreach ($name in $autocompactVariables) { Remove-Item "Env:$name" -ErrorAction SilentlyContinue }
    foreach ($name in $Environment.Keys) { Set-Item "Env:$name" $Environment[$name] }
    $stopwatch = [Diagnostics.Stopwatch]::StartNew()
    try { $lines = @($InputJson | & $shell $Script) }
    finally { foreach ($name in $autocompactVariables) { Remove-Item "Env:$name" -ErrorAction SilentlyContinue } }
    $stopwatch.Stop()
    if ($LASTEXITCODE -ne 0) { throw "$Script ended with code $LASTEXITCODE" }
    Write-Host ("    {0}: {1:N0} ms" -f (Split-Path $Script -Leaf), $stopwatch.Elapsed.TotalMilliseconds)
    if ($stopwatch.Elapsed.TotalSeconds -ge $maxSeconds) { throw "$Script took $($stopwatch.Elapsed.TotalSeconds) s" }
    return $lines
}

function Get-SessionStartInput {
    param([string] $Cwd, [string] $Source = 'startup')
    return (@{ hook_event_name = 'SessionStart'; source = $Source; cwd = $Cwd } | ConvertTo-Json -Compress)
}

# SessionStart (compact) input fields observed in T10: no agent_id or agent_type.
function Get-CompactionInput {
    param([string] $Cwd, [string] $Source)
    return ([ordered]@{ session_id = 's1'; transcript_path = 't.jsonl'; cwd = $Cwd; scratchpad_dir = 'x'; prompt_id = 'p1'; hook_event_name = 'SessionStart'; source = $Source; model = 'haiku' } | ConvertTo-Json -Compress)
}

$executorLine = 'cazul-ai: a delegated executor rereads its assignment (its task file) before continuing.'
$stateIntro = 'cazul-ai: the context was compacted or resumed. Read `.cazul/state.md` before continuing; these are its key sections, which may be cut:'
$stateCutLine = '[section cut at the size cap; read the rest in state.md]'

function Assert-Equal {
    param($Expected, $Actual, [string] $Message)
    if ($Expected -cne $Actual) { throw "$Message`nExpected: $Expected`nActual: $Actual" }
    Write-Host "OK: $Message"
}

$noAutocompact = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = 'unchanged' }
$overrideLine = 'cazul-ai: the environment variable CLAUDE_CODE_AUTO_COMPACT_WINDOW or DISABLE_AUTO_COMPACT is set and overrides the «Compact the conversation» option.'
$requestTail = 'without touching other keys or `~/.claude/`. The change takes effect from the next session.'
$ignoreRequest = ' Check with `git check-ignore` that Git ignores that file; if not, add it to `.gitignore`.'

# Only the local file asks to be ignored by Git; the shared one is versioned.
function Get-RequestTail {
    param([string] $File)
    if ($File -eq '.claude/settings.local.json') { return "$requestTail$ignoreRequest" }
    return $requestTail
}

function Get-SizeLine {
    param([int] $Window, [string] $File)
    return "cazul-ai: the «Compact the conversation» option is $Window tokens and ``$File`` does not match. With your tools, set ``autoCompactWindow: $Window`` (a number, in tokens) in that file and no ``autoCompactEnabled: false`` (create the file if it does not exist), $(Get-RequestTail $File)"
}

function Get-OffLine {
    param([string] $File)
    return "cazul-ai: the «Compact the conversation» option is ``off`` and ``$File`` does not match. With your tools, leave ``autoCompactEnabled: false`` in that file and no ``autoCompactWindow`` (create the file if it does not exist), $(Get-RequestTail $File)"
}

function Get-UntouchedLine {
    param([string] $File)
    return "cazul-ai: the «Compact the conversation» option is ``unchanged`` and ``$File`` has ``autoCompactWindow`` or ``autoCompactEnabled``. With your tools, remove those two keys from that file, $(Get-RequestTail $File)"
}

function Get-InvalidLine {
    param([string] $Value)
    return "cazul-ai: the value «$Value» of the «Compact the conversation» option is not valid (a size of at least 100000 tokens, such as ``270k`` or ``270000``, ``unchanged`` or ``off``); no change is requested."
}

function Set-Settings {
    param([string] $ProjectDir, [string] $RelativePath, [string] $Json)
    $path = Join-Path $ProjectDir $RelativePath
    New-Item -ItemType Directory -Force -Path (Split-Path $path -Parent) | Out-Null
    [IO.File]::WriteAllText($path, $Json)
}

# Returns what the hook prints about autocompact: the notices after the coordinator, language, brevity and notice header lines.
function Get-AutocompactOutput {
    param([string] $ProjectDir, [hashtable] $Environment)
    $lines = @(Invoke-Hook $sessionStart (Get-SessionStartInput $ProjectDir) $Environment)
    if ($lines[0] -cne $coordinatorLine) { throw "The first line is not the coordinator line: $($lines[0])" }
    if ("$($lines[1])`n$($lines[2])" -cne $noLanguageLine) { throw "Lines 2 and 3 are not the language and brevity lines: $($lines[1]) / $($lines[2])" }
    $notices = @($lines | Select-Object -Skip 3)
    if ($notices.Count -eq 0) { return '' }
    if ($notices[0] -cne $noticeHeader) { throw "The notices do not start with the notice header: $($notices[0])" }
    return ($notices | Select-Object -Skip 1) -join "`n"
}

try {
    $withoutMemory = New-Project -Name 'without cazul' -ProjectMarkdown $null
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $withoutMemory) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'without .cazul/ prints coordinator and the line to reply in the human language'

    $newFormat = "# Project`n`n- **Kit:** cazul-ai {0}`n- **Memory:** versioned`n- **Language:** es-AR`n`n## Components`n`n| Path | Stack and version | Version source |`n|---|---|---|`n"
    $sameVersion = New-Project -Name 'same version' -ProjectMarkdown ($newFormat -f $installedVersion)
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sameVersion) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'es-AR')" ($lines -join "`n") 'Language es-AR with the same version prints the es-AR language line'

    $english = New-Project -Name 'language en' -ProjectMarkdown (($newFormat -f $installedVersion) -replace 'es-AR', 'en')
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $english) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'en')" ($lines -join "`n") 'Language en prints the en language line'

    $withoutLanguage = New-Project -Name 'without language line' -ProjectMarkdown "# Project`n`n- **Kit:** cazul-ai $installedVersion`n- **Memory:** versioned`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $withoutLanguage) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'project.md without a Language line prints the line to reply in the human language'

    $header = "# Project`n`n- **Kit:** cazul-ai $installedVersion`n- **Memory:** versioned`n"

    $sameLanguages = New-Project -Name 'same languages' -ProjectMarkdown "$header- **Language:** es-AR`n- **Docs language:** es-AR`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sameLanguages) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'es-AR')" ($lines -join "`n") 'equal Language and Docs language print the single-language line'

    $docsSpanish = New-Project -Name 'languages en and es-AR' -ProjectMarkdown "$header- **Language:** en`n- **Docs language:** es-AR`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $docsSpanish) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-TwoLanguagesLine 'en' 'es-AR')" ($lines -join "`n") 'Language en and Docs language es-AR print each language with its tag'

    $docsEnglish = New-Project -Name 'languages es-AR and en' -ProjectMarkdown "$header- **Docs language:** en`n- **Language:** es-AR`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $docsEnglish) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-TwoLanguagesLine 'es-AR' 'en')" ($lines -join "`n") 'Language es-AR and Docs language en print each language with its tag, whatever the order'

    $onlyLanguage = New-Project -Name 'only language' -ProjectMarkdown "$header- **Language:** en`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $onlyLanguage) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'en')" ($lines -join "`n") 'only Language uses that language for both with the usual line'

    $onlyDocsLanguage = New-Project -Name 'only docs language' -ProjectMarkdown "$header- **Docs language:** es-AR`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $onlyDocsLanguage) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'only Docs language counts as an undeclared language'

    foreach ($source in 'startup', 'resume', 'clear', 'compact', 'fork') {
        $lines = @(Invoke-Hook $sessionStart (Get-SessionStartInput $withoutMemory $source) $noAutocompact)
        Assert-Equal 1 @($lines | Where-Object { $_ -ceq $brevityLine }).Count "source $source prints the brevity line once, without .cazul/"
        Assert-Equal $true ($lines.IndexOf($brevityLine) -eq 2) "source $source prints the brevity line right after the language line"
    }
    $lines = @(Invoke-Hook $sessionStart (Get-SessionStartInput $english) $noAutocompact)
    Assert-Equal 1 @($lines | Where-Object { $_ -ceq $brevityLine }).Count 'with Language set prints the brevity line once'

    $otherVersion = New-Project -Name 'other version' -ProjectMarkdown ($newFormat -f '0.0.1')
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $otherVersion) $noAutocompact
    $expectedSync = Get-SyncLine '0.0.1'
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'es-AR')`n$noticeHeader`n$expectedSync" ($lines -join "`n") 'another version adds the sync-setup line with both versions, last and under the notice header'

    $spanishHeadings = New-Project -Name 'headings in spanish' -ProjectMarkdown "# Proyecto`n`n- **Kit:** cazul-ai $installedVersion`n- **Memoria:** versionada`n- **Language:** es-AR`n`n## Componentes`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $spanishHeadings) $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'es-AR')" ($lines -join "`n") 'the kit has no previous format: Memoria or ## Componentes add no warning'

    $withoutKitLine = New-Project -Name 'without kit line' -ProjectMarkdown "# Project`n`n- **Stack:** PowerShell`n"
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $withoutKitLine) $noAutocompact
    $expectedSync = Get-SyncLine 'unrecorded'
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$expectedSync" ($lines -join "`n") 'without a Kit line says «unrecorded»'

    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $withoutMemory 'compact') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$executorLine" ($lines -join "`n") 'source compact without state.md prints only the delegated executor line'

    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $otherVersion 'resume') $noAutocompact
    Assert-Equal "$coordinatorLine`n$(Get-LanguageLine 'es-AR')`n$executorLine`n$noticeHeader`n$(Get-SyncLine '0.0.1')" ($lines -join "`n") 'resume with another version adds the executor line and keeps the notices last; a cwd with spaces and Windows backslashes resolves'

    # compact and resume: reinject the sections of state.md (input with the fields observed in T10).
    $stateFull = "# State`n`n- **Updated:** 2026-12-04`n`n## Goal`n`n- Not printed.`n`n## Progress`n`n<!-- fixed format -->`n- [ ] S01 - not printed`n`n## Where I left off`n`n- Hook written.`n`n## Next step`n`n- Run the tests.`n`n## Blockers and pending decisions`n`n<!-- one-line comment -->`n- None.`n`n## In flight`n`n- T11 with agent a1b2c3 in ``tasks/T11.md``.`n"
    $expectedSections = "## In flight`n- T11 with agent a1b2c3 in ``tasks/T11.md``.`n## Next step`n- Run the tests.`n## Blockers and pending decisions`n- None.`n## Where I left off`n- Hook written."
    $stateProject = New-Project -Name 'compact with state' -ProjectMarkdown $null
    New-Item -ItemType Directory -Path (Join-Path $stateProject '.cazul') | Out-Null
    [IO.File]::WriteAllText((Join-Path $stateProject '.cazul/state.md'), $stateFull)
    foreach ($source in 'compact', 'resume') {
        $lines = Invoke-Hook $sessionStart (Get-CompactionInput $stateProject $source) $noAutocompact
        Assert-Equal "$coordinatorLine`n$noLanguageLine`n$stateIntro`n$expectedSections`n$executorLine" ($lines -join "`n") "$source with state.md prints the four sections, without Goal or Progress, and the executor line"
    }
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $stateProject 'startup') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'startup with state.md does not print the sections'

    $stateCrlf = New-Project -Name 'compact with state crlf' -ProjectMarkdown $null
    New-Item -ItemType Directory -Path (Join-Path $stateCrlf '.cazul') | Out-Null
    [IO.File]::WriteAllText((Join-Path $stateCrlf '.cazul/state.md'), ($stateFull -replace "`n", "`r`n"))
    $lines = Invoke-Hook $sessionStart (Get-CompactionInput $stateCrlf 'compact') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$stateIntro`n$expectedSections`n$executorLine" ($lines -join "`n") 'state.md with CRLF line endings prints the same'

    $stateWithoutInFlight = New-Project -Name 'compact without in flight' -ProjectMarkdown $null
    New-Item -ItemType Directory -Path (Join-Path $stateWithoutInFlight '.cazul') | Out-Null
    [IO.File]::WriteAllText((Join-Path $stateWithoutInFlight '.cazul/state.md'), "## Where I left off`n`n- Only this.`n`n## Next step`n`n- Then that.`n")
    $lines = Invoke-Hook $sessionStart (Get-CompactionInput $stateWithoutInFlight 'compact') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$stateIntro`n## Next step`n- Then that.`n## Where I left off`n- Only this.`n$executorLine" ($lines -join "`n") 'without the Blockers and In flight sections prints those that exist, in the usual order'

    $stateWithoutSections = New-Project -Name 'compact without sections' -ProjectMarkdown $null
    New-Item -ItemType Directory -Path (Join-Path $stateWithoutSections '.cazul') | Out-Null
    [IO.File]::WriteAllText((Join-Path $stateWithoutSections '.cazul/state.md'), "# State`n`n## Goal`n`n- Nothing else.`n")
    $lines = Invoke-Hook $sessionStart (Get-CompactionInput $stateWithoutSections 'resume') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$stateIntro`n$executorLine" ($lines -join "`n") 'state.md without any of the sections asks to read it and prints no sections'

    $stateLong = New-Project -Name 'compact with long state' -ProjectMarkdown $null
    New-Item -ItemType Directory -Path (Join-Path $stateLong '.cazul') | Out-Null
    $longLines = (1..200 | ForEach-Object { "- Line $_ of a long section kept to pass the cap." }) -join "`n"
    [IO.File]::WriteAllText((Join-Path $stateLong '.cazul/state.md'), "## Where I left off`n`n$longLines`n`n## Next step`n`n- Still shown.`n`n## Blockers`n`n- Also shown.`n`n## In flight`n`n- Shown first.`n")
    $lines = @(Invoke-Hook $sessionStart (Get-CompactionInput $stateLong 'compact') $noAutocompact)
    # This state.md exceeds 6 KB: after coordinator, language, brevity and introduction come the sections, then the
    # executor line, and last the notice header and the size line.
    Assert-Equal $stateIntro $lines[3] 'the introduction comes right after the brevity line'
    $printed = @($lines | Select-Object -Skip 4 | Select-Object -SkipLast 3)
    $expectedHead = "## In flight`n- Shown first.`n## Next step`n- Still shown.`n## Blockers`n- Also shown.`n## Where I left off"
    Assert-Equal $expectedHead (($printed | Select-Object -First 7) -join "`n") 'a long section does not hide the others and the sections come in the order In flight, Next step, Blockers, Where I left off'
    Assert-Equal $stateCutLine $printed[-1] 'the long section is cut with the cap notice'
    $whereBody = ($printed | Select-Object -Skip 7 | Select-Object -SkipLast 1) -join "`n"
    Assert-Equal $true ($whereBody.Length -le 700) 'the body of the long section respects the 700-character cap'
    Assert-Equal $false (($lines -join "`n").Contains('Line 200 ')) 'what exceeds the section cap is not printed'
    Assert-Equal $executorLine $lines[-3] 'after the cut comes the executor line'
    Assert-Equal $noticeHeader $lines[-2] 'the notice header comes after the executor line'
    Assert-Equal $true $lines[-1].StartsWith('cazul-ai: `.cazul/state.md` is ') 'the size notice goes last, under the notice header'

    # Memory size: one warning per file over its cap (state.md 6 KB, project.md 10 KB).
    function Get-StateSizeLine {
        param([int] $Bytes)
        return "cazul-ai: ``.cazul/state.md`` is $([int][math]::Floor(($Bytes + 512) / 1024)) KB (cap 6 KB) and the orchestrator reads it at every start and compaction: rewrite it with its template (skill ``coordinator``, «Continuity»)."
    }
    function Get-ProjectSizeLine {
        param([int] $Bytes)
        return "cazul-ai: ``.cazul/project.md`` is $([int][math]::Floor(($Bytes + 512) / 1024)) KB (cap 10 KB) and the orchestrator reads it at every start and compaction: trim it (skill ``coordinator``, «Maintaining ``project.md``»)."
    }
    function New-SizedMemory {
        param([string] $Name, $StateBytes, $ProjectBytes)
        $dir = New-Project -Name $Name -ProjectMarkdown $null
        New-Item -ItemType Directory -Path (Join-Path $dir '.cazul') | Out-Null
        if ($null -ne $StateBytes) { [IO.File]::WriteAllText((Join-Path $dir '.cazul/state.md'), ('s' * $StateBytes)) }
        if ($null -ne $ProjectBytes) {
            # With an up-to-date Kit line, so the sync-setup warning does not appear; the rest is padding up to the requested size.
            $kitLine = "- **Kit:** cazul-ai $installedVersion`n"
            [IO.File]::WriteAllText((Join-Path $dir '.cazul/project.md'), ($kitLine + ('p' * ($ProjectBytes - $kitLine.Length))))
        }
        return $dir
    }

    $sizeState = New-SizedMemory 'size large state' 7000 $null
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeState) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-StateSizeLine 7000)" ($lines -join "`n") 'state.md over 6 KB prints its line with the size'

    $sizeAtCap = New-SizedMemory 'size state at the cap' 6144 10240
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeAtCap) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'state.md of 6144 bytes and project.md of 10240 bytes (exactly the cap) print nothing'

    $sizeUnder = New-SizedMemory 'size small' 2000 3000
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeUnder) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'state.md and project.md under the cap print nothing'
    Assert-Equal $false ($lines -ccontains $noticeHeader) 'without notices (same version, small files, autocompact unchanged) the notice header is absent'

    $sizeProject = New-SizedMemory 'size large project' $null 11000
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeProject) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-ProjectSizeLine 11000)" ($lines -join "`n") 'project.md over 10 KB prints its line with the size'
    Assert-Equal 1 @($lines | Where-Object { $_ -ceq $noticeHeader }).Count 'with a notice the header is printed once'
    Assert-Equal ([array]::IndexOf($lines, (Get-ProjectSizeLine 11000)) - 1) ([array]::IndexOf($lines, $noticeHeader)) 'with a notice the header precedes it'

    $sizeBoth = New-SizedMemory 'size both large' 31000 22000
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeBoth) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-StateSizeLine 31000)`n$(Get-ProjectSizeLine 22000)" ($lines -join "`n") 'both over the cap print both lines under one header, state.md first'

    $sizeMissing = New-SizedMemory 'size without files' $null $null
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeMissing) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'without state.md or project.md prints no size lines'

    $sizeCrlf = New-SizedMemory 'size crlf' $null $null
    [IO.File]::WriteAllText((Join-Path $sizeCrlf '.cazul/state.md'), ((('s' * 98) + "`r`n") * 70))
    $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $sizeCrlf) $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-StateSizeLine 7000)" ($lines -join "`n") 'state.md with CRLF measures the file bytes'

    $lines = Invoke-Hook $sessionStart (Get-CompactionInput $sizeState 'compact') $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine`n$stateIntro`n$executorLine`n$noticeHeader`n$(Get-StateSizeLine 7000)" ($lines -join "`n") 'in compact the size notice goes after the state.md sections and the executor line'

    # Unattended: one warning when the state.md line exists and differs from the plugin option; nothing when they match or the line (or file) is missing.
    function Get-UnattendedLine {
        param([string] $Option, [string] $StateLine)
        return "cazul-ai: unattended mode differs: the plugin option is ``$Option`` and the ``Unattended`` line of ``.cazul/state.md`` is ``$StateLine``. The mode is on only when both are on and equal; only the human sets the ``state.md`` line, so do not edit it."
    }
    $unattendedScenarios = @(
        @{ Name = 'match';           State = "- **Unattended:** local`n"; Option = 'local'; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'match with CRLF'; State = "- **Unattended:** local`r`n"; Option = 'local'; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'both off';        State = "- **Unattended:** off`n"; Option = $null; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'no state.md';     State = $null; Option = $null; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'mismatch';        State = "- **Unattended:** off`n"; Option = 'local'; Expected = "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-UnattendedLine 'local' 'off')" }
        @{ Name = 'mismatch with CRLF'; State = "- **Unattended:** branch`r`n"; Option = 'local'; Expected = "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-UnattendedLine 'local' 'branch')" }
        @{ Name = 'missing line';    State = "# State`n`n- **Updated:** 2026-12-14`n"; Option = 'branch'; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'no state.md, option on'; State = $null; Option = 'branch'; Expected = "$coordinatorLine`n$noLanguageLine" }
        @{ Name = 'empty value, option on'; State = "- **Unattended:**`n"; Option = 'branch'; Expected = "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-UnattendedLine 'branch' 'off')" }
        @{ Name = 'line on, option unset'; State = "- **Unattended:** branch`n"; Option = $null; Expected = "$coordinatorLine`n$noLanguageLine`n$noticeHeader`n$(Get-UnattendedLine 'off' 'branch')" }
    )
    foreach ($scenario in $unattendedScenarios) {
        $project = New-Project -Name "unattended $($scenario.Name)" -ProjectMarkdown $null -StateMarkdown $scenario.State
        $environment = $noAutocompact.Clone()
        if ($null -ne $scenario.Option) { $environment['CLAUDE_PLUGIN_OPTION_UNATTENDED'] = $scenario.Option }
        $lines = Invoke-Hook $sessionStart (Get-SessionStartInput $project) $environment
        Assert-Equal $scenario.Expected ($lines -join "`n") "unattended $($scenario.Name)"
    }

    $escapedDir = $withoutMemory -replace '\\', '\\'
    $spacedJson = '{"hook_event_name": "SessionStart", "cwd" : "' + $escapedDir + '"}'
    $lines = Invoke-Hook $sessionStart $spacedJson $noAutocompact
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'JSON with spaces around the colons'

    Push-Location $withoutMemory
    try { $lines = Invoke-Hook $sessionStart '' $noAutocompact } finally { Pop-Location }
    Assert-Equal "$coordinatorLine`n$noLanguageLine" ($lines -join "`n") 'without cwd in the JSON uses the current directory without failing'

    $expectedCompact = "The summary must keep: if this is the orchestrating session, the path of the active plan (with no plan, the request in progress and its pending steps), the current stage, the pending criteria, who has the work (executor and its ID) and the next step; if this is a delegated task, the assignment, its criteria, what is done and what is left.`nAlso keep what ``.cazul/state.md`` does not have yet: the path of ``state.md``, pending decisions, who holds which assignment (agent IDs), the path of the task file being worked on, the human's standing constraints and approvals given in the chat with their date (for example no PR yet, the release version, who designs what), uncommitted changes (files and why), and background work still running (agents, commands) with what to do with its result."
    $instructions = (Invoke-Hook $preCompact '{"hook_event_name":"PreCompact","trigger":"auto","cwd":"."}') -join "`n"
    Assert-Equal $expectedCompact $instructions 'PreCompact prints the instructions for the orchestrating session and for a delegated assignment'

    # Autocompact: the hook only detects and asks; it never writes.
    $local = '.claude/settings.local.json'
    $shared = '.claude/settings.json'

    $project = New-Project -Name 'autocompact default' -ProjectMarkdown $null
    Assert-Equal (Get-SizeLine 270000 $local) (Get-AutocompactOutput $project @{}) 'without configured options asks for 270k in the local file'
    Assert-Equal $false (Test-Path -LiteralPath (Join-Path $project '.claude')) 'the hook does not write the settings file'

    $project = New-Project -Name 'autocompact different size' -ProjectMarkdown $null
    Set-Settings $project $local '{ "autoCompactWindow": 270000 }'
    Assert-Equal (Get-SizeLine 300000 $local) (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '300k' }) 'a size different from the file asks for the new value'

    $project = New-Project -Name 'autocompact number prefix' -ProjectMarkdown $null
    Set-Settings $project $local '{ "autoCompactWindow": 2700000 }'
    Assert-Equal (Get-SizeLine 270000 $local) (Get-AutocompactOutput $project @{}) 'a value that only starts the same does not count as the requested size'

    $project = New-Project -Name 'autocompact up to date' -ProjectMarkdown $null
    Set-Settings $project $local "{`n  `"model`": `"opus`",`n  `"autoCompactWindow`" : 270000,`n  `"x`": 1`n}"
    Assert-Equal '' (Get-AutocompactOutput $project @{}) 'with the size already in the file prints nothing about autocompact'
    Assert-Equal '' (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '270000' }) 'the size in tokens without suffix equals 270k'
    Assert-Equal '' (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '0270k' }) 'a leading zero does not change the size'
    Assert-Equal '' (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '0270000' }) 'a leading zero without k is still read in tokens'

    $project = New-Project -Name 'autocompact size and off' -ProjectMarkdown $null
    Set-Settings $project $local '{ "autoCompactWindow": 270000, "autoCompactEnabled": false }'
    Assert-Equal (Get-SizeLine 270000 $local) (Get-AutocompactOutput $project @{}) 'a size with autoCompactEnabled false in the file asks to fix it'

    $project = New-Project -Name 'autocompact off' -ProjectMarkdown $null
    $off = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = 'off' }
    Assert-Equal (Get-OffLine $local) (Get-AutocompactOutput $project $off) 'off without a file asks for autoCompactEnabled false'
    Set-Settings $project $local '{ "autoCompactEnabled": false }'
    Assert-Equal '' (Get-AutocompactOutput $project $off) 'off with autoCompactEnabled false already in the file prints nothing'
    Set-Settings $project $local '{ "autoCompactEnabled": false, "autoCompactWindow": 270000 }'
    Assert-Equal (Get-OffLine $local) (Get-AutocompactOutput $project $off) 'off with autoCompactWindow in the file asks to remove it'

    $project = New-Project -Name 'autocompact unchanged' -ProjectMarkdown $null
    $untouched = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = 'unchanged' }
    Assert-Equal '' (Get-AutocompactOutput $project $untouched) 'unchanged without a file prints nothing'
    Set-Settings $project $local '{ "model": "opus" }'
    Assert-Equal '' (Get-AutocompactOutput $project $untouched) 'unchanged with other keys prints nothing'
    Set-Settings $project $local '{ "autoCompactWindow": 270000 }'
    Assert-Equal (Get-UntouchedLine $local) (Get-AutocompactOutput $project $untouched) 'unchanged with autoCompactWindow asks to remove it'
    Set-Settings $project $local '{ "autoCompactEnabled": false }'
    Assert-Equal (Get-UntouchedLine $local) (Get-AutocompactOutput $project $untouched) 'unchanged with autoCompactEnabled asks to remove it'

    $project = New-Project -Name 'autocompact shared' -ProjectMarkdown $null
    $sharedOptions = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE = 'shared' }
    Set-Settings $project $local '{ "autoCompactWindow": 270000 }'
    Assert-Equal (Get-SizeLine 270000 $shared) (Get-AutocompactOutput $project $sharedOptions) 'shared asks for the size in settings.json even if the local file already has it'
    Set-Settings $project $shared '{ "autoCompactWindow": 270000 }'
    Assert-Equal '' (Get-AutocompactOutput $project $sharedOptions) 'shared with settings.json up to date prints nothing'
    $sharedOff = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE = 'shared'; CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = 'off' }
    Assert-Equal (Get-OffLine $shared) (Get-AutocompactOutput $project $sharedOff) 'shared with off asks about settings.json'
    $sharedUntouched = @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE = 'shared'; CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = 'unchanged' }
    Assert-Equal (Get-UntouchedLine $shared) (Get-AutocompactOutput $project $sharedUntouched) 'shared with unchanged asks to remove the keys from settings.json'

    $project = New-Project -Name 'autocompact shared without ignore' -ProjectMarkdown $null
    Set-Settings $project $shared '{ "autoCompactWindow": 300000 }'
    $sharedRequests = @{
        'size'      = $sharedOptions
        'off'       = $sharedOff
        'unchanged' = $sharedUntouched
    }
    foreach ($name in $sharedRequests.Keys) {
        $output = Get-AutocompactOutput $project $sharedRequests[$name]
        Assert-Equal $true ($output -ne '') "shared with $name makes a request (the test case needs it)"
        Assert-Equal $false $output.Contains('git check-ignore') "shared with $name does not ask for the file to be ignored by Git"
    }

    $project = New-Project -Name 'autocompact invalid' -ProjectMarkdown $null
    foreach ($invalid in 'abc', '50k', '99999', 'k', '2.5k', '12345678', '12345678k', '000012345678', '00012345') {
        Assert-Equal (Get-InvalidLine $invalid) (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = $invalid }) "the invalid value $invalid is warned about without requesting changes"
    }
    Assert-Equal (Get-SizeLine 100000 $local) (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '100k' }) 'the minimum of 100k is valid'
    Assert-Equal (Get-SizeLine 1000000 $local) (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '1000000' }) 'a 7-digit number is still valid'
    Assert-Equal (Get-SizeLine 270000 $local) (Get-AutocompactOutput $project @{ CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '00000270k' }) 'leading zeros do not count toward the 7-digit cap'

    $project = New-Project -Name 'autocompact variable' -ProjectMarkdown $null
    Set-Settings $project $local '{ "autoCompactWindow": 270000 }'
    foreach ($variable in 'CLAUDE_CODE_AUTO_COMPACT_WINDOW', 'DISABLE_AUTO_COMPACT') {
        Assert-Equal $overrideLine (Get-AutocompactOutput $project @{ $variable = '1' }) "$variable set warns that it overrides the option"
    }
    $project = New-Project -Name 'autocompact variable without file' -ProjectMarkdown $null
    Assert-Equal "$overrideLine`n$(Get-SizeLine 270000 $local)" (Get-AutocompactOutput $project @{ DISABLE_AUTO_COMPACT = '1' }) 'the variable warning does not replace the change request'

    $registeredHooks = (Get-Content (Join-Path $PSScriptRoot 'hooks.json') -Raw | ConvertFrom-Json).hooks
    # Start mode manual: nothing at start; after a compaction or resume only the state.md sections, and only
    # where `.cazul/state.md` exists; PreCompact is silent without `.cazul/`.
    $manual = @{ CLAUDE_PLUGIN_OPTION_START_MODE = 'manual'; CLAUDE_PLUGIN_OPTION_AUTOCOMPACT = '1k' }
    $manualProject = New-Project 'manual-mode' "- **Kit:** cazul-ai 0.0.1`n- **Language:** es-AR`n" "## Next step`n- Run the tests.`n"
    foreach ($source in 'startup', 'clear', 'fork') {
        $lines = @(Invoke-Hook $sessionStart (Get-SessionStartInput $manualProject $source) $manual)
        Assert-Equal 0 $lines.Count "manual mode prints nothing on $source, notices included"
    }
    $lines = Invoke-Hook $sessionStart (Get-CompactionInput $manualProject 'compact') $manual
    Assert-Equal "$stateIntro`n## Next step`n- Run the tests.`n$executorLine" ($lines -join "`n") 'manual mode prints only the state.md sections after a compaction'
    $manualBare = New-Project 'manual-bare' $null $null
    $lines = @(Invoke-Hook $sessionStart (Get-CompactionInput $manualBare 'resume') $manual)
    Assert-Equal 0 $lines.Count 'manual mode without .cazul/ prints nothing after a resume'
    $lines = @(Invoke-Hook $preCompact ((@{ hook_event_name = 'PreCompact'; trigger = 'auto'; cwd = $manualBare } | ConvertTo-Json -Compress)) $manual)
    Assert-Equal 0 $lines.Count 'manual mode PreCompact is silent without .cazul/'
    $lines = @(Invoke-Hook $preCompact ((@{ hook_event_name = 'PreCompact'; trigger = 'auto'; cwd = $manualProject } | ConvertTo-Json -Compress)) $manual)
    Assert-Equal 2 $lines.Count 'manual mode PreCompact keeps its instructions where .cazul/ exists'

    $sessionStartMatcher = $registeredHooks.SessionStart[0].matcher
    $preCompactMatcher = $registeredHooks.PreCompact[0].matcher
    foreach ($source in 'startup', 'resume', 'clear', 'compact', 'fork') {
        if ($source -notin $sessionStartMatcher.Split('|')) { throw "The SessionStart matcher does not cover $source" }
    }
    foreach ($trigger in 'manual', 'auto') {
        if ($trigger -notin $preCompactMatcher.Split('|')) { throw "The PreCompact matcher does not cover $trigger" }
    }
    Write-Host 'OK: hooks.json covers the SessionStart sources and the PreCompact triggers'
}
finally {
    $env:PATH = $originalPath
    Remove-Item Env:CLAUDE_PLUGIN_ROOT -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -LiteralPath $testRoot -Recurse -Force }
}
