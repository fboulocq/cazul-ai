<#
.SYNOPSIS
    Tests run-session.ps1 with a fake claude that records its arguments, its stdin and its working folder.

.EXAMPLE
    pwsh -NoProfile -File scripts/test-run-session.ps1
#>
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$runner = Join-Path $PSScriptRoot 'run-session.ps1'
$kitRoot = Split-Path -Parent $PSScriptRoot
$failures = 0

# Everything goes in the user's local data folder and not in Temp (see test-check-skills.ps1).
# The folder gets a unique name and is deleted whole at the end, by its exact path.
$localData = [Environment]::GetFolderPath('LocalApplicationData')
$workRoot = Join-Path $localData "cazul-ai-tests/run-session-$([guid]::NewGuid().ToString('N'))"
$scenariosRoot = Join-Path $workRoot 'scenarios'
$sessionsRoot = Join-Path $workRoot 'sessions'
$fakeClaude = Join-Path $workRoot 'fake-claude.ps1'
$fakeLog = Join-Path $workRoot 'fake-claude-log.json'
$transcriptsRoot = Join-Path $workRoot 'transcripts'
# Skills «read from another path» live here: a real, rooted folder outside the kit on any OS.
$outsideKitRoot = Join-Path $workRoot 'outside-kit'
$requestText = "Add a line to notes.txt`nand tell me when you are done."

function New-ScenarioFolder([string] $name, [string] $settingsJson) {
    $folder = Join-Path $scenariosRoot $name
    New-Item -ItemType Directory -Path "$folder/initial", "$folder/steps/01-add-notes", "$folder/steps/02-edit-readme" | Out-Null
    Set-Content -Path "$folder/initial/README.md" -Value 'Toy repo' -Encoding utf8
    Set-Content -Path "$folder/steps/01-add-notes/notes.txt" -Value 'first note' -Encoding utf8
    Set-Content -Path "$folder/steps/02-edit-readme/README.md" -Value 'Toy repo edited' -Encoding utf8
    Set-Content -Path "$folder/request.txt" -Value $requestText -Encoding utf8 -NoNewline
    Set-Content -Path "$folder/scenario.json" -Value $settingsJson -Encoding utf8
}

# A fake claude is a script that records how it was called; the test injects it with -ClaudePath.
# It also writes a transcript like the real one (<root>/<cwd with non-alphanumerics as «-»>/<session id>.jsonl);
# FAKE_CLAUDE_TRANSCRIPT_MODE chooses which skills it claims to have loaded:
#   kit      a kit skill inside the kit folder and a non-kit skill outside it
#   other    a kit skill inside the kit folder and another one in a different path
#   sibling  a kit skill in a folder that only shares the kit name's prefix
#   none     no skill loaded
#   missing  writes no transcript
# FAKE_CLAUDE_OUTSIDE_DIR is the folder outside the kit that the kit and other modes read from.
# FAKE_CLAUDE_SIBLING_SUFFIX, if set, creates next to the copy a folder named like the copy plus that suffix.
# FAKE_CLAUDE_CREATE_FILE, if set, is the name of a file the session creates in the copy (so git status has something to show).
# FAKE_CLAUDE_INIT_SESSION_ID, if set, is the id the system/init event (and the transcript) state instead of the one passed as argument.
# FAKE_CLAUDE_STREAM_MODE chooses which usage it emits on stdout (stream-json events, with a repeated id and a subagent one):
#   (empty)  nothing
#   under    30000 counted tokens (and 12000 cache read) and ends
#   cache    the same 30000 counted, but 150000 cache read: that alone would pass any limit in the tests
#   over     70000 counted tokens (and 21000 cache read), another 100000 later, and stays alive with a grandchild process until cut off
function New-FakeClaude {
    $script = @'
[Console]::InputEncoding = [Text.UTF8Encoding]::new($false)
$streamMode = $env:FAKE_CLAUDE_STREAM_MODE
$lingeringChild = $null
if ($streamMode -eq 'over') {
    # -WindowStyle exists only on Windows; elsewhere Start-Process rejects it.
    $hidden = if ($IsWindows) { @{ WindowStyle = 'Hidden' } } else { @{} }
    $lingeringChild = Start-Process -FilePath ([Environment]::ProcessPath) -ArgumentList '-NoProfile', '-Command', 'Start-Sleep -Seconds 300' -PassThru @hidden
}
$record = [ordered]@{
    args     = @($args)
    stdin    = [IO.StreamReader]::new([Console]::OpenStandardInput(), [Text.UTF8Encoding]::new($false)).ReadToEnd()
    cwd      = (Get-Location).ProviderPath
    pid      = $PID
    childPid = $lingeringChild.Id
}
$record | ConvertTo-Json -Depth 3 | Set-Content -Path $env:FAKE_CLAUDE_LOG -Encoding utf8
if ($env:FAKE_CLAUDE_SIBLING_SUFFIX) {
    $sibling = "$((Get-Location).ProviderPath)$env:FAKE_CLAUDE_SIBLING_SUFFIX"
    New-Item -ItemType Directory -Path $sibling | Out-Null
    Set-Content -Path (Join-Path $sibling 'data.txt') -Value 'not from the copy' -Encoding utf8
}
if ($env:FAKE_CLAUDE_CREATE_FILE) { Set-Content -Path $env:FAKE_CLAUDE_CREATE_FILE -Value 'made by the session' -Encoding utf8 }

$idFlag = if ($args -contains '--resume') { '--resume' } else { '--session-id' }
$sessionId = if ($env:FAKE_CLAUDE_INIT_SESSION_ID) { $env:FAKE_CLAUDE_INIT_SESSION_ID } else { $args[[array]::IndexOf($args, $idFlag) + 1] }
@{ type = 'system'; subtype = 'init'; session_id = $sessionId } | ConvertTo-Json -Compress

function New-SkillEvents([string] $skill, [string] $baseDirectory) {
    @(
        @{ type = 'assistant'; message = @{ role = 'assistant'; content = @(@{ type = 'tool_use'; name = 'Skill'; input = @{ skill = $skill } }) } }
        @{ type = 'user'; message = @{ role = 'user'; content = @(@{ type = 'text'; text = "Base directory for this skill: $baseDirectory`n`n# Content" }) } }
    )
}

$mode = $env:FAKE_CLAUDE_TRANSCRIPT_MODE
if ($mode -ne 'missing') {
    $kit = $env:FAKE_CLAUDE_KIT_DIR
    $inKit = New-SkillEvents 'cazul-ai:implement-task' ([IO.Path]::Combine($kit, 'plugins', 'core', 'skills', 'implement-task'))
    $events = switch ($mode) {
        'kit' { $inKit + (New-SkillEvents 'plugin-authoring' ([IO.Path]::Combine($env:FAKE_CLAUDE_OUTSIDE_DIR, 'bundled-skills', 'plugin-authoring'))) }
        'other' { $inKit + (New-SkillEvents 'cazul-ai:review-changes' ([IO.Path]::Combine($env:FAKE_CLAUDE_OUTSIDE_DIR, 'elsewhere', 'flow', 'review-changes'))) }
        'sibling' { New-SkillEvents 'cazul-ai:implement-task' ([IO.Path]::Combine("$kit-copy", 'flow', 'implement-task')) }
        'none' { @(@{ type = 'user'; message = @{ role = 'user'; content = @(@{ type = 'text'; text = 'no skills' }) } }) }
    }
    $folder = Join-Path $env:FAKE_CLAUDE_TRANSCRIPTS_ROOT ((Get-Location).ProviderPath -replace '[^a-zA-Z0-9]', '-')
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $events | ForEach-Object { $_ | ConvertTo-Json -Depth 6 -Compress } | Set-Content -Path (Join-Path $folder "$sessionId.jsonl") -Encoding utf8
}

# Counted tokens are 4 input, 6 output and the rest cache creation; cache read goes apart.
function Write-AssistantEvent([string] $messageId, [int] $countedTokens, [int] $cacheReadTokens, [string] $parentToolUseId = $null) {
    $usage = @{
        input_tokens                = 4
        cache_creation_input_tokens = $countedTokens - 10
        cache_read_input_tokens     = $cacheReadTokens
        output_tokens               = 6
    }
    $message = @{ id = $messageId; role = 'assistant'; content = @(@{ type = 'text'; text = "answer $messageId" }); usage = $usage }
    @{ type = 'assistant'; parent_tool_use_id = $parentToolUseId; message = $message } | ConvertTo-Json -Depth 6 -Compress
}

if ($streamMode) {
    $firstCache, $secondCache = if ($streamMode -eq 'cache') { 60000, 90000 } else { 5000, 7000 }
    Write-AssistantEvent 'msg_1' 10000 $firstCache
    Write-AssistantEvent 'msg_1' 10000 $firstCache
    Write-AssistantEvent 'msg_2' 20000 $secondCache 'toolu_1'
}
if ($streamMode -eq 'over') {
    Write-AssistantEvent 'msg_3' 40000 9000
    Write-AssistantEvent 'msg_4' 100000 0
    while ($true) { Start-Sleep -Seconds 1 }
}
'@
    Set-Content -Path $fakeClaude -Value $script -Encoding utf8
}

function Set-FakeClaudeEnvironment([string] $transcriptMode, [string] $streamMode = '', [string] $createdFile = '') {
    if (Test-Path $fakeLog) { Remove-Item $fakeLog }
    $env:FAKE_CLAUDE_LOG = $fakeLog
    $env:FAKE_CLAUDE_TRANSCRIPTS_ROOT = $transcriptsRoot
    $env:FAKE_CLAUDE_KIT_DIR = $kitRoot
    $env:FAKE_CLAUDE_OUTSIDE_DIR = $outsideKitRoot
    $env:FAKE_CLAUDE_TRANSCRIPT_MODE = $transcriptMode
    $env:FAKE_CLAUDE_STREAM_MODE = $streamMode
    $env:FAKE_CLAUDE_CREATE_FILE = $createdFile
}

function Invoke-Session([string] $scenario) {
    Set-FakeClaudeEnvironment 'kit'
    $path = & $runner -Scenario $scenario -ScenariosRoot $scenariosRoot -SessionsRoot $sessionsRoot -ClaudePath $fakeClaude -TranscriptsRoot $transcriptsRoot -Keep 6>$null |
        Select-Object -Last 1
    $call = Get-Content -Raw -Encoding utf8 $fakeLog | ConvertFrom-Json
    return [pscustomobject]@{ Path = $path; Call = $call }
}

# Runs the script and returns everything it showed (output, warnings) and the error, if any.
function Invoke-RunnerCapturing([hashtable] $parameters, [string] $transcriptMode, [string] $streamMode, [string] $createdFile) {
    Set-FakeClaudeEnvironment $transcriptMode $streamMode $createdFile
    $failure = $null
    $global:LASTEXITCODE = 0
    $output = try {
        & $runner @parameters -ScenariosRoot $scenariosRoot -SessionsRoot $sessionsRoot -ClaudePath $fakeClaude -TranscriptsRoot $transcriptsRoot *>&1 | Out-String
    }
    catch { $failure = $_.Exception.Message }
    $sessionRan = Test-Path $fakeLog
    $call = if ($sessionRan) { Get-Content -Raw -Encoding utf8 $fakeLog | ConvertFrom-Json }
    return [pscustomobject]@{ Output = $output; Failure = $failure; SessionRan = $sessionRan; Call = $call; ExitCode = $LASTEXITCODE }
}

function Invoke-SessionCapturingOutput([string] $scenario, [string] $transcriptMode, [string] $streamMode = '', [hashtable] $extraParameters = @{}, [string] $createdFile = '') {
    return Invoke-RunnerCapturing (@{ Scenario = $scenario } + $extraParameters) $transcriptMode $streamMode $createdFile
}

function Invoke-ResumeCapturing([string] $copy, [string] $requestFile, [string] $streamMode = '', [hashtable] $extraParameters = @{}) {
    return Invoke-RunnerCapturing (@{ Resume = $copy; Request = $requestFile } + $extraParameters) 'kit' $streamMode ''
}

function Get-CopyFromOutput([string] $output) {
    return [regex]::Match($output, 'Copy: (.+)').Groups[1].Value.Trim()
}

function Get-SessionIdFromCall($call, [string] $flag) {
    return $call.args[[array]::IndexOf(@($call.args), $flag) + 1]
}

# Waits for the process to end (killing is asynchronous for the system); says whether it is still alive after the timeout.
function Test-ProcessAlive([int] $processId) {
    $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
    if (-not $process) { return $false }
    return -not $process.WaitForExit(5000)
}

function Get-GitOutput([string] $folder, [string[]] $gitArgs) {
    return (git -C $folder @gitArgs 2>&1 | Out-String).Trim()
}

# Runs the start hook on a project folder, with no autocompact options in the environment, and returns every line
# except the three always printed (entry point, declared language, brevity): any other line is a warning a scenario
# must not trigger (kit version behind, autocompact request, no language declared, memory over its size cap...).
function Get-HookWarnings([string] $projectDir) {
    $env:CLAUDE_PLUGIN_ROOT = (Join-Path $kitRoot 'plugins/core')
    foreach ($name in 'CLAUDE_PLUGIN_OPTION_AUTOCOMPACT', 'CLAUDE_PLUGIN_OPTION_AUTOCOMPACT_FILE', 'CLAUDE_CODE_AUTO_COMPACT_WINDOW', 'DISABLE_AUTO_COMPACT') { Remove-Item "Env:$name" -ErrorAction SilentlyContinue }
    $json = @{ cwd = $projectDir } | ConvertTo-Json -Compress
    $lines = @($json | & $shell (Join-Path $kitRoot 'plugins/core/hooks/session-start.sh'))
    return @($lines | Where-Object {
            $_.Trim() -and
            $_ -notlike 'cazul-ai is active in this project*' -and
            $_ -notlike 'cazul-ai: talk to the human*' -and
            $_ -notlike 'cazul-ai: be brief*' -and
            $_ -notlike 'cazul-ai: setup notices*'
        })
}

function Test-Case([string] $name, [scriptblock] $body) {
    try {
        $problem = & $body
        if ($problem) { throw $problem }
        Write-Host "OK: $name"
    }
    catch {
        Write-Host "FAIL: $name`n$($_.Exception.Message)" -ForegroundColor Red
        $script:failures++
    }
}

New-Item -ItemType Directory -Path $workRoot | Out-Null
try {
    New-FakeClaude
    New-ScenarioFolder 'full' '{ "model": "haiku", "permissionMode": "plan", "tools": ["Read", "Grep"] }'
    New-ScenarioFolder 'minimal' '{ "permissionMode": "plan", "futureField": { "limit": 1 } }'
    New-ScenarioFolder 'with-options' '{ "options": { "test_strategy": "tdd", "review_mode": "fast" } }'
    New-ScenarioFolder 'low-limit' '{ "maxTokens": 50000 }'
    New-ScenarioFolder 'with-expected' '{ "maxTokens": 50000, "expected": "Adds the note without touching the README" }'
    New-ScenarioFolder 'no-skills' '{ "noSkills": true }'
    New-ScenarioFolder 'with-allow' '{ "tools": ["Read"], "allow": ["Bash(pytest*)", "Edit"] }'
    New-ScenarioFolder 'no-skills-text' '{ "noSkills": "yes" }'
    New-ScenarioFolder 'allow-text' '{ "allow": "Bash(pytest*)" }'
    New-ScenarioFolder 'allow-blank' '{ "allow": ["Edit", " "] }'
    New-ScenarioFolder 'asks-opus' '{ "model": "opus" }'
    New-ScenarioFolder 'asks-opus-by-id' '{ "model": "claude-opus-4-5" }'

    New-ScenarioFolder 'with-base' '{ "base": true }'
    New-ScenarioFolder 'base-text' '{ "base": "yes" }'
    New-ScenarioFolder 'with-version' '{ }'
    New-Item -ItemType Directory -Path "$scenariosRoot/_base/.claude" | Out-Null
    Set-Content -Path "$scenariosRoot/_base/common.txt" -Value 'from the base' -Encoding utf8
    Set-Content -Path "$scenariosRoot/_base/README.md" -Value 'Base README' -Encoding utf8
    Set-Content -Path "$scenariosRoot/_base/.claude/settings.json" -Value '{}' -Encoding utf8
    Set-Content -Path "$scenariosRoot/with-base/initial/common.txt" -Value 'from the scenario' -Encoding utf8
    New-Item -ItemType Directory -Path "$scenariosRoot/with-version/initial/.cazul" | Out-Null
    Set-Content -Path "$scenariosRoot/with-version/initial/.cazul/project.md" -Value "- **Kit:** cazul-ai {{kit-version}}`n- **Memory:** versioned" -Encoding utf8

    $first = Invoke-Session 'full'
    $second = Invoke-Session 'full'
    $minimal = Invoke-Session 'minimal'
    $withOptions = Invoke-Session 'with-options'

    Test-Case 'the copy is a new folder inside the sessions root' {
        if (-not (Test-Path -LiteralPath $first.Path -PathType Container)) { return "the copy «$($first.Path)» does not exist" }
        $parent = Split-Path -Parent $first.Path
        if ($parent -ne $sessionsRoot) { return "the copy is in «$parent», not in «$sessionsRoot»" }
    }

    Test-Case 'two runs of the same scenario use different folders' {
        if ($first.Path -eq $second.Path) { return 'the same folder was reused' }
        if (-not (Test-Path -LiteralPath $first.Path)) { return 'the first copy disappeared' }
    }

    Test-Case 'the copy has the files of the initial state and the steps, without the scenario folders' {
        $readme = (Get-Content -Raw -Encoding utf8 (Join-Path $first.Path 'README.md')).Trim()
        if ($readme -ne 'Toy repo edited') { return "README.md ended up «$readme»" }
        if (-not (Test-Path (Join-Path $first.Path 'notes.txt'))) { return 'notes.txt from step 01 is missing' }
        foreach ($extra in 'initial', 'steps', 'request.txt', 'scenario.json') {
            if (Test-Path (Join-Path $first.Path $extra)) { return "the copy should not have «$extra»" }
        }
    }

    Test-Case 'git: initial commit and one commit per step, in order and with the step name' {
        $messages = (Get-GitOutput $first.Path @('log', '--reverse', '--format=%s')) -split '\r?\n'
        $expected = @('Initial state', '01-add-notes', '02-edit-readme')
        if (($messages -join '|') -ne ($expected -join '|')) { return "commits: $($messages -join ', ')" }
    }

    Test-Case 'git: the tree is clean and the identity was not saved in the configuration' {
        $status = Get-GitOutput $first.Path @('status', '--porcelain')
        if ($status) { return "dirty tree: $status" }
        $localUser = Get-GitOutput $first.Path @('config', '--local', '--get', 'user.name')
        if ($localUser) { return "user.name stayed in the local configuration: $localUser" }
    }

    Test-Case 'claude opens in the copy, with the scenario options and the request on stdin' {
        $sessionIdIndex = [array]::IndexOf(@($first.Call.args), '--session-id')
        if ($sessionIdIndex -lt 0) { return "no --session-id: $($first.Call.args -join ' ')" }
        $sessionId = $first.Call.args[$sessionIdIndex + 1]
        $expectedArgs = @(
            '-p', '--output-format', 'stream-json', '--verbose', '--model', 'haiku',
            '--plugin-dir', (Join-Path $kitRoot 'plugins/core'), '--setting-sources', 'project,local', '--add-dir', $kitRoot,
            '--session-id', $sessionId,
            '--permission-mode', 'plan', '--allowedTools', 'Read', 'Grep'
        )
        if (($first.Call.args -join '|') -ne ($expectedArgs -join '|')) { return "args: $($first.Call.args -join ' ')" }
        if ($sessionId -notmatch '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') { return "invalid session id: $sessionId" }
        if ($first.Call.cwd -ne $first.Path) { return "cwd «$($first.Call.cwd)» differs from the copy «$($first.Path)»" }
        if ($first.Call.stdin.Trim() -ne $requestText) { return "stdin: «$($first.Call.stdin)»" }
    }

    Test-Case 'without model in scenario.json it uses sonnet, and unknown fields do not break it' {
        $modelIndex = [array]::IndexOf(@($minimal.Call.args), '--model')
        if ($modelIndex -lt 0 -or $minimal.Call.args[$modelIndex + 1] -ne 'sonnet') { return "args: $($minimal.Call.args -join ' ')" }
        if ($minimal.Call.args -contains '--allowedTools') { return 'without tools it should not pass --allowedTools' }
    }

    Test-Case 'the scenario options go through --settings, in a file outside the copy' {
        $settingsIndex = [array]::IndexOf(@($withOptions.Call.args), '--settings')
        if ($settingsIndex -lt 0) { return "no --settings: $($withOptions.Call.args -join ' ')" }
        $settingsFile = $withOptions.Call.args[$settingsIndex + 1]
        if (-not (Test-Path -LiteralPath $settingsFile)) { return "the file «$settingsFile» does not exist" }
        if ((Split-Path -Parent $settingsFile) -ne $sessionsRoot) { return "the file is at «$settingsFile», not in the sessions root" }
        $pluginConfigs = (Get-Content -Raw -Encoding utf8 $settingsFile | ConvertFrom-Json).pluginConfigs
        # With --plugin-dir the plugin is called «cazul-ai@inline»: with another key the session does not see the options.
        $keys = @($pluginConfigs.PSObject.Properties.Name) -join ','
        if ($keys -ne 'cazul-ai@inline') { return "plugin keys: $keys" }
        $options = $pluginConfigs.'cazul-ai@inline'.options
        if ($options.test_strategy -ne 'tdd' -or $options.review_mode -ne 'fast') { return "options: $($options | ConvertTo-Json -Compress)" }
        if (Get-GitOutput $withOptions.Path @('status', '--porcelain')) { return 'the file dirtied the copy' }
    }

    Test-Case 'without options in the scenario --settings is not passed' {
        if ($minimal.Call.args -contains '--settings') { return "args: $($minimal.Call.args -join ' ')" }
    }

    Test-Case 'kit skills read from the kit folder: the run does not fail, even with a non-kit skill outside it' {
        $run = Invoke-SessionCapturingOutput 'full' 'kit'
        if ($run.Failure) { return "failed: $($run.Failure)" }
    }

    Test-Case 'a kit skill read from another path marks the run as failed, after the session' {
        $run = Invoke-SessionCapturingOutput 'full' 'other'
        if (-not $run.Failure) { return 'did not fail' }
        if (-not $run.SessionRan) { return 'failed before the session ran' }
        if ($run.Failure -notlike '*cazul-ai:review-changes*' -or -not $run.Failure.Contains((Join-Path $outsideKitRoot 'elsewhere'))) { return "unclear message: $($run.Failure)" }
        if ($run.Failure -like '*cazul-ai:implement-task*') { return "blamed the skill that was in the kit: $($run.Failure)" }
    }

    Test-Case 'a folder that only shares the kit name prefix does not count as the kit' {
        $run = Invoke-SessionCapturingOutput 'full' 'sibling'
        if (-not $run.Failure) { return 'did not fail' }
    }

    Test-Case 'without transcript the run fails, and the message says where it looked' {
        $run = Invoke-SessionCapturingOutput 'full' 'missing'
        if (-not $run.Failure) { return 'did not fail' }
        if (-not $run.SessionRan) { return 'failed before the session ran' }
        if ($run.Failure -notlike "*$transcriptsRoot*") { return "message without the transcripts root: $($run.Failure)" }
    }

    Test-Case 'with no kit skill loaded the run fails, after the session, and the message says so' {
        $run = Invoke-SessionCapturingOutput 'full' 'none'
        if (-not $run.Failure) { return 'did not fail' }
        if (-not $run.SessionRan) { return 'failed before the session ran' }
        if ($run.Failure -notlike 'Failed run*no cazul-ai skill*') { return "unclear message: $($run.Failure)" }
    }

    Test-Case 'with noSkills, a session without kit skills ends well' {
        $run = Invoke-SessionCapturingOutput 'no-skills' 'none'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 0) { return "exit code $($run.ExitCode)" }
    }

    Test-Case 'with noSkills, a kit skill read outside the kit folder still fails' {
        $run = Invoke-SessionCapturingOutput 'no-skills' 'other'
        if (-not $run.Failure) { return 'did not fail' }
        if ($run.Failure -notlike '*cazul-ai:review-changes*') { return "unclear message: $($run.Failure)" }
    }

    Test-Case 'with noSkills, without transcript the run still fails' {
        $run = Invoke-SessionCapturingOutput 'no-skills' 'missing'
        if (-not $run.Failure) { return 'did not fail' }
    }

    Test-Case 'allow reaches claude through --allowedTools together with tools, and the request stays on stdin' {
        $run = Invoke-SessionCapturingOutput 'with-allow' 'kit'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $flagIndex = [array]::IndexOf(@($run.Call.args), '--allowedTools')
        if ($flagIndex -lt 0) { return "no --allowedTools: $($run.Call.args -join ' ')" }
        $tail = @($run.Call.args[($flagIndex + 1)..($run.Call.args.Count - 1)])
        if (($tail -join '|') -ne 'Read|Bash(pytest*)|Edit') { return "rules: $($tail -join ' ')" }
        if ($run.Call.stdin.Trim() -ne $requestText) { return "stdin: «$($run.Call.stdin)»" }
    }

    Test-Case 'noSkills or allow with an invalid type stop before opening the session, with a clear message' {
        foreach ($case in @(@('no-skills-text', 'noSkills'), @('allow-text', 'allow'), @('allow-blank', 'allow'))) {
            $run = Invoke-SessionCapturingOutput $case[0] 'kit'
            if (-not $run.Failure) { return "«$($case[0])» did not fail" }
            if ($run.Failure -notlike "*«$($case[1])»*") { return "«$($case[0])»: message without the field: $($run.Failure)" }
            if ($run.SessionRan) { return "«$($case[0])» called claude" }
        }
    }

    Test-Case 'with no kit skill loaded but cut off by the limit, it only warns and the run stays incomplete' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'none' 'over'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2" }
        if ($run.Output -notlike '*no cazul-ai skill*') { return "without the warning: $($run.Output)" }
    }

    Test-Case 'a scenario that asks for Opus without -AllowOpus stops before opening the session and without creating folders' {
        $before = @(Get-ChildItem -Path $sessionsRoot).Count
        $run = Invoke-SessionCapturingOutput 'asks-opus' 'kit'
        if (-not $run.Failure) { return 'did not fail' }
        if ($run.Failure -notlike '*-AllowOpus*') { return "message does not say which switch is missing: $($run.Failure)" }
        if ($run.SessionRan) { return 'called claude' }
        if ($before -ne @(Get-ChildItem -Path $sessionsRoot).Count) { return 'created a folder' }
    }

    Test-Case 'with -AllowOpus, a scenario that asks for Opus (also by id) passes that model' {
        $run = Invoke-SessionCapturingOutput 'asks-opus-by-id' 'kit' '' @{ AllowOpus = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $modelIndex = [array]::IndexOf(@($run.Call.args), '--model')
        if ($run.Call.args[$modelIndex + 1] -ne 'claude-opus-4-5') { return "args: $($run.Call.args -join ' ')" }
    }

    Test-Case 'under the limit: reports the total counting each id once, and does not mark the run incomplete' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 0) { return "exit code $($run.ExitCode)" }
        if ($run.Output -notlike '*Tokens consumed: 30000 *') { return "without the total 30000: $($run.Output)" }
        if ($run.Output -like '*Incomplete run*') { return "marked incomplete: $($run.Output)" }
    }

    Test-Case 'cache read is shown apart and does not count toward the limit: alone it would pass the limit and the run is not cut off' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'cache'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 0) { return "exit code $($run.ExitCode): 30000 counted do not pass 50000" }
        if ($run.Output -like '*Incomplete run*') { return "marked incomplete: $($run.Output)" }
        if ($run.Output -notlike '*Tokens consumed: 30000 + 150000 cache read (limit: 50000)*') { return "without both numbers: $($run.Output)" }
    }

    Test-Case 'without a limit in the scenario or the command, 150000 applies' {
        $run = Invoke-SessionCapturingOutput 'minimal' 'kit' 'under'
        if ($run.Output -notlike '*150000*') { return "without the default limit: $($run.Output)" }
    }

    Test-Case 'passes the limit: cuts off, the run is incomplete with the total and the limit, and no process stays alive' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'over'
        if ($run.Failure) { return "failed instead of staying incomplete: $($run.Failure)" }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2" }
        if ($run.Output -notlike '*Incomplete run*') { return "does not say it is incomplete: $($run.Output)" }
        if ($run.Output -notlike '*consumed up to the cut: 70000 + 21000 cache read*') { return "without the consumed tokens (70000 + 21000): $($run.Output)" }
        if ($run.Output -notlike '*limit of 50000*') { return "without the limit (50000): $($run.Output)" }
        if (-not $run.Call.childPid) { return 'the fake did not record its grandchild process' }
        if (Test-ProcessAlive $run.Call.pid) { return "process $($run.Call.pid) is still alive" }
        if (Test-ProcessAlive $run.Call.childPid) { return "grandchild process $($run.Call.childPid) is still alive" }
    }

    Test-Case 'the command limit overrides the scenario one' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ MaxTokens = 20000 }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2 (30000 passes 20000 but not 50000)" }
        if ($run.Output -notlike '*Incomplete run*limit of 20000*') { return "message without the command limit: $($run.Output)" }
    }

    Test-Case 'after a cut the transcript is checked anyway, but a problem only warns and the run stays incomplete' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'other' 'over'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2" }
        if ($run.Output -notlike '*cazul-ai:review-changes*') { return "without the warning about the skill outside the kit: $($run.Output)" }
    }

    Test-Case 'the summary shows copy, transcript, skills, git status and git log of the copy, and the run.md row' {
        $run = Invoke-SessionCapturingOutput 'with-expected' 'kit' 'under' @{ Keep = $true } 'new.txt'
        if ($run.Failure) { return "failed: $($run.Failure)" }
        foreach ($expected in @(
                $transcriptsRoot,
                'cazul-ai:implement-task',
                '?? new.txt',
                '02-edit-readme',
                'Initial state',
                '| Scenario | Command or tool | Expected | Observed | Time | Tokens |',
                '| with-expected | pwsh -NoProfile -File scripts/run-session.ps1 -Scenario with-expected',
                '| Adds the note without touching the README | — |',
                '| 30000 + 12000 cache read |'
            )) {
            if ($run.Output -notlike "*$expected*") { return "the summary lacks «$expected»: $($run.Output)" }
        }
        if ($run.Output -notmatch '\| \d+ s \| 30000 \+ 12000 cache read \|') { return "the row lacks the time in seconds: $($run.Output)" }
    }

    Test-Case 'without -Keep deletes only the copy and its options file, and leaves folders with similar names' {
        $sameScenarioFolder = Join-Path $sessionsRoot 'with-options-other'
        New-Item -ItemType Directory -Path $sameScenarioFolder | Out-Null
        Set-Content -Path (Join-Path $sameScenarioFolder 'data.txt') -Value 'not from the copy' -Encoding utf8
        $sameScenarioSettings = Join-Path $sessionsRoot 'with-options-other.settings.json'
        Set-Content -Path $sameScenarioSettings -Value '{}' -Encoding utf8
        $env:FAKE_CLAUDE_SIBLING_SUFFIX = '-neighbor'
        try { $run = Invoke-SessionCapturingOutput 'with-options' 'kit' }
        finally { Remove-Item Env:FAKE_CLAUDE_SIBLING_SUFFIX }
        if ($run.Failure) { return "failed: $($run.Failure)" }

        $copy = [regex]::Match($run.Output, 'Copy: (.+)').Groups[1].Value.Trim()
        if (-not $copy) { return "the summary does not state the copy: $($run.Output)" }
        if (Test-Path -LiteralPath $copy) { return "the copy is still at «$copy»" }
        if (Test-Path -LiteralPath "$copy.settings.json") { return 'the copy options file is still there' }
        foreach ($neighbor in @("$copy-neighbor", $sameScenarioFolder)) {
            if (-not (Test-Path -LiteralPath (Join-Path $neighbor 'data.txt'))) { return "the neighbor folder «$neighbor» was deleted" }
        }
        if (-not (Test-Path -LiteralPath $sameScenarioSettings)) { return 'the options file of another folder was deleted' }
    }

    Test-Case 'with -Keep the copy and its options file stay, and the message states the path' {
        $run = Invoke-SessionCapturingOutput 'with-options' 'kit' '' @{ Keep = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $copy = [regex]::Match($run.Output, 'Copy: (.+)').Groups[1].Value.Trim()
        if (-not (Test-Path -LiteralPath $copy)) { return "the copy «$copy» did not stay" }
        if (-not (Test-Path -LiteralPath "$copy.settings.json")) { return 'the options file did not stay' }
        if ($run.Output -notlike "*Copy kept at «$copy»*") { return "the message does not state the path: $($run.Output)" }
    }

    Test-Case 'a run that fails after creating the copy also deletes it, and the message suggests -Keep' {
        $before = @(Get-ChildItem -Path $sessionsRoot).Name
        $run = Invoke-SessionCapturingOutput 'with-options' 'missing'
        if (-not $run.Failure) { return 'did not fail' }
        if (-not $run.SessionRan) { return 'failed before the session ran' }
        if ($run.Failure -notlike '*-Keep*') { return "the message does not suggest -Keep: $($run.Failure)" }
        $left = @(Get-ChildItem -Path $sessionsRoot).Name | Where-Object { $_ -notin $before }
        if ($left) { return "left behind: $($left -join ', ')" }
    }

    Test-Case 'a run cut off by the limit says so in the run.md row' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'over'
        if ($run.Output -notlike '*| 70000 + 21000 cache read (cut off at the limit of 50000) |*') { return "the row does not say it was cut off: $($run.Output)" }
    }

    Test-Case 'with -Keep leaves .run-session.json with scenario, session id, tokens and limit, without dirtying git status' {
        $run = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ Keep = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $copy = Get-CopyFromOutput $run.Output
        $stateFile = Join-Path $copy '.run-session.json'
        if (-not (Test-Path -LiteralPath $stateFile)) { return "«$stateFile» does not exist" }
        $state = Get-Content -Raw -Encoding utf8 $stateFile | ConvertFrom-Json
        $expectedSessionId = Get-SessionIdFromCall $run.Call '--session-id'
        if ($state.scenario -ne 'low-limit' -or $state.sessionId -ne $expectedSessionId -or $state.tokens -ne 30000 -or $state.cacheReadTokens -ne 12000 -or $state.tokenLimit -ne 50000) {
            return "saved state: $($state | ConvertTo-Json -Compress)"
        }
        $status = Get-GitOutput $copy @('status', '--porcelain')
        if ($status) { return "the state file dirtied the copy: $status" }
    }

    # Continuing a session that asked: the answer goes in a file and the run kept with -Keep is continued by its copy path.
    $answerFile = Join-Path $workRoot 'answer.txt'
    $answerText = "Yes, use option B.`nThanks."
    Set-Content -Path $answerFile -Value $answerText -Encoding utf8 -NoNewline

    function Get-ResumeRefusal([string] $copy, [string] $requestFile, [string] $expectedMessage) {
        $run = Invoke-ResumeCapturing $copy $requestFile
        if (-not $run.Failure) { return 'did not fail' }
        if ($run.Failure -notlike $expectedMessage) { return "unclear message: $($run.Failure)" }
        if ($run.SessionRan) { return 'called claude' }
        if (-not (Test-Path -LiteralPath $copy)) { return "«$copy» was deleted" }
    }

    Test-Case '-Resume continues the saved session: --resume with its id (not --session-id), in the same copy, with the request from the file and no new copy' {
        $first = Invoke-SessionCapturingOutput 'with-options' 'kit' 'under' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $savedId = Get-SessionIdFromCall $first.Call '--session-id'
        if ($first.Output -notlike "*-Resume '$copy' -Request*") { return "does not say how to continue the run: $($first.Output)" }
        $foldersBefore = @(Get-ChildItem -Path $sessionsRoot).Name -join '|'
        $commitsBefore = Get-GitOutput $copy @('log', '--format=%H')

        $run = Invoke-ResumeCapturing $copy $answerFile '' @{ Keep = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.Call.args -contains '--session-id') { return "passed --session-id: $($run.Call.args -join ' ')" }
        if ((Get-SessionIdFromCall $run.Call '--resume') -ne $savedId) { return "--resume without the saved id: $($run.Call.args -join ' ')" }
        if ((Get-SessionIdFromCall $run.Call '--settings') -ne "$copy.settings.json") { return "did not reuse the options file: $($run.Call.args -join ' ')" }
        if ($run.Call.cwd -ne $copy) { return "cwd «$($run.Call.cwd)» differs from the copy «$copy»" }
        if ($run.Call.stdin -ne $answerText) { return "stdin: «$($run.Call.stdin)»" }
        if ($foldersBefore -ne (@(Get-ChildItem -Path $sessionsRoot).Name -join '|')) { return 'created or deleted folders in the sessions root' }
        if ($commitsBefore -ne (Get-GitOutput $copy @('log', '--format=%H'))) { return 'touched the copy Git' }
    }

    Test-Case 'the limit is counted over the summed tokens: accumulated plus this leg passes the limit, cuts off and the row has the total' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $run = Invoke-ResumeCapturing $copy $answerFile 'under' @{ Keep = $true }
        if ($run.Failure) { return "failed instead of staying incomplete: $($run.Failure)" }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2 (30000 + 30000 passes 50000)" }
        if ($run.Output -notlike '*consumed up to the cut: 60000 + 24000 cache read (this leg: 30000 + 12000 cache read)*') { return "without the summed total: $($run.Output)" }
        if ($run.Output -notlike '*| 60000 + 24000 cache read (this leg: 30000 + 12000 cache read) (cut off at the limit of 50000) |*') { return "the row lacks the summed total: $($run.Output)" }
        if ($run.Output -notlike '*-Resume*') { return "the row lacks the run command: $($run.Output)" }
    }

    Test-Case 'at the end updates .run-session.json with the summed total; -MaxTokens overrides the saved limit and the id stays the same' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $savedId = Get-SessionIdFromCall $first.Call '--session-id'
        $run = Invoke-ResumeCapturing $copy $answerFile 'under' @{ Keep = $true; MaxTokens = 100000 }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 0) { return "exit code $($run.ExitCode): with -MaxTokens 100000 it should not cut off" }
        $state = Get-Content -Raw -Encoding utf8 (Join-Path $copy '.run-session.json') | ConvertFrom-Json
        if ($state.tokens -ne 60000 -or $state.cacheReadTokens -ne 24000 -or $state.tokenLimit -ne 100000 -or $state.sessionId -ne $savedId) { return "saved state: $($state | ConvertTo-Json -Compress)" }
        if (Get-GitOutput $copy @('status', '--porcelain')) { return 'the state file dirtied the copy' }
    }

    Test-Case '-Resume adds to the limit only the accumulated counted tokens: with a lot of accumulated cache read it neither stops nor cuts off' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'cache' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $run = Invoke-ResumeCapturing $copy $answerFile 'under' @{ Keep = $true; MaxTokens = 70000 }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.ExitCode -ne 0) { return "exit code $($run.ExitCode): 30000 + 30000 do not pass 70000" }
        if ($run.Output -notlike '*Tokens consumed: 60000 + 162000 cache read (this leg: 30000 + 12000 cache read)*') { return "without the summed total: $($run.Output)" }
    }

    Test-Case '-Resume tolerates an old .run-session.json without accumulated cache read' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $stateFile = Join-Path $copy '.run-session.json'
        $oldState = Get-Content -Raw -Encoding utf8 $stateFile | ConvertFrom-Json
        $oldState.PSObject.Properties.Remove('cacheReadTokens')
        $oldState | ConvertTo-Json | Set-Content -LiteralPath $stateFile -Encoding utf8
        $run = Invoke-ResumeCapturing $copy $answerFile 'under' @{ Keep = $true; MaxTokens = 100000 }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if ($run.Output -notlike '*Tokens consumed: 60000 + 12000 cache read (this leg: 30000 + 12000 cache read)*') { return "without the summed total: $($run.Output)" }
    }

    Test-Case 'if the accumulated tokens already pass the limit, -Resume stops before opening claude, says how much and what to raise, and keeps the copy' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'over' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        if ($first.Output -notlike '*-Resume*-MaxTokens*') { return "the cut-off run does not suggest raising -MaxTokens to continue it: $($first.Output)" }
        $stateBefore = Get-Content -Raw -Encoding utf8 (Join-Path $copy '.run-session.json')

        $problem = Get-ResumeRefusal $copy $answerFile '*70000*50000*-MaxTokens*'
        if ($problem) { return $problem }
        if ($stateBefore -ne (Get-Content -Raw -Encoding utf8 (Join-Path $copy '.run-session.json'))) { return 'the saved state changed' }
        if (-not (Test-Path -LiteralPath "$copy/.git")) { return 'the copy lost its Git' }
    }

    Test-Case 'if --resume returns another id in the init event, it uses that one for the transcript and saves it' {
        $first = Invoke-SessionCapturingOutput 'with-options' 'kit' '' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $newId = [guid]::NewGuid().ToString()
        $env:FAKE_CLAUDE_INIT_SESSION_ID = $newId
        try { $run = Invoke-ResumeCapturing $copy $answerFile '' @{ Keep = $true } }
        finally { Remove-Item Env:FAKE_CLAUDE_INIT_SESSION_ID }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $state = Get-Content -Raw -Encoding utf8 (Join-Path $copy '.run-session.json') | ConvertFrom-Json
        if ($state.sessionId -ne $newId) { return "saved «$($state.sessionId)», expected «$newId»" }
        if ($run.Output -notlike "*$newId.jsonl*") { return "the summary does not point to the new id transcript: $($run.Output)" }
    }

    Test-Case '-Resume with a copy outside the sessions root stops before opening claude and deletes nothing' {
        $outside = Join-Path $workRoot 'outside'
        New-Item -ItemType Directory -Path $outside | Out-Null
        Set-Content -Path (Join-Path $outside '.run-session.json') -Value '{ "scenario": "full", "sessionId": "x", "tokens": 1 }' -Encoding utf8
        return Get-ResumeRefusal $outside $answerFile '*is not inside*'
    }

    Test-Case '-Resume with a copy without .run-session.json stops before opening claude and deletes nothing' {
        $withoutState = Join-Path $sessionsRoot 'no-state'
        New-Item -ItemType Directory -Path $withoutState | Out-Null
        return Get-ResumeRefusal $withoutState $answerFile '*.run-session.json*'
    }

    Test-Case '-Resume with a missing request file stops before opening claude and keeps the copy' {
        $first = Invoke-SessionCapturingOutput 'with-options' 'kit' '' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        return Get-ResumeRefusal $copy (Join-Path $workRoot 'missing.txt') '*request file*'
    }

    Test-Case '-Request without -Resume and -Resume with -Scenario are usage errors, without opening claude' {
        $withoutResume = Invoke-RunnerCapturing @{ Scenario = 'full'; Request = $answerFile } 'kit' '' ''
        if (-not $withoutResume.Failure -or $withoutResume.Failure -notlike '*-Resume*' -or $withoutResume.SessionRan) { return "-Request without -Resume: $($withoutResume.Failure)" }
        $withScenario = Invoke-RunnerCapturing @{ Resume = $sessionsRoot; Scenario = 'full'; Request = $answerFile } 'kit' '' ''
        if (-not $withScenario.Failure -or $withScenario.Failure -notlike '*-Scenario*' -or $withScenario.SessionRan) { return "-Resume with -Scenario: $($withScenario.Failure)" }
    }

    Test-Case 'without -Keep the continued copy is deleted with its options file, and a neighbor with a similar name stays' {
        $first = Invoke-SessionCapturingOutput 'with-options' 'kit' '' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $neighbor = "$copy-neighbor"
        New-Item -ItemType Directory -Path $neighbor | Out-Null
        Set-Content -Path (Join-Path $neighbor 'data.txt') -Value 'not from the copy' -Encoding utf8
        $run = Invoke-ResumeCapturing $copy $answerFile
        if ($run.Failure) { return "failed: $($run.Failure)" }
        if (Test-Path -LiteralPath $copy) { return "the copy is still at «$copy»" }
        if (Test-Path -LiteralPath "$copy.settings.json") { return 'the options file is still there' }
        if (-not (Test-Path -LiteralPath (Join-Path $neighbor 'data.txt'))) { return 'the neighbor folder was deleted' }
    }

    Test-Case 'without -Keep, a continued leg that fails keeps the copy and its options file, and the message says where it is' {
        $first = Invoke-SessionCapturingOutput 'with-options' 'kit' '' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        # 'none': the continued leg rewrites the transcript without any kit skill and the run fails after the session.
        $run = Invoke-RunnerCapturing @{ Resume = $copy; Request = $answerFile } 'none' '' ''
        if (-not $run.Failure) { return 'did not fail' }
        if (-not $run.SessionRan) { return 'failed before the session ran' }
        if ($run.Failure -notlike "*«$copy»*") { return "the message does not say where the copy is: $($run.Failure)" }
        if (-not (Test-Path -LiteralPath $copy)) { return "the copy «$copy» was deleted" }
        if (-not (Test-Path -LiteralPath "$copy.settings.json")) { return 'the options file was deleted' }
        if (-not (Test-Path -LiteralPath (Join-Path $copy '.run-session.json'))) { return 'the saved state was deleted' }
    }

    Test-Case 'without -Keep, a continued leg cut off by the limit keeps the copy and says where it is' {
        $first = Invoke-SessionCapturingOutput 'low-limit' 'kit' 'under' @{ Keep = $true }
        $copy = Get-CopyFromOutput $first.Output
        $run = Invoke-ResumeCapturing $copy $answerFile 'under'
        if ($run.Failure) { return "failed instead of staying incomplete: $($run.Failure)" }
        if ($run.ExitCode -ne 2) { return "exit code $($run.ExitCode), expected 2" }
        if ($run.Output -notlike "*Copy kept at «$copy»*") { return "does not say where the copy is: $($run.Output)" }
        if ($run.Output -notlike "*-Resume '$copy'*") { return "does not show how to continue it: $($run.Output)" }
        if (-not (Test-Path -LiteralPath $copy)) { return "the copy «$copy» was deleted" }
        if (-not (Test-Path -LiteralPath (Join-Path $copy '.run-session.json'))) { return 'the saved state was deleted' }
    }

    Test-Case 'a missing scenario fails without creating folders' {
        $before = @(Get-ChildItem -Path $sessionsRoot).Count
        $failed = $false
        try { & $runner -Scenario 'missing' -ScenariosRoot $scenariosRoot -SessionsRoot $sessionsRoot -ClaudePath $fakeClaude *>&1 | Out-Null }
        catch { $failed = $true }
        if (-not $failed) { return 'did not fail' }
        $after = @(Get-ChildItem -Path $sessionsRoot).Count
        if ($before -ne $after) { return 'created a folder' }
    }

    Test-Case 'with base: the _base files are copied, the scenario overrides the base and the tree stays clean' {
        $run = Invoke-SessionCapturingOutput 'with-base' 'kit' '' @{ Keep = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $copy = Get-CopyFromOutput $run.Output
        if (-not (Test-Path -LiteralPath (Join-Path $copy '.claude/settings.json'))) { return 'the base file inside a subfolder is missing' }
        $common = (Get-Content -Raw -Encoding utf8 (Join-Path $copy 'common.txt')).Trim()
        if ($common -ne 'from the scenario') { return "common.txt ended up «$common»: the scenario did not override the base" }
        $readme = (Get-Content -Raw -Encoding utf8 (Join-Path $copy 'README.md')).Trim()
        if ($readme -ne 'Toy repo edited') { return "README.md ended up «$readme»" }
        if (Test-Path (Join-Path $copy '_base')) { return 'the copy should not have «_base»' }
        if (Get-GitOutput $copy @('status', '--porcelain')) { return 'dirty tree' }
        $firstCommitFiles = (Get-GitOutput $copy @('show', '--name-only', '--format=', 'HEAD~2')) -split '\r?\n'
        if ($firstCommitFiles -notcontains '.claude/settings.json') { return "the base did not go into «Initial state»: $($firstCommitFiles -join ', ')" }
    }

    Test-Case 'without base in the scenario _base is not copied, even if the folder exists' {
        if (Test-Path (Join-Path $first.Path 'common.txt')) { return 'common.txt from the base showed up in a scenario without base' }
        if (Test-Path (Join-Path $first.Path '.claude')) { return '.claude from the base showed up in a scenario without base' }
    }

    Test-Case 'base with an invalid type stops before opening the session, with a clear message' {
        $run = Invoke-SessionCapturingOutput 'base-text' 'kit'
        if (-not $run.Failure -or $run.Failure -notlike '*«base»*') { return "message: $($run.Failure)" }
        if ($run.SessionRan) { return 'called claude' }
    }

    Test-Case '{{kit-version}} in .cazul/project.md is replaced with the plugin.json version' {
        $run = Invoke-SessionCapturingOutput 'with-version' 'kit' '' @{ Keep = $true }
        if ($run.Failure) { return "failed: $($run.Failure)" }
        $copy = Get-CopyFromOutput $run.Output
        $version = (Get-Content -Raw -Encoding utf8 (Join-Path $kitRoot 'plugins/core/.claude-plugin/plugin.json') | ConvertFrom-Json).version
        $line = (Get-Content -Encoding utf8 (Join-Path $copy '.cazul/project.md'))[0]
        if ($line -ne "- **Kit:** cazul-ai $version") { return "line: «$line»" }
    }

    # Real scenarios with .cazul/: the start hook must not ask for anything.
    $shell = (Get-Command sh -ErrorAction SilentlyContinue)?.Source
    if (-not $shell) { $shell = Join-Path $env:ProgramFiles 'Git/usr/bin/sh.exe' }

    # The hook check counts the version and autocompact warnings: proven here on folders that do trigger them.
    Test-Case 'the hook check detects a version warning and an autocompact request' {
        $stale = Join-Path $workRoot 'stale-version'
        New-Item -ItemType Directory -Path "$stale/.cazul", "$stale/.claude" | Out-Null
        Set-Content -Path "$stale/.cazul/project.md" -Value '- **Kit:** cazul-ai 0.0.0' -Encoding utf8
        Set-Content -Path "$stale/.claude/settings.local.json" -Value '{ "autoCompactWindow": 270000 }' -Encoding utf8
        $versionWarnings = Get-HookWarnings $stale
        if (@($versionWarnings | Where-Object { $_ -like '*records kit version 0.0.0*' }).Count -ne 1) { return "version warning not detected: $($versionWarnings -join ' / ')" }

        $noSettings = Join-Path $workRoot 'no-autocompact'
        New-Item -ItemType Directory -Path $noSettings | Out-Null
        $autocompactWarnings = Get-HookWarnings $noSettings
        if (@($autocompactWarnings | Where-Object { $_ -like '*autoCompactWindow: 270000*' }).Count -ne 1) { return "autocompact request not detected: $($autocompactWarnings -join ' / ')" }
    }

    # Any other hook line counts too: a project.md without Language and a state.md over its cap are warnings.
    Test-Case 'the hook check counts a missing language and an oversized state.md, and nothing on a project in order' {
        $version = (Get-Content -Raw -Encoding utf8 (Join-Path $kitRoot 'plugins/core/.claude-plugin/plugin.json') | ConvertFrom-Json).version
        $inOrder = Join-Path $workRoot 'hook-in-order'
        New-Item -ItemType Directory -Path "$inOrder/.cazul", "$inOrder/.claude" | Out-Null
        Set-Content -Path "$inOrder/.cazul/project.md" -Value "- **Kit:** cazul-ai $version`n- **Language:** en" -Encoding utf8
        Set-Content -Path "$inOrder/.claude/settings.local.json" -Value '{ "autoCompactWindow": 270000 }' -Encoding utf8
        $inOrderWarnings = Get-HookWarnings $inOrder
        if ($inOrderWarnings.Count -ne 0) { return "a project in order got warnings: $($inOrderWarnings -join ' / ')" }

        $noLanguage = Join-Path $workRoot 'hook-no-language'
        Copy-Item -Recurse -Path $inOrder -Destination $noLanguage
        Set-Content -Path "$noLanguage/.cazul/project.md" -Value "- **Kit:** cazul-ai $version" -Encoding utf8
        $languageWarnings = Get-HookWarnings $noLanguage
        if (@($languageWarnings | Where-Object { $_ -like '*declares no language*' }).Count -ne 1) { return "missing language not counted: $($languageWarnings -join ' / ')" }

        $largeState = Join-Path $workRoot 'hook-large-state'
        Copy-Item -Recurse -Path $inOrder -Destination $largeState
        Set-Content -Path "$largeState/.cazul/state.md" -Value ('x' * 7000) -Encoding utf8
        $sizeWarnings = Get-HookWarnings $largeState
        if (@($sizeWarnings | Where-Object { $_ -like '*state.md* KB (cap*' }).Count -ne 1) { return "oversized state.md not counted: $($sizeWarnings -join ' / ')" }
    }

    $realScenarios = Join-Path $kitRoot 'tests/sessions'
    $hookScenarios = Get-ChildItem -Path $realScenarios -Directory |
        Where-Object { (Test-Path (Join-Path $_.FullName 'initial/.cazul/project.md')) }
    Test-Case 'there are real scenarios with .cazul/ to test the hook' {
        if (@($hookScenarios).Count -lt 6) { return "only $(@($hookScenarios).Count)" }
    }
    $behindScenario = 'sync-setup'
    foreach ($realScenario in $hookScenarios) {
        $hookExpectation = if ($realScenario.Name -eq $behindScenario) { 'prints only the kit version warning' } else { 'prints no warning' }
        Test-Case "real scenario «$($realScenario.Name)»: the start hook $hookExpectation" {
            Set-FakeClaudeEnvironment 'kit'
            $output = & $runner -Scenario $realScenario.Name -ScenariosRoot $realScenarios -SessionsRoot $sessionsRoot -ClaudePath $fakeClaude -TranscriptsRoot $transcriptsRoot -Keep *>&1 | Out-String
            $copy = ($output -split '\r?\n')[0].Trim()
            if (-not (Test-Path -LiteralPath (Join-Path $copy '.cazul/project.md'))) { return "no copy with .cazul: «$copy»" }
            $warnings = Get-HookWarnings $copy
            if ($realScenario.Name -eq $behindScenario) {
                # sync-setup starts behind on purpose: the hook must warn about the kit version, and only that.
                if (@($warnings | Where-Object { $_ -like '*records kit version 0.9.0*' }).Count -ne 1 -or $warnings.Count -ne 1) { return "expected only the kit version warning: $($warnings -join ' / ')" }
            }
            elseif ($warnings.Count -gt 0) { return "the hook said: $($warnings -join ' / ')" }
        }
    }
}
finally {
    Remove-Item -Recurse -Force -LiteralPath $workRoot
    Remove-Item Env:FAKE_CLAUDE_LOG -ErrorAction SilentlyContinue
    Remove-Item Env:FAKE_CLAUDE_STREAM_MODE -ErrorAction SilentlyContinue
    Remove-Item Env:FAKE_CLAUDE_CREATE_FILE -ErrorAction SilentlyContinue
    Remove-Item Env:FAKE_CLAUDE_SIBLING_SUFFIX -ErrorAction SilentlyContinue
    Remove-Item Env:FAKE_CLAUDE_INIT_SESSION_ID -ErrorAction SilentlyContinue
}

if ($failures -gt 0) {
    Write-Host "$failures case(s) failed." -ForegroundColor Red
    exit 1
}
Write-Host 'OK: all run-session cases.'
