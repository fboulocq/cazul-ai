<#
.SYNOPSIS
    Tests check-skills.ps1: breaks a copy of the kit one problem at a time and checks that it detects it.

.EXAMPLE
    pwsh -NoProfile -File scripts/test-check-skills.ps1
#>
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$root = Split-Path -Parent $PSScriptRoot
$checker = Join-Path $PSScriptRoot 'check-skills.ps1'
$failures = 0

# Copying the kit is the most expensive part of each scenario: it is copied once and, after each one,
# only the files that differ from the real kit (by size and modification time) are restored.
# The copy goes in the user's local data folder and not in Temp: on Windows, reading and writing in Temp
# (antivirus, cleanup) can be 5 to 10 times slower.
$localData = [Environment]::GetFolderPath('LocalApplicationData')
$workKit = Join-Path $localData "cazul-ai-tests/check-skills-$([guid]::NewGuid().ToString('N'))"
New-Item -ItemType Directory -Path $workKit | Out-Null
Get-ChildItem -Path $root -Force |
    Where-Object { $_.Name -ne '.git' } |
    Copy-Item -Destination $workKit -Recurse

function Get-KitFiles([string] $kit) {
    $files = @{}
    foreach ($file in Get-ChildItem -Path $kit -Recurse -File -Force) {
        $relative = [System.IO.Path]::GetRelativePath($kit, $file.FullName)
        if ($relative -notmatch '^\.git([\\/]|$)') { $files[$relative] = $file }
    }
    return $files
}

function Restore-Kit {
    $original = Get-KitFiles $root
    $current = Get-KitFiles $workKit
    foreach ($relative in $current.Keys | Where-Object { -not $original.ContainsKey($_) }) {
        Remove-Item -LiteralPath $current[$relative].FullName -Force
    }
    $addedFolders = Get-ChildItem -Path $workKit -Recurse -Directory -Force |
        Where-Object { -not (Test-Path -LiteralPath (Join-Path $root ([System.IO.Path]::GetRelativePath($workKit, $_.FullName)))) }
    foreach ($folder in $addedFolders | Sort-Object { $_.FullName.Length } -Descending) {
        Remove-Item -LiteralPath $folder.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
    foreach ($relative in $original.Keys) {
        $source = $original[$relative]
        $copy = $current[$relative]
        $changed = $null -eq $copy -or $copy.Length -ne $source.Length -or $copy.LastWriteTimeUtc -ne $source.LastWriteTimeUtc
        if ($changed) {
            $destination = Join-Path $workKit $relative
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
            Copy-Item -LiteralPath $source.FullName -Destination $destination -Force
        }
    }
}

# Runs the validator in this same process: `exit` inside a script called with & only ends that script
# and leaves the code in $LASTEXITCODE. It is reset first because the problem-free path does not call exit.
function Invoke-Checker([string] $kit) {
    $global:LASTEXITCODE = 0
    try { $text = & $checker -Root $kit -SkipPluginValidate *>&1 | Out-String }
    catch { $text = $_ | Out-String; $global:LASTEXITCODE = 1 }
    return [pscustomobject]@{ Output = $text; ExitCode = $global:LASTEXITCODE }
}

function Test-Scenario([string] $name, [scriptblock] $break, [string] $expected) {
    try {
        & $break $workKit
        $result = Invoke-Checker $workKit
        $output = $result.Output
        $detected = $result.ExitCode -ne 0 -and $output.Contains($expected)
        if ($expected -eq '' ) { $detected = $result.ExitCode -eq 0 }
        if ($detected) { Write-Host "OK: $name" }
        else {
            Write-Host "FAIL: $name (expected «$expected»)`n$output" -ForegroundColor Red
            $script:failures++
        }
    }
    finally {
        Restore-Kit
    }
}

function Set-Text([string] $path, [string] $from, [string] $to) {
    $text = Get-Content -Raw -Encoding utf8 $path
    Set-Content -Path $path -Value $text.Replace($from, $to) -Encoding utf8 -NoNewline
}

Test-Scenario 'current kit without problems' { param($k) } ''

Test-Scenario 'name differs from the folder' {
    param($k)
    Set-Text "$k/plugins/core/skills/close-task/SKILL.md" 'name: close-task' 'name: close-tasks'
} 'differs from the folder'

Test-Scenario 'description in quotes' {
    param($k)
    Set-Text "$k/plugins/core/skills/close-task/SKILL.md" 'description: Close' 'description: "Close'
} 'description with double quotes'

Test-Scenario 'description in single quotes' {
    param($k)
    Set-Text "$k/plugins/core/skills/close-task/SKILL.md" 'description: Close' "description: 'Close"
} 'close-task/SKILL.md: description in single quotes'

Test-Scenario 'description with double quotes in the middle' {
    param($k)
    Set-Text "$k/plugins/core/skills/close-task/SKILL.md" 'Close a stage' 'Close "a" stage'
} 'close-task/SKILL.md: description with double quotes'

Test-Scenario 'description with a colon' {
    param($k)
    Set-Text "$k/plugins/core/skills/close-task/SKILL.md" 'description: Close a stage' 'description: Close: a stage'
} 'breaks the YAML'

Test-Scenario 'description without Use when' {
    param($k)
    Set-Text "$k/plugins/automation/skills/write-skill/SKILL.md" 'Use when' 'Good for when'
} 'without «Use when»'

Test-Scenario 'description with Usar cuando' {
    param($k)
    Set-Text "$k/plugins/automation/skills/write-skill/SKILL.md" 'Use when' 'Usar cuando'
} 'without «Use when»'

Test-Scenario 'description over 200 characters' {
    param($k)
    Set-Text "$k/plugins/automation/skills/write-skill/SKILL.md" 'Create a skill' ('Create a skill' + (' and very long' * 20))
} 'maximum 200'

Test-Scenario 'name repeated in another category' {
    param($k)
    Copy-Item -Recurse "$k/plugins/core/skills/close-task" "$k/plugins/automation/skills/close-task"
} 'repeated'

Test-Scenario 'file outside assets' {
    param($k)
    Set-Content -Path "$k/plugins/core/skills/close-task/notes.md" -Value 'x'
} 'out of place'

Test-Scenario 'agents folder in a skill' {
    param($k)
    New-Item -ItemType Directory -Path "$k/plugins/core/skills/close-task/agents" | Out-Null
    Set-Content -Path "$k/plugins/core/skills/close-task/agents/reviewer.md" -Value 'x'
} 'close-task/agents: out of place'

Test-Scenario 'broken link' {
    param($k)
    Set-Text "$k/plugins/automation/skills/write-skill/SKILL.md" '(assets/skill-template.md)' '(assets/missing.md)'
} 'broken link'

Test-Scenario 'link to another skill' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/close-task/SKILL.md" -Value '[x](../scope-change/SKILL.md)'
} 'another skill'

Test-Scenario 'core skill naming a domain skill' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/close-task/SKILL.md" -Value 'Purge old rows (skill `archive-and-purge`).' -Encoding utf8
} 'core names the skill «archive-and-purge»'

Test-Scenario 'domain plugin.json missing a skill' {
    param($k)
    New-Item -ItemType Directory -Force "$k/plugins/data/.claude-plugin" | Out-Null
    Set-Content -Path "$k/plugins/data/.claude-plugin/plugin.json" -Value '{"name":"x","skills":[]}' -Encoding utf8
} 'archive-and-purge'

Test-Scenario 'marketplace source that does not exist' {
    param($k)
    Set-Text "$k/.claude-plugin/marketplace.json" './plugins/core' './plugins/nope'
} 'does not exist'

Test-Scenario 'new skill not registered in plugin.json' {
    param($k)
    Copy-Item -Recurse "$k/plugins/core/skills/close-task" "$k/plugins/core/skills/close-other"
    Set-Text "$k/plugins/core/skills/close-other/SKILL.md" 'name: close-task' 'name: close-other'
} 'missing skill ./plugins/core/skills/close-other'

Test-Scenario 'deleted skill still in plugin.json' {
    param($k)
    Remove-Item -Recurse "$k/plugins/core/skills/close-task"
} 'which does not exist'

Test-Scenario 'old term' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/close-task/SKILL.md" -Value 'See the TL;DR.'
} 'old term'

Test-Scenario 'a skill named shape-change is an old term' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/close-task/SKILL.md" -Value 'See skill shape-change.'
} 'old term «shape-change»'

Test-Scenario 'an old plan may name an old term' {
    param($k)
    New-Item -ItemType Directory -Force -Path "$k/docs/plans/2026-01-01-old" | Out-Null
    Set-Content -Path "$k/docs/plans/2026-01-01-old/plan.md" -Value 'Uses shape-change.'
} ''

Test-Scenario 'an old analysis may name an old term' {
    param($k)
    New-Item -ItemType Directory -Force -Path "$k/docs/analysis" | Out-Null
    Set-Content -Path "$k/docs/analysis/old.md" -Value 'Uses shape-change.'
} ''

Test-Scenario 'an old audit may name an old term' {
    param($k)
    New-Item -ItemType Directory -Force -Path "$k/docs/audits" | Out-Null
    Set-Content -Path "$k/docs/audits/2026-01-01-security-old.md" -Value 'Uses shape-change.'
} ''

Test-Scenario 'the project memory may name an old term' {
    param($k)
    New-Item -ItemType Directory -Force -Path "$k/.cazul" | Out-Null
    Add-Content -Path "$k/.cazul/state.md" -Value 'Uses shape-change.'
} ''

Test-Scenario 'model named in a skill' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/close-task/SKILL.md" -Value 'Implement with Sonnet.'
} 'names the model «Sonnet»'

Test-Scenario 'model named in an asset' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/coordinator/assets/project-template.md" -Value 'Reviewed by gpt-6.1-sol.'
} 'names the model «gpt-6'

Test-Scenario 'model named in a role agent' {
    param($k)
    Add-Content -Path "$k/plugins/core/agents/implementer.md" -Value 'Implement as Haiku.'
} 'plugins/core/agents/implementer.md: names the model «Haiku»'

Test-Scenario 'the README may name models' {
    param($k)
    Add-Content -Path "$k/README.md" -Value 'Example: Sonnet implements.'
} ''

Test-Scenario 'the agent-routing template may name models' {
    param($k)
    Set-Text "$k/plugins/core/skills/delegate-work/assets/agent-routing-template.json" '"model": "sonnet"' '"model": "claude-sonnet-4-5"'
} ''

Test-Scenario 'agent-routing template that is not JSON' {
    param($k)
    Add-Content -Path "$k/plugins/core/skills/delegate-work/assets/agent-routing-template.json" -Value '## How it is invoked'
} 'agent-routing-template.json: is not valid JSON'

Test-Scenario 'agent-routing template without criteria' {
    param($k)
    Set-Text "$k/plugins/core/skills/delegate-work/assets/agent-routing-template.json" '"criteria"' '"criterios"'
} 'agent-routing-template.json: missing key criteria'

Test-Scenario 'agent-routing row without model' {
    param($k)
    Set-Text "$k/plugins/core/skills/delegate-work/assets/agent-routing-template.json" '"model": "opus"' '"modelo": "opus"'
} 'agent-routing-template.json: claude-code[1]: missing model'

Test-Scenario 'docs/skills.md missing' {
    param($k)
    Remove-Item "$k/docs/skills.md"
} 'docs/skills.md: does not exist'

Test-Scenario 'skill without a row in docs/skills.md' {
    param($k)
    $path = "$k/docs/skills.md"
    $lines = Get-Content -Encoding utf8 $path | Where-Object { -not $_.StartsWith('| `close-task` |') }
    Set-Content -Path $path -Value $lines -Encoding utf8
} 'missing the row of skill «close-task»'

Test-Scenario 'skill with two rows in docs/skills.md' {
    param($k)
    Add-Content -Path "$k/docs/skills.md" -Value '| `close-task` | Again | both |'
} 'skill «close-task» has 2 rows'

Test-Scenario 'row of a skill that does not exist in docs/skills.md' {
    param($k)
    Add-Content -Path "$k/docs/skills.md" -Value '| `ghost-skill` | Does not exist | both |'
} 'row for «ghost-skill»'

Test-Scenario 'arrow without backing in docs/skills.md' {
    param($k)
    Set-Text "$k/docs/skills.md" '    RE --> WS[write-skill]' ('    RE --> WS[write-skill]' + "`n" + '    RQ --> WS')
} 'the arrow research-question --> write-skill has no backing'

Test-Scenario 'arrow backed only by the other end' {
    param($k)
    # close-task names review-changes, but review-changes does not name close-task
    Set-Text "$k/docs/skills.md" '    RE --> WS[write-skill]' ('    RE --> WS[write-skill]' + "`n" + '    CT --> RC')
} ''

Test-Scenario 'chained arrow: each pair is checked' {
    param($k)
    Set-Text "$k/docs/skills.md" '    RE --> WS[write-skill]' ('    RE --> WS[write-skill]' + "`n" + '    CT --> RE -->|label| RQ')
} 'the arrow retrospective --> research-question has no backing'

Test-Scenario 'a node that is not a skill is ignored' {
    param($k)
    Set-Text "$k/docs/skills.md" '    RE --> WS[write-skill]' ('    RE --> WS[write-skill]' + "`n" + '    PA[approved plan] --> RQ')
} ''

Remove-Item -Recurse -Force $workKit

if ($failures -gt 0) {
    Write-Host "$failures scenario(s) failed." -ForegroundColor Red
    exit 1
}
Write-Host 'OK: all scenarios; the kit validator does not modify the kit.'
