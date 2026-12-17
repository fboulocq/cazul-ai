#requires -Version 5.1
<#
.SYNOPSIS
Tests check_plan.ps1 with synthetic plans in Temp and cleans up afterwards.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$checker = Join-Path $PSScriptRoot 'check_plan.ps1'
$tempBase = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$fixtureRoot = Join-Path $tempBase ('plan-check-' + [guid]::NewGuid().ToString('N'))
$utf8 = New-Object Text.UTF8Encoding($false)
$passed = 0
$base = @'
# Fixture

## Status

- **Status:** Ready for approval
- **Type:** CHANGE
- **Risk:** Low
- **Created:** 2026-10-23
- **Approved:** —
- **Closed:** —
- **Updated:** 2026-10-23
- **Log:** [log.md](log.md)

## Problem

A synthetic change to exercise the checker.

<details>
<summary>Detail</summary>

Collapsed text.

</details>

## Acceptance criteria

- [ ] **AC01 — First**
  - **When:** something happens
  - **The system must:** respond with something observable

- [x] **AC02 — Second**
  - **If:** something fails
  - **The system must:** respond 400
  - **Evidence:** `Tests.Fails` · commit `abc1234`

## Stages

- [ ] **S01 — Only**
  - **Covers:** AC01, AC02
'@
$base = $base -replace "`r`n", "`n"

# Valid summary with the fixed titles, and the unfilled template.
$summary = "# Summary — Fixture`n`n- **Plan:** [plan.md](plan.md)`n`n## What was done`n`nSomething was done.`n`n"
foreach ($title in @('Decisions', 'Discarded', 'Contract changes', 'Surprises and lessons', 'Accepted limits', 'Left for other work', 'How it went')) {
    $summary += "## $title`n`nNone.`n`n"
}
$template = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'summary.md'), [Text.Encoding]::UTF8)

# Adds criteria AC03..AC<Count> without evidence and leaves stage S01 covering the given list.
function Add-Criteria([string] $Plan, [int] $Count, [string] $Covers) {
    $extra = ''
    foreach ($i in 3..$Count) {
        $id = 'AC{0:D2}' -f $i
        $extra += "- [ ] **$id — Extra**`n  - **When:** something happens`n  - **The system must:** respond with something observable`n`n"
    }
    return $Plan.Replace('## Stages', $extra + '## Stages').Replace('**Covers:** AC01, AC02', "**Covers:** $Covers")
}

# Declares the Mode field in Status.
function Set-Mode([string] $Plan, [string] $Mode) {
    return $Plan.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Mode:** $Mode")
}

# Declares Mode and adds tasks T01 (done, with Implemented) and T02 (pending) to stage S01.
function Add-Tasks([string] $Plan) {
    $tasks = "`n  - [x] **T01 — First**`n    - **Covers:** AC01`n    - **Estimate:** 40-60k · a.ps1`n    - **Implemented:** Claude · model-a · medium · ``abc1234```n  - [ ] **T02 — Second**`n    - **Covers:** AC02`n    - **Estimate:** 40-60k · b.ps1`n"
    return (Set-Mode $Plan 'Staged').Replace('  - **Covers:** AC01, AC02', '  - **Covers:** AC01, AC02' + $tasks)
}

# Task file in the fixture's tasks/ folder (template task.md); Implemented is the content of that section.
function New-TaskFile([string] $Id, [string] $Covers, [string] $Implemented = '—') {
    return "# $Id — Result`n`n- **Plan:** [plan.md](../plan.md) · S01`n- **Covers:** $Covers`n- **Blocked by:** —`n- **Estimate:** 40-60k · a.ps1`n- **Skills to load:** write-skill`n`n## Assignment`n`nDo it.`n`n## Implemented`n`n$Implemented`n`n## Notes`n`n—`n"
}
$taskFiles = @{ 'tasks/T01-first.md' = (New-TaskFile 'T01' 'AC01' 'Claude · model-a · medium'); 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02') }

# The default task files with some replaced or added.
function Merge-Files([hashtable] $Override) {
    $merged = $taskFiles.Clone()
    foreach ($key in $Override.Keys) { $merged[$key] = $Override[$key] }
    return $merged
}

# Index lines for T01 (done) and T02 (pending) instead of the inline tasks.
function Add-IndexTasks([string] $Plan) {
    $tasks = "`n  - [x] [T01 — First](tasks/T01-first.md)`n  - [ ] [T02 — Second](tasks/T02-second.md)`n"
    return (Set-Mode $Plan 'Staged').Replace('  - **Covers:** AC01, AC02', '  - **Covers:** AC01, AC02' + $tasks)
}

# Task file T02 (pending) with one line of its header replaced.
function New-SecondTask([string] $From, [string] $To) {
    return (New-TaskFile 'T02' 'AC02').Replace($From, $To)
}

# Size table appended to the plan; the arguments are the cells of each row, in the order of the template.
function Add-Size([string] $Plan, [string] $Tasks, [string] $Reviews, [string] $Orchestrator, [string] $Reserve, [string] $Total) {
    return $Plan + "`n## Size`n`n| Concept | Tokens |`n|---|---|`n| Tasks | $Tasks |`n| Reviews | $Reviews |`n| Orchestrator and runs | $Orchestrator |`n| Reserve | $Reserve |`n| Total | $Total |`n"
}

# Declares Orchestrator and leaves stage S01 with a finished Review that names the reviewer.
function Set-Reviewed([string] $Plan) {
    $review = "  - **Covers:** AC01, AC02`n  - **Review:** round 1 · ``abc1234`` · no blockers · Claude · model-b · medium"
    return $Plan.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', $review)
}

function Check-Case {
    param(
        [string] $Name,
        [int] $Expected,
        [string] $Message,
        [scriptblock] $Mutate = { param($c) $c },
        [string] $Folder = '2026-10-23-fixture',
        [string] $File = 'plan.md',
        [switch] $PassFolder,
        [string] $Absent = '',
        [string] $Summary = '',
        [string] $Review = "# Review`n",
        [hashtable] $Files = @{}
    )
    $dir = Join-Path (Join-Path $fixtureRoot $Name) $Folder
    [void][IO.Directory]::CreateDirectory($dir)
    $path = Join-Path $dir $File
    [IO.File]::WriteAllText($path, (& $Mutate $base), $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'log.md'), "# Log`n", $utf8)
    [IO.File]::WriteAllText((Join-Path $dir 'review.md'), $Review, $utf8)
    if ($Summary) { [IO.File]::WriteAllText((Join-Path $dir 'summary.md'), $Summary, $utf8) }
    foreach ($relative in $Files.Keys) {
        $extra = Join-Path $dir $relative
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $extra))
        [IO.File]::WriteAllText($extra, $Files[$relative], $utf8)
    }
    $before = [IO.File]::ReadAllBytes($path)
    $target = $path
    if ($PassFolder) { $target = $dir }
    # The checker runs in this same process: `exit` inside a script called with & only ends that
    # script and leaves the code in $LASTEXITCODE. It is reset beforehand in case the script ends without calling exit.
    # The checker writes errors with [Console]::Error, which is not a PowerShell stream: it is captured
    # by temporarily swapping that output.
    $global:LASTEXITCODE = 0
    $originalError = [Console]::Error
    $errorCapture = New-Object IO.StringWriter
    [Console]::SetError($errorCapture)
    try { $output = @(& $checker $target *>&1) }
    finally { [Console]::SetError($originalError) }
    $actual = $global:LASTEXITCODE
    $detail = (@($output) + $errorCapture.ToString()) -join "`n"
    if ($actual -ne $Expected) { throw "${Name}: exit $actual, expected $Expected. $detail" }
    if ($Message -and $detail -notmatch $Message) { throw "${Name}: missing diagnostic '$Message'. $detail" }
    if ($Absent -and $detail -match $Absent) { throw "${Name}: '$Absent' must not appear. $detail" }
    if ([Convert]::ToBase64String($before) -cne [Convert]::ToBase64String([IO.File]::ReadAllBytes($path))) { throw "${Name}: the checker modified the plan" }
    $script:passed++
    Write-Output "OK: $Name"
}

# Glossary coverage. The fixed vocabulary of the flow templates must appear in the English column of the
# «Glossary» table of workflow-conventions/assets/glossary.md. What is extracted from each template, after removing
# fenced blocks and HTML comments:
#   - table header cells (all tables), and the first column of the rows of the tables listed in
#     $fixedRowTables (their rows are fixed fields, like the rows of `Size`; the rows of the other tables
#     are example data); `<…>` and parentheses are dropped;
#   - bold labels `**Label:**` (a label «A · B» counts as two); lines that are numbered steps are skipped;
#   - `##` and `###` headings; a trailing number becomes N («Round 1» -> «Round N»), dates and `<…>` are
#     dropped, and headings that start with an ID («S01 — round N») are skipped: the ID carries the meaning;
#   - fixed values in a field template: `**Label:** A | B | C`, after dropping `<…>`, links, `«…»`, `…`,
#     `—`, IDs, and any value with digits, `·` or parentheses (formats, not vocabulary).
# A term matches when it is exactly one item of the English column, case-sensitive. The items of a cell:
# backticks and parenthetical notes removed, then split on `,` `;` `:` `/` and `→` (so `When / While / If /
# Where → The system must → And` gives six items, and «Table columns, ...: Concept» gives «Concept»),
# trimmed. A prefix before a colon («Types: BUG») is an item too; write values after a colon, not in prose.
$glossaryAllowList = @{
    # Procedure document, not a plan template: skill-structure headings
    'Steps'       = 'section of every skill; adversarial.md is a procedure, not a field template'
    'Constraints' = 'section of every skill; adversarial.md is a procedure, not a field template'
    'Category'    = 'header of the guide table of attacker categories in adversarial.md, not a field'
    'Example of what to look for' = 'header of the guide table of attacker categories in adversarial.md, not a field'
}
# Tables whose first column is fixed vocabulary, by the text of their first header cell
$fixedRowTables = @('Concept')
$flowTemplates = @(
    'plugins/core/skills/workflow-conventions/assets/plan.md'
    'plugins/core/skills/workflow-conventions/assets/task.md'
    'plugins/core/skills/workflow-conventions/assets/summary.md'
    'plugins/core/skills/workflow-conventions/assets/review.md'
    'plugins/core/skills/workflow-conventions/assets/log.md'
    'plugins/core/skills/review-changes/assets/adversarial.md'
    'plugins/core/skills/coordinator/assets/state-template.md'
    'plugins/core/skills/coordinator/assets/project-template.md'
    'plugins/core/skills/workflow-conventions/assets/interview.md'
    'plugins/core/skills/research-question/assets/research-template.md'
    'plugins/quality/skills/verify-running-app/assets/run-template.md'
)

function Get-TemplateTerms([string] $Text) {
    $Text = [regex]::Replace($Text, '(?ms)^```.*?^```', '')
    $Text = [regex]::Replace($Text, '(?s)<!--.*?-->', '')
    $terms = New-Object Collections.Generic.List[string]
    $lines = @($Text -split "\r?\n")
    $fixedRows = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*\|') {
            $cells = @($line.Trim().Trim('|') -split '(?<!\\)\|' | ForEach-Object { [regex]::Replace([regex]::Replace($_, '<[^<>]*>', ''), '\([^)]*\)', '').Trim() })
            if ($i + 1 -lt $lines.Count -and $lines[$i + 1] -match '^\s*\|[-| :]+\|\s*$') {
                $fixedRows = $fixedRowTables -contains $cells[0]
                foreach ($cell in $cells) { if ($cell) { $terms.Add($cell) } }
            }
            elseif ($fixedRows -and $line -notmatch '^\s*\|[-| :]+\|\s*$' -and $cells[0]) { $terms.Add($cells[0]) }
            continue
        }
        $fixedRows = $false
        if ($line -match '^#{2,3}\s+(.+)$') {
            $h = $Matches[1]
            do { $prev = $h; $h = [regex]::Replace($h, '<[^<>]*>', '') } while ($h -ne $prev)
            if ($h -match '^[A-Z]{1,2}\d+\b') { continue }
            $h = [regex]::Replace($h, '\d{4}-\d{2}-\d{2}|YYYY-MM-DD', '')
            $h = [regex]::Replace($h, '\s*—\s*$', '').Trim()
            $h = [regex]::Replace($h, '\s\d+$', ' N')
            if ($h) { $terms.Add($h) }
            continue
        }
        if ($line -match '^\s*\d+\.\s') { continue }
        foreach ($m in [regex]::Matches($line, '\*\*([^*<>]+?):\*\*')) {
            foreach ($part in ($m.Groups[1].Value -split ' · ')) { $terms.Add($part.Trim()) }
        }
        if ($line -match '^\s*-\s+\*\*[^*<>]+?:\*\*\s*(.+)$') {
            $v = $Matches[1]
            do { $prev = $v; $v = [regex]::Replace($v, '<[^<>]*>', '') } while ($v -ne $prev)
            $v = [regex]::Replace($v, '\[[^\]]*\]\([^)]*\)|«[^»]*»', '')
            if ($v -notmatch '\|') { continue }
            foreach ($item in ($v -split '\|')) {
                $item = $item.Trim()
                if ($item -notmatch '\p{L}' -or $item -match '[\d·()…]|YYYY') { continue }
                $terms.Add($item)
            }
        }
    }
    $terms
}

function Test-GlossaryCoverage {
    $root = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../../../../..'))
    $skill = [IO.File]::ReadAllText((Join-Path $root 'plugins/core/skills/workflow-conventions/assets/glossary.md'), $utf8)
    if ($skill -notmatch '(?ms)^# Glossary\s*$(.*)') { throw 'glossary: «# Glossary» heading not found in workflow-conventions/assets/glossary.md' }
    $english = (($Matches[1] -split "\r?\n") | Where-Object { $_ -match '^\|' -and $_ -notmatch '^\|[-| ]+\|$' } |
        ForEach-Object { ($_ -split '\|')[1] })
    $items = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
    foreach ($cell in $english) {
        $clean = [regex]::Replace($cell.Replace('`', ''), '\([^)]*\)', '')
        foreach ($item in ($clean -split '[,;:/→]')) { if ($item.Trim()) { [void]$items.Add($item.Trim()) } }
    }
    $missing = New-Object Collections.Generic.List[string]
    foreach ($rel in $flowTemplates) {
        $path = Join-Path $root $rel
        if (-not (Test-Path -LiteralPath $path)) {
            if ($rel -notlike 'plugins/core/*') { continue }  # domain plugin not present
            throw "glossary: template not found: $rel"
        }
        foreach ($term in (Get-TemplateTerms ([IO.File]::ReadAllText($path, $utf8)) | Select-Object -Unique)) {
            if ($glossaryAllowList.ContainsKey($term)) { continue }
            if (-not $items.Contains($term)) { $missing.Add("$term  ($rel)") }
        }
    }
    if ($missing.Count) { throw ("glossary: $($missing.Count) template terms missing from the English column of the Glossary:`n  " + ($missing -join "`n  ")) }
    $script:passed++
    Write-Output "OK: glossary-covers-flow-templates"
}

try {
    [void][IO.Directory]::CreateDirectory($fixtureRoot)

    # Valid
    Check-Case 'valid' 0 ''
    Check-Case 'folder-arg' 0 '' -PassFolder
    Check-Case 'approved-with-source' 0 '' { param($c) $c.Replace('**Approved:** —', '**Approved:** 2026-10-24 — chat: «go ahead»') }
    Check-Case 'code-span-angle' 0 '' { param($c) $c.Replace('A synthetic change', 'Uses `List<int>` in a synthetic change') }
    Check-Case 'fenced-example' 0 '' { param($c) $c.Replace('## Stages', "``````text`n- **Type:** EXAMPLE`n<placeholder>`n```````n`n## Stages") }
    Check-Case 'no-stages' 0 '' { param($c) $c.Substring(0, $c.IndexOf('## Stages')) }

    # Spanish field names are not special-cased (the kit has no earlier format): the plan fails the normal checks
    $oldSpanish = @'
# Fixture

## Estado

- **Estado:** Lista para aprobación
- **Tipo:** CHANGE
- **Riesgo:** Bajo
- **Creada:** 2026-10-23
- **Aprobada:** —
- **Cerrada:** —
- **Actualizada:** 2026-10-23
- **Bitácora:** [log.md](log.md)

## Problema

Un cambio sintético para comprobar el checker.

## Criterios de aceptación

- [ ] **CA01 — Primero**
  - **Cuando:** algo pasa
  - **El sistema debe:** responder algo observable

## Etapas

- [ ] **E01 — Única**
  - **Cubre:** CA01
'@
    Check-Case 'spanish-fields' 1 'pre-1.0 Spanish format' { param($c) $oldSpanish -replace "`r`n", "`n" } -Absent 'sync-setup|migrat'

    # Location
    Check-Case 'wrong-file-name' 1 'plan.md' -File 'plan2.md'
    Check-Case 'folder-without-date' 1 'folder' -Folder 'export-orders'
    Check-Case 'folder-impossible-date' 1 'folder' -Folder '2026-02-30-fixture'
    Check-Case 'missing-plan' 1 'does not exist' -PassFolder -File 'other.md'

    # Template leftovers
    Check-Case 'template-comment' 1 'comment' { param($c) "<!--`nRules`n-->`n`n" + $c }
    Check-Case 'placeholder' 1 'placeholder' { param($c) $c.Replace('A synthetic change', '<What happens today>') }

    # Structure
    Check-Case 'two-h1' 1 'H1' { param($c) $c + "`n# Another title`n" }
    Check-Case 'state-not-first' 1 'first section' { param($c) $c.Replace("# Fixture`n", "# Fixture`n`n## Problem`n`nBefore.`n") }
    Check-Case 'missing-problem' 1 'Problem' { param($c) $c.Replace('## Problem', '## Context') }
    Check-Case 'stages-before-criteria' 1 'after' { param($c) $c.Replace('## Acceptance criteria', '## TEMP').Replace('## Stages', '## Acceptance criteria').Replace('## TEMP', '## Stages') }
    Check-Case 'unclosed-fence' 1 'unclosed' { param($c) $c + "`n``````text`nunclosed`n" }
    Check-Case 'broken-link' 1 'does not exist' { param($c) $c.Replace('[log.md](log.md)', '[log.md](other.md)') }
    Check-Case 'absolute-link' 1 'non-relative' { param($c) $c.Replace('[log.md](log.md)', '[log.md](/docs/log.md)') }

    # Status
    Check-Case 'missing-type' 1 'field Type' { param($c) $c.Replace("- **Type:** CHANGE`n", '') }
    Check-Case 'empty-state' 1 'field Status' { param($c) $c.Replace('- **Status:** Ready for approval', '- **Status:**') }
    Check-Case 'duplicate-field' 1 'repeated' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Risk:** Moderate") }
    Check-Case 'field-outside-state' 1 'outside ## Status' { param($c) $c.Replace('A synthetic change', "- **Risk:** High`n`nA synthetic change") }
    Check-Case 'old-paragraph-fields' 1 'one field per line' { param($c) $c.Replace('- **Type:** CHANGE', '**Type:** CHANGE') }
    Check-Case 'invalid-type' 1 'invalid Type' { param($c) $c.Replace('**Type:** CHANGE', '**Type:** Proposal') }
    Check-Case 'old-risk-name' 1 'invalid Risk' { param($c) $c.Replace('**Risk:** Low', '**Risk:** Simple') }
    Check-Case 'created-mismatch' 1 'Created' { param($c) $c.Replace('**Created:** 2026-10-23', '**Created:** 2026-10-24') }
    Check-Case 'approved-without-source' 1 'Approved' { param($c) $c.Replace('**Approved:** —', '**Approved:** 2026-10-24') }
    Check-Case 'approved-impossible-date' 1 'Approved' { param($c) $c.Replace('**Approved:** —', '**Approved:** 2026-02-30 — chat') }
    Check-Case 'closed-invalid' 1 'Closed' { param($c) $c.Replace('**Closed:** —', '**Closed:** soon') }
    Check-Case 'updated-invalid' 1 'Updated' { param($c) $c.Replace('**Updated:** 2026-10-23', '**Updated:** yesterday') }

    # Mode
    # The fixture does not declare Mode, like an earlier plan; minimal plans carry no Solution, Size or Risks.
    $secondStage = "`n- [ ] **S02 — Other**`n  - **Covers:** AC01`n"
    Check-Case 'mode-missing-old-plan' 0 'OK: ' -Absent 'declares Mode|invalid Mode'
    Check-Case 'mode-by-stages' 0 'OK: ' { param($c) Set-Mode $c 'Staged' }
    Check-Case 'mode-at-once' 0 'OK: ' { param($c) Set-Mode $c 'One pass' }
    Check-Case 'mode-invalid' 1 'invalid Mode: Fast' { param($c) Set-Mode $c 'Fast' }
    Check-Case 'mode-wrong-case' 1 'invalid Mode: minimal plan' { param($c) Set-Mode $c 'minimal plan' }
    Check-Case 'mode-minimal' 0 'OK: ' { param($c) Set-Mode $c 'Minimal plan' }
    Check-Case 'mode-minimal-two-stages' 1 'Minimal plan carries a single stage; it has 2' { param($c) (Set-Mode $c 'Minimal plan') + $secondStage }
    Check-Case 'mode-minimal-without-stages' 1 'Minimal plan carries a single stage; it has 0' { param($c) Set-Mode $c.Substring(0, $c.IndexOf('## Stages')) 'Minimal plan' }
    Check-Case 'mode-by-stages-two-stages' 0 'OK: ' { param($c) (Set-Mode $c 'Staged') + $secondStage }

    # Criteria
    Check-Case 'criteria-empty' 1 'without checkboxes' { param($c) [regex]::Replace($c, '(?s)(## Acceptance criteria\s*).*?(?=## Stages)', '$1') }
    Check-Case 'criteria-fenced-only' 1 'without checkboxes' { param($c) [regex]::Replace($c, '(?s)(## Acceptance criteria\s*).*?(?=## Stages)', "`$1``````md`n- [ ] **AC01 — Example**`n```````n`n") }
    Check-Case 'criterion-without-id' 1 'ACNN' { param($c) $c.Replace('**AC01 — First**', 'First') }
    Check-Case 'criterion-numbered' 1 'ACNN' { param($c) $c.Replace('- [ ] **AC01 — First**', '1. **AC01 — First**') }
    Check-Case 'criterion-table' 1 'ACNN' { param($c) $c.Replace('- [ ] **AC01 — First**', "| AC | Status |`n|---|---|`n- [ ] **AC01 — First**") }
    Check-Case 'criterion-invalid-mark' 1 'ACNN' { param($c) $c.Replace('- [ ] **AC01', '- [v] **AC01') }
    Check-Case 'criterion-without-response' 1 'The system must' { param($c) $c.Replace('  - **The system must:** respond with something observable', '  - **Result:** something') }
    Check-Case 'checked-without-evidence' 1 'Evidence' { param($c) $c.Replace("  - **Evidence:** ``Tests.Fails`` · commit ``abc1234```n", '') }
    Check-Case 'duplicate-criterion' 1 'AC01 repeated' { param($c) $c.Replace('**AC02 — Second**', '**AC01 — Second**') }

    # Stages
    Check-Case 'stage-unknown-criterion' 1 'AC09, which does not exist' { param($c) $c.Replace('**Covers:** AC01, AC02', '**Covers:** AC01, AC09') }
    Check-Case 'duplicate-stage' 1 'S01 repeated' { param($c) $c + "`n- [ ] **S01 — Other**`n" }
    Check-Case 'stage-plain-bullet' 1 'SNN' { param($c) $c + "`n- Loose stage`n" }
    Check-Case 'stage-reviewed-with-executors' 0 'OK' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Implemented:** Claude · model-a · medium · commit ``abc1234```n  - **Review:** round 1 · ``abc1234`` · no blockers · Claude · model-b · medium") }
    Check-Case 'stage-reviewed-without-implementer' 1 'without «Implemented»' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Review:** round 1 · ``abc1234`` · no blockers · Claude · model-b · medium") }
    Check-Case 'stage-review-without-reviewer' 1 'Review without reviewer' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Implemented:** Claude · model-a · medium`n  - **Review:** round 1 · ``abc1234`` · no blockers") }
    Check-Case 'stage-review-reviewer-only-in-link' 1 'Review without reviewer' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Implemented:** Claude · model-a`n  - **Review:** round 2 · ``abc1234`` · no blockers → [log · S01 · round 2](log.md)") }
    Check-Case 'stage-review-links-review-md' 0 'OK' { param($c) $c.Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high").Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Implemented:** Claude · model-a · medium`n  - **Review:** round 1 · ``abc1234`` · 1 blocker → [review](review.md#s01--round-1) · Claude · model-b · medium") } -Review "# Review`n`n## S01 — round 1`n"
    Check-Case 'stage-review-links-missing-review-md' 1 'does not exist' { param($c) $c.Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Review:** round 1 · ``abc1234`` · 1 blocker → [review](review-x.md#s01--round-1)") }
    Check-Case 'link-anchor-missing' 1 'link anchor does not exist: review\.md#round-9' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [r](review.md#round-9)') }
    Check-Case 'link-anchor-same-file-missing' 1 'link anchor does not exist: #nowhere' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [x](#nowhere)') }
    Check-Case 'link-anchor-same-file-valid' 0 'OK' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [x](#acceptance-criteria)') }
    Check-Case 'link-anchor-em-dash-valid' 0 'OK' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [r](review.md#s01--round-1)') } -Review "# Review`n`n## S01 — round 1`n"
    Check-Case 'link-anchor-duplicate-heading' 0 'OK' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [r](review.md#round-2-1)') } -Review "# Review`n`n## Round 2`n`n## Round 2`n"
    Check-Case 'link-anchor-in-fence-ignored' 1 'link anchor does not exist: review\.md#hidden' { param($c) $c.Replace('[log.md](log.md)', '[log.md](log.md) [r](review.md#hidden)') } -Review "# Review`n`n``````text`n## Hidden`n```````n"
    Check-Case 'stage-reviewed-old-plan' 0 'OK' { param($c) $c.Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Review:** round 1 · ``abc1234`` · no blockers") }
    Check-Case 'stage-seven-criteria-warns' 0 'WARNING: .*line \d+: S01 covers 7 criteria \(more than 6\)' { param($c) Add-Criteria $c 7 'AC01, AC02, AC03, AC04, AC05, AC06, AC07' }
    Check-Case 'stage-seven-criteria-still-ok' 0 'OK: ' { param($c) Add-Criteria $c 7 'AC01, AC02, AC03, AC04, AC05, AC06, AC07' }
    Check-Case 'stage-six-criteria-no-warning' 0 'OK: ' { param($c) Add-Criteria $c 6 'AC01, AC02, AC03, AC04, AC05, AC06' } -Absent 'WARNING:'
    Check-Case 'stage-repeated-criteria-not-counted' 0 'OK: ' { param($c) Add-Criteria $c 6 'AC01, AC01, AC02, AC02, AC03, AC04, AC05, AC06' } -Absent 'WARNING:'
    Check-Case 'stage-review-pending' 0 'OK' { param($c) $c.Replace('  - **Covers:** AC01, AC02', "  - **Covers:** AC01, AC02`n  - **Review:** pending") }

    # Tasks
    Check-Case 'tasks-valid' 0 'OK: ' { param($c) Add-Tasks $c }
    Check-Case 'task-malformed' 1 'each task goes inside a stage' { param($c) (Add-Tasks $c).Replace('  - [ ] **T02 — Second**', '  - [ ] T02 Second') }
    Check-Case 'task-wrong-indent' 1 'each task goes inside a stage' { param($c) (Add-Tasks $c).Replace('  - [ ] **T02 — Second**', '    - [ ] **T02 — Second**') }
    Check-Case 'task-unknown-criterion' 1 'T02 covers AC09, which does not exist' { param($c) (Add-Tasks $c).Replace('**Covers:** AC02', '**Covers:** AC09') }
    Check-Case 'task-without-covers' 1 'T02 without «Covers»' { param($c) (Add-Tasks $c).Replace("    - **Covers:** AC02`n", '') }
    Check-Case 'task-duplicate-id' 1 'T01 repeated' { param($c) (Add-Tasks $c).Replace('**T02 — Second**', '**T01 — Second**') }
    Check-Case 'task-numbering-gap' 1 'T03 out of order; expected T02' { param($c) (Add-Tasks $c).Replace('**T02 — Second**', '**T03 — Second**') }
    Check-Case 'task-checked-without-implemented' 1 'T01 checked without «Implemented»' { param($c) (Add-Tasks $c).Replace("    - **Implemented:** Claude · model-a · medium · ``abc1234```n", '') }
    Check-Case 'tasks-without-mode' 1 'declares Mode' { param($c) (Add-Tasks $c).Replace("- **Mode:** Staged`n", '') }
    Check-Case 'stage-checked-with-open-task' 1 'S01 checked with open tasks: T02' { param($c) (Add-Tasks $c).Replace('- [ ] **S01 — Only**', '- [x] **S01 — Only**') }
    $secondTaskPending = "  - [ ] **T02 — Second**`n    - **Covers:** AC02`n    - **Estimate:** 40-60k · b.ps1`n"
    $secondTaskImplemented = "  - [x] **T02 — Second**`n    - **Covers:** AC02`n    - **Implemented:** Claude · model-a · medium`n"
    Check-Case 'stage-reviewed-implemented-in-tasks' 0 'OK' { param($c) (Set-Reviewed (Add-Tasks $c)).Replace($secondTaskPending, $secondTaskImplemented) }
    Check-Case 'stage-reviewed-task-without-implemented' 1 'T02 of S01 with review and without «Implemented»' { param($c) Set-Reviewed (Add-Tasks $c) }
    # A stage detail after the tasks closes the last one: the 4-space line does not belong to T02
    Check-Case 'task-detail-after-stage-detail-not-assigned' 1 'T02 checked without «Implemented»' { param($c) (Add-Tasks $c).Replace('  - [ ] **T02 — Second**', '  - [x] **T02 — Second**') + "  - **Review:** pending`n    - **Implemented:** Claude · model-a · medium`n" }

    # Tasks in files: index lines in the plan, one file per task
    Check-Case 'index-tasks-valid' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files $taskFiles -Absent 'WARNING:'
    Check-Case 'index-tasks-valid-folder' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files $taskFiles -PassFolder
    Check-Case 'index-task-missing-file' 1 'T02 file tasks/T02-second\.md does not exist' { param($c) Add-IndexTasks $c } -Files @{ 'tasks/T01-first.md' = $taskFiles['tasks/T01-first.md'] }
    Check-Case 'index-task-orphan-file' 1 'tasks/T03-extra\.md: file is not linked' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T03-extra.md' = (New-TaskFile 'T03' 'AC01') })
    Check-Case 'index-task-linked-twice' 1 'T02 links tasks/T01-first\.md, already linked by T01' { param($c) (Add-IndexTasks $c).Replace('(tasks/T02-second.md)', '(tasks/T01-first.md)') } -Files $taskFiles
    Check-Case 'index-task-slug-mismatch' 1 'T02 links tasks/T05-second\.md; the file is named T02-<slug>\.md' { param($c) (Add-IndexTasks $c).Replace('(tasks/T02-second.md)', '(tasks/T05-second.md)') } -Files @{ 'tasks/T01-first.md' = $taskFiles['tasks/T01-first.md']; 'tasks/T05-second.md' = $taskFiles['tasks/T02-second.md'] }
    Check-Case 'mixed-task-formats' 1 'T02 is inline but this plan keeps tasks in files' { param($c) (Add-IndexTasks $c).Replace('  - [ ] [T02 — Second](tasks/T02-second.md)', "  - [ ] **T02 — Second**`n    - **Covers:** AC02`n    - **Estimate:** 40-60k · b.ps1") } -Files $taskFiles
    Check-Case 'index-task-h1-id-mismatch' 1 'tasks/T02-second\.md: title says T09 but the plan lists it as T02' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T09' 'AC02') })
    Check-Case 'index-task-missing-field' 1 'tasks/T02-second\.md: T02 file without field «Blocked by»' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02').Replace("- **Blocked by:** —`n", '') })
    Check-Case 'index-task-missing-section' 1 'tasks/T02-second\.md: T02 file needs exactly one ## Notes' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02').Replace("## Notes`n`n—`n", '') })
    Check-Case 'index-task-checked-without-implemented' 1 'line \d+ \(tasks/T01-first\.md\): T01 checked without «Implemented»' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (New-TaskFile 'T01' 'AC01') })
    Check-Case 'index-task-covers-from-file-unknown' 1 'T02 covers AC09, which does not exist' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC09') })
    Check-Case 'index-task-without-covers' 1 'T02 without «Covers»' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02').Replace("- **Covers:** AC02`n", '') })
    Check-Case 'index-task-covers-outside-stage-warns' 0 'WARNING: .*T02 covers AC02, which is not in the «Covers» of S01' { param($c) (Add-IndexTasks $c).Replace('  - **Covers:** AC01, AC02', '  - **Covers:** AC01') } -Files $taskFiles
    Check-Case 'index-task-without-estimate-warns' 0 'WARNING: .*T02 without «Estimate»' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02').Replace("- **Estimate:** 40-60k · a.ps1`n", '') })
    Check-Case 'index-task-two-criteria-warns' 0 'WARNING: .*T02 covers 2 criteria' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC01, AC02') })
    Check-Case 'index-task-numbering-gap' 1 'T03 out of order; expected T02' { param($c) (Add-IndexTasks $c).Replace('[T02 — Second](tasks/T02-second.md)', '[T03 — Second](tasks/T03-second.md)') } -Files @{ 'tasks/T01-first.md' = $taskFiles['tasks/T01-first.md']; 'tasks/T03-second.md' = (New-TaskFile 'T03' 'AC02') }
    Check-Case 'index-task-with-detail-lines' 1 'T02 is an index line' { param($c) (Add-IndexTasks $c).Replace('(tasks/T02-second.md)', "(tasks/T02-second.md)`n    - **Covers:** AC02") } -Files $taskFiles
    Check-Case 'index-task-implemented-in-file-for-review' 0 'OK' { param($c) (Set-Reviewed (Add-IndexTasks $c)).Replace('[ ] [T02', '[x] [T02') } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02' 'Claude · model-a · medium') })
    Check-Case 'index-task-review-task-without-implemented' 1 'T02 of S01 with review and without «Implemented»' { param($c) Set-Reviewed (Add-IndexTasks $c) } -Files $taskFiles

    # Tasks in files: Plan stage, template leftovers, Blocked by, Estimate format
    Check-Case 'index-task-plan-stage-mismatch' 1 'tasks/T02-second\.md: T02 Plan says S02 but S01 links it' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '· S01' '· S02') })
    Check-Case 'index-task-plan-without-stage' 1 'tasks/T02-second\.md: T02 Plan must end with the stage' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '[plan.md](../plan.md) · S01' '[plan.md](../plan.md)') })
    Check-Case 'index-task-rules-comment-left' 1 'tasks/T02-second\.md: T02 line 1: template comment left in place' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = "<!--`nRules`n-->`n" + (New-TaskFile 'T02' 'AC02') })
    Check-Case 'index-task-placeholder-left' 1 'tasks/T02-second\.md: T02 line \d+: unfilled placeholder: <skill>' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Skills to load:** write-skill' '**Skills to load:** <skill>') })
    Check-Case 'index-task-placeholder-in-code-ok' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask 'Do it.' "Write ``<N>k`` as in the template.`n`n``````text`n<placeholder>`n``````") })
    Check-Case 'inline-tasks-with-tasks-folder-warns' 0 'WARNING: .*tasks/ folder sits next to a plan whose tasks are inline' { param($c) Add-Tasks $c } -Files $taskFiles
    Check-Case 'blocked-by-earlier-task' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Blocked by:** —' '**Blocked by:** T01') }) -Absent 'WARNING:'
    Check-Case 'blocked-by-list-with-comma' 0 'OK: ' { param($c) (Add-IndexTasks $c) } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Blocked by:** —' '**Blocked by:** T01, T01') })
    Check-Case 'blocked-by-nonexistent-task' 1 'tasks/T02-second\.md: T02 is blocked by T09, which does not exist in the plan' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Blocked by:** —' '**Blocked by:** T09') })
    Check-Case 'blocked-by-later-task' 1 'tasks/T01-first\.md: T01 is blocked by T02, which is not earlier' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (New-TaskFile 'T01' 'AC01' 'Claude · model-a · medium').Replace('**Blocked by:** —', '**Blocked by:** T02') })
    Check-Case 'blocked-by-itself' 1 'tasks/T02-second\.md: T02 is blocked by itself' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Blocked by:** —' '**Blocked by:** T02') })
    Check-Case 'blocked-by-malformed' 1 'tasks/T02-second\.md: T02 Blocked by must be — or task IDs' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Blocked by:** —' '**Blocked by:** T01 and T02') })
    Check-Case 'estimate-plain-k' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '75k · a.ps1') })
    Check-Case 'estimate-with-reestimate' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 150-170k (after T01) · a.ps1') })
    Check-Case 'estimate-discovery' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' 'open (discovery) · budget 100k · a.ps1') })
    Check-Case 'estimate-without-unit' 1 'T02 Estimate is malformed: «40-60 · a\.ps1»' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60 · a.ps1') })
    Check-Case 'estimate-inverted-range' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '60-40k · a.ps1') })
    Check-Case 'estimate-decimal' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '1.5-2k · a.ps1') })
    Check-Case 'estimate-decimal-comma' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '1,5-2,5k · a.ps1') })
    Check-Case 'estimate-decimal-plain' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '1.5k · a.ps1') })
    Check-Case 'estimate-arrow-without-after' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 200-250k · a.ps1') })
    Check-Case 'estimate-discovery-without-budget' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' 'open (discovery) · a.ps1') })
    Check-Case 'estimate-discovery-budget-without-k' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' 'open (discovery) · budget 100 · a.ps1') })
    Check-Case 'inline-estimate-not-validated' 0 'OK: ' { param($c) (Add-Tasks $c).Replace('40-60k · b.ps1', 'about 50 tokens') }

    # Task cap: a pending task whose highest ceiling reaches 180k fails; a done one only warns
    Check-Case 'cap-pending-below-passes' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '120-179k · a.ps1') }) -Absent 'WARNING:'
    Check-Case 'cap-pending-at-cap-fails' 1 'T02 Estimate ceiling is 180k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '120-180k · a.ps1') })
    Check-Case 'cap-pending-reestimated-fails' 1 'T02 Estimate ceiling is 250k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 200-250k (after T01) · a.ps1') })
    Check-Case 'cap-pending-discovery-budget-fails' 1 'T02 Estimate ceiling is 180k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' 'open (discovery) · budget 180k · a.ps1') })
    Check-Case 'cap-pending-inline-fails' 1 'T02 Estimate ceiling is 200k, which reaches the 180k task cap' { param($c) (Add-Tasks $c).Replace('40-60k · b.ps1', '150-200k · b.ps1') }
    Check-Case 'cap-done-warns' 0 'WARNING: .*T01 Estimate ceiling is 200k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (New-TaskFile 'T01' 'AC01' 'Claude · model-a · medium').Replace('40-60k', '150-200k') })

    # Size table: Tasks = sum of the original estimates, Total = sum of the other rows
    Check-Case 'size-valid' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-180k' } -Files $taskFiles
    Check-Case 'size-thousands-separators' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '1.150-1,375k' '100k' '10-20k' '5-10k' '1.265-1,505k' } -Files (Merge-Files @{ 'tasks/T01-first.md' = (New-TaskFile 'T01' 'AC01' 'Claude · model-a · medium').Replace('40-60k', '1.000-1.200k'); 'tasks/T02-second.md' = (New-SecondTask '40-60k' '150-175k') })
    Check-Case 'size-tasks-mismatch' 1 'Size row Tasks: expected 80-120k \(sum of the task estimates\), found 80-130k' { param($c) Add-Size (Add-IndexTasks $c) '80-130k' '20-30k' '10-20k' '5-10k' '115-190k' } -Files $taskFiles
    Check-Case 'size-tasks-floor-mismatch' 1 'Size row Tasks: expected 80-120k \(sum of the task estimates\), found 90-120k' { param($c) Add-Size (Add-IndexTasks $c) '90-120k' '20-30k' '10-20k' '5-10k' '125-180k' } -Files $taskFiles
    Check-Case 'size-total-mismatch' 1 'Size row Total: expected 115-180k \(sum of the rows above\), found 115-200k' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-200k' } -Files $taskFiles
    Check-Case 'size-discovery-counts-budget' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '140-160k' '20-30k' '10-20k' '5-10k' '175-220k' } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' 'open (discovery) · budget 100k · a.ps1') })
    Check-Case 'size-uses-original-estimate' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-180k' } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 150-170k (after T01) · a.ps1') })
    Check-Case 'size-row-missing' 1 'the ## Size table needs the row «Reserve»' { param($c) (Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-180k').Replace("| Reserve | 5-10k |`n", '') } -Files $taskFiles
    Check-Case 'size-row-repeated' 1 'Size row Reviews repeated' { param($c) (Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-180k').Replace("| Reserve |", "| Reviews | 1k |`n| Reserve |") } -Files $taskFiles
    Check-Case 'size-row-in-millions' 1 'Size row Reviews must be a range in k.*found: «1\.5M»' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '1.5M' '10-20k' '5-10k' '115-180k' } -Files $taskFiles
    Check-Case 'size-row-without-unit' 1 'Size row Reserve must be a range in k' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10' '115-180k' } -Files $taskFiles
    Check-Case 'size-row-decimal-comma' 1 'Size row Reviews must be a range in k.*found: «1,5-2,5k»' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '1,5-2,5k' '10-20k' '5-10k' '115-180k' } -Files $taskFiles
    Check-Case 'size-row-inverted' 1 'Size row Reserve must be a range in k' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '10-5k' '115-180k' } -Files $taskFiles
    Check-Case 'size-in-prose-not-checked' 0 'OK: ' { param($c) $c + "`n## Size`n`n2 tasks, about 1,9-2,45M in total.`n" } -Files $taskFiles
    Check-Case 'size-inline-tasks-checked' 1 'Size row Tasks: expected 80-120k' { param($c) Add-Size (Add-Tasks $c) '80-130k' '20-30k' '10-20k' '5-10k' '115-190k' }
    Check-Case 'size-tasks-without-estimate-not-summed' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '10-20k' '20-30k' '10-20k' '5-10k' '45-80k' } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-TaskFile 'T02' 'AC02').Replace("- **Estimate:** 40-60k · a.ps1`n", '') })

    # Review at the end: earlier stages defer it and the last one carries the real review
    $deferredReview = "  - **Covers:** AC01, AC02`n  - **Review:** at the end"
    $realReview = "`n- [ ] **S02 — Last**`n  - **Covers:** AC01`n  - **Review:** round 1 · ``abc1234`` · no blockers · Claude · model-b · medium`n"
    $pendingReview = "`n- [ ] **S02 — Last**`n  - **Covers:** AC01`n  - **Review:** pending`n"
    $closedPlan = { param($c) $c.Replace('**Status:** Ready for approval', '**Status:** Closed') }
    $withDeferred = { param($c) $c.Replace('  - **Covers:** AC01, AC02', $deferredReview) }
    Check-Case 'review-final-valid' 0 'OK: ' { param($c) (& $withDeferred $c) + $realReview }
    Check-Case 'review-final-last-stage' 1 'last stage and cannot carry Review: at the end' { param($c) $c.Replace('  - **Covers:** AC01, AC02', $deferredReview) }
    Check-Case 'review-final-last-pending-open-plan' 0 'OK: ' { param($c) (& $withDeferred $c) + $pendingReview }
    Check-Case 'review-final-closed-last-pending' 1 'has no real review with a reviewer' { param($c) (& $closedPlan (& $withDeferred $c)) + $pendingReview }
    Check-Case 'review-final-closed-last-without-review' 1 'has no real review with a reviewer' { param($c) (& $closedPlan (& $withDeferred $c)) + "`n- [ ] **S02 — Last**`n  - **Covers:** AC01`n" }
    Check-Case 'review-final-closed-last-real' 0 'OK: ' { param($c) (& $closedPlan (& $withDeferred $c)) + $realReview } -Summary $summary
    Check-Case 'review-final-closed-last-without-reviewer' 1 'Review without reviewer' { param($c) (& $closedPlan (& $withDeferred $c)) + "`n- [ ] **S02 — Last**`n  - **Covers:** AC01`n  - **Review:** round 1 · ``abc1234`` · no blockers`n" }
    Check-Case 'review-final-with-orchestrator' 0 'OK: ' { param($c) (& $withDeferred $c).Replace('- **Risk:** Low', "- **Risk:** Low`n- **Orchestrator:** Claude · model-c · high") + $realReview.Replace('  - **Review:**', "  - **Implemented:** Claude · model-a · medium`n  - **Review:**") }

    # Task size warnings
    Check-Case 'task-without-estimate-warns' 0 'WARNING: .*T02 without «Estimate»' { param($c) (Add-Tasks $c).Replace("    - **Estimate:** 40-60k · b.ps1`n", '') }
    Check-Case 'task-without-estimate-still-ok' 0 'OK: ' { param($c) (Add-Tasks $c).Replace("    - **Estimate:** 40-60k · b.ps1`n", '') }
    Check-Case 'task-criterion-outside-stage-warns' 0 'WARNING: .*T02 covers AC02, which is not in the «Covers» of S01' { param($c) (Add-Tasks $c).Replace('  - **Covers:** AC01, AC02', '  - **Covers:** AC01') }
    Check-Case 'task-two-criteria-warns' 0 'WARNING: .*T02 covers 2 criteria' { param($c) (Add-Tasks $c).Replace('**Covers:** AC02', '**Covers:** AC01, AC02') }
    Check-Case 'task-estimated-one-criterion-no-warning' 0 'OK: ' { param($c) Add-Tasks $c } -Absent 'WARNING:'

    # Summary
    $closed = { param($c) $c.Replace('**Status:** Ready for approval', '**Status:** Closed') }
    Check-Case 'closed-without-summary-warns' 0 'WARNING: .*Closed plan without summary\.md' $closed
    Check-Case 'open-without-summary-no-warning' 0 'OK: ' -Absent 'WARNING:'
    Check-Case 'closed-with-summary' 0 'OK: ' $closed -Summary $summary -Absent 'WARNING:'
    Check-Case 'summary-from-template' 1 'template comment' $closed -Summary $template
    Check-Case 'summary-template-placeholder' 1 'placeholder' $closed -Summary $summary.Replace('Something was done.', '<What changed>')
    Check-Case 'summary-missing-title' 1 'template ## titles' $closed -Summary $summary.Replace("## Discarded`n`nNone.`n`n", '')
    Check-Case 'summary-renamed-title' 1 'template ## titles' $closed -Summary $summary.Replace('## How it went', '## Numbers')
    Check-Case 'summary-reordered-titles' 1 'template ## titles' $closed -Summary $summary.Replace('## Decisions', '## TEMP').Replace('## Discarded', '## Decisions').Replace('## TEMP', '## Discarded')

    # New plan format: no Acceptance criteria section, compact Status, criteria and task index inside the stage
    $newBase = @'
# Fixture

## Status

- **Status:** Ready for approval
- **Type · Risk · Mode:** CHANGE · Moderate · Staged
- **Created · Approved · Closed · Updated:** 2026-10-23 · — · — · 2026-10-23
- **Origin:** direct request
- **Summary:** —

## Problem

A synthetic change to exercise the checker.

## Solution

- One component.

## Decisions

- ✅ Keep it small — because it is a fixture — human, 2026-10-23

## Stages

### S01 — Only

- **Review:** pending
- **Needs from human:** —

- [ ] **AC01 — First**
  When something happens → The system must respond.
  Tested in `Tests.Happens`

- [x] **AC02 — Second**
  If something fails → The system must respond 400 → And log it.
  Tested in `Tests.Fails` · Evidence: 3 cases OK · commit `abc1234`

- [x] [T01 — First](tasks/T01-first.md) · 50k / 40-60k
- [ ] [T02 — Second](tasks/T02-second.md)
'@
    $newBase = $newBase -replace "`r`n", "`n"
    $newStatus = '- **Created · Approved · Closed · Updated:** 2026-10-23 · — · — · 2026-10-23'
    $newTail = "`n## Size`n`n| Concept | Tokens |`n|---|---|`n| Tasks | 80-120k |`n| Reviews | 20-30k |`n| Orchestrator and runs | 10-20k |`n| Reserve | 5-10k |`n| Total | 115-180k |`n`n## Risks`n`n- None.`n`n## Out of scope`n`n- Nothing.`n"
    # Task file of a new-format plan: Plan with stage and criterion, range-only Estimate, Goal / Where / Done when / Implemented / Notes.
    $doneImplemented = "- **Executor:** Claude · model-a · medium`n- **Commit:** ``abc1234```n- **Tokens:** 50k`n- **Locations:** 0 outside, 0 wrong"
    function New-NewTaskFile([string] $Id, [string] $Criterion, [string] $Implemented = '—') {
        return "# $Id — Result`n`n- **Plan:** [plan.md](../plan.md) · S01 · $Criterion`n- **Blocked by:** —`n- **Estimate:** 40-60k`n- **Skills:** write-skill`n`n## Goal`n`n- Do it.`n`n## Where`n`n- ``a.ps1`` — the change`n`n## Done when`n`n- The tests pass`n`n## Implemented`n`n$Implemented`n`n## Notes`n`n—`n"
    }
    $newTaskFiles = @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented); 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC02') }
    function Merge-NewFiles([hashtable] $Override) {
        $merged = $newTaskFiles.Clone()
        foreach ($key in $Override.Keys) { $merged[$key] = $Override[$key] }
        return $merged
    }
    function New-NewSecondTask([string] $From, [string] $To) {
        return (New-NewTaskFile 'T02' 'AC02').Replace($From, $To)
    }
    Check-Case 'new-format-minimal-two-tasks' 1 'Minimal plan carries a single task; it has 2' { param($c) $newBase.Replace('Moderate · Staged', 'Moderate · Minimal plan') } -Files $newTaskFiles
    Check-Case 'new-format-minimal-one-task' 0 'OK: ' { param($c) $newBase.Replace('Moderate · Staged', 'Moderate · Minimal plan').Replace('- [ ] [T02 — Second](tasks/T02-second.md)', '') } -Files @{ 'tasks/T01-first.md' = $newTaskFiles['tasks/T01-first.md'] }
    Check-Case 'new-format-valid' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles -Absent 'WARNING:'
    Check-Case 'new-format-valid-with-tail-sections' 0 'OK: ' { param($c) $newBase + $newTail } -Files $newTaskFiles -Absent 'WARNING:'
    Check-Case 'new-format-approved-with-source' 0 'OK: ' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · 2026-10-24 — chat · with dots · — · 2026-10-24') } -Files $newTaskFiles
    Check-Case 'new-format-stage-checked' 0 'OK: ' { param($c) $newBase.Replace('### S01 — Only', '### S01 — Only ✓').Replace('- [ ] [T02', '- [x] [T02') } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC02' $doneImplemented) })
    Check-Case 'new-format-old-index-suffix-unchanged' 1 'each task goes inside a stage' { param($c) (Add-IndexTasks $c).Replace('(tasks/T01-first.md)', '(tasks/T01-first.md) · 50k / 40-60k') } -Files $taskFiles

    # New format: Status
    Check-Case 'new-status-without-combined-line' 1 'missing field Type · Risk · Mode' { param($c) $newBase.Replace("- **Type · Risk · Mode:** CHANGE · Moderate · Staged`n", '') } -Files $newTaskFiles
    Check-Case 'new-status-orchestrator-rejected' 1 'field Orchestrator is not part of the Status' { param($c) $newBase.Replace('- **Origin:**', "- **Orchestrator:** Claude · model-c · high`n- **Origin:**") } -Files $newTaskFiles
    Check-Case 'new-status-log-rejected' 1 'field Log is not part of the Status' { param($c) $newBase.Replace('- **Origin:**', "- **Log:** [log.md](log.md)`n- **Origin:**") } -Files $newTaskFiles
    Check-Case 'new-status-review-rejected' 1 'field Review is not part of the Status' { param($c) $newBase.Replace('- **Origin:**', "- **Review:** pending`n- **Origin:**") } -Files $newTaskFiles
    Check-Case 'new-status-invalid-risk' 1 'invalid Risk: Simple' { param($c) $newBase.Replace('CHANGE · Moderate', 'CHANGE · Simple') } -Files $newTaskFiles
    Check-Case 'new-status-invalid-type' 1 'invalid Type: Proposal' { param($c) $newBase.Replace('CHANGE · Moderate', 'Proposal · Moderate') } -Files $newTaskFiles
    Check-Case 'new-status-invalid-mode' 1 'invalid Mode: Fast' { param($c) $newBase.Replace('Moderate · Staged', 'Moderate · Fast') } -Files $newTaskFiles
    Check-Case 'new-status-type-line-parts' 1 'Type · Risk · Mode takes three values' { param($c) $newBase.Replace('CHANGE · Moderate · Staged', 'CHANGE · Moderate') } -Files $newTaskFiles
    Check-Case 'new-status-dates-line-parts' 1 'Created · Approved · Closed · Updated takes four values' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · — · 2026-10-23') } -Files $newTaskFiles
    Check-Case 'new-status-created-mismatch' 1 'Created must be a real date equal to the folder date' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-24 · — · — · 2026-10-24') } -Files $newTaskFiles
    Check-Case 'new-status-approved-without-source' 1 'Approved requires' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · 2026-10-24 · — · 2026-10-24') } -Files $newTaskFiles
    Check-Case 'new-status-closed-invalid' 1 'Closed requires' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · — · soon · 2026-10-24') } -Files $newTaskFiles
    Check-Case 'new-status-updated-invalid' 1 'Updated requires a real date' { param($c) $newBase.Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · — · — · yesterday') } -Files $newTaskFiles
    Check-Case 'new-status-duplicate-field' 1 'repeated' { param($c) $newBase.Replace('- **Origin:** direct request', "- **Origin:** direct request`n- **Origin:** again") } -Files $newTaskFiles

    # New format: section order
    Check-Case 'new-sections-solution-after-stages' 1 'sections go in this order' { param($c) $newBase + "`n## Solution`n`n- Late.`n" } -Files $newTaskFiles
    Check-Case 'new-sections-size-before-stages' 1 'sections go in this order' { param($c) $newBase.Replace('## Stages', "## Size`n`nProse.`n`n## Stages") } -Files $newTaskFiles
    Check-Case 'new-sections-out-of-scope-before-risks' 1 'sections go in this order' { param($c) $newBase + "`n## Out of scope`n`n- Nothing.`n`n## Risks`n`n- None.`n" } -Files $newTaskFiles
    Check-Case 'new-sections-decisions-before-solution' 1 'sections go in this order' { param($c) $newBase.Replace("## Solution`n`n- One component.`n`n## Decisions`n`n- ✅ Keep it small — because it is a fixture — human, 2026-10-23`n", "## Decisions`n`n- ✅ Keep it small — because it is a fixture — human, 2026-10-23`n`n## Solution`n`n- One component.`n") } -Files $newTaskFiles
    Check-Case 'new-sections-missing-problem' 1 'exactly one ## Problem section is required' { param($c) $newBase.Replace('## Problem', '## Context') } -Files $newTaskFiles
    Check-Case 'new-sections-missing-stages' 1 'exactly one ## Stages section is required' { param($c) $newBase.Substring(0, $newBase.IndexOf('## Stages')) }
    Check-Case 'new-sections-status-not-first' 1 'first section' { param($c) $newBase.Replace("# Fixture`n", "# Fixture`n`n## Problem`n`nBefore.`n") } -Files $newTaskFiles

    # New format: stages with criteria, and the task index with real against estimated
    Check-Case 'new-index-done-with-real' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles
    Check-Case 'new-index-done-without-real' 0 'OK: ' { param($c) $newBase.Replace(' · 50k / 40-60k', '') } -Files $newTaskFiles
    Check-Case 'new-index-thousands-separator' 0 'OK: ' { param($c) $newBase.Replace('50k / 40-60k', '1.050k / 1.000-1,200k') } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', '1.000-1.200k').Replace('50k', '1,050k') })
    Check-Case 'new-index-pending-with-real' 1 'T02 is pending and carries no real/estimated suffix' { param($c) $newBase.Replace('(tasks/T02-second.md)', '(tasks/T02-second.md) · 10k / 40-60k') } -Files $newTaskFiles
    Check-Case 'new-index-estimate-malformed' 1 'T01 index suffix' { param($c) $newBase.Replace('50k / 40-60k', '50k / 1.5-2k') } -Files $newTaskFiles
    Check-Case 'new-index-estimate-inverted' 1 'T01 index suffix' { param($c) $newBase.Replace('50k / 40-60k', '50k / 60-40k') } -Files $newTaskFiles
    Check-Case 'new-index-real-without-unit' 1 'a stage holds criteria' { param($c) $newBase.Replace('50k / 40-60k', '50 / 40-60k') } -Files $newTaskFiles
    Check-Case 'new-criterion-in-two-stages' 1 'AC01 repeated' { param($c) $newBase + "`n### S02 — Other`n`n- [ ] **AC01 — Again**`n  When it repeats → The system must fail.`n" } -Files $newTaskFiles
    Check-Case 'new-criterion-repeated-in-stage' 1 'AC01 repeated' { param($c) $newBase.Replace('- [x] **AC02 — Second**', '- [x] **AC01 — Second**') } -Files $newTaskFiles
    Check-Case 'new-stage-duplicate' 1 'S01 repeated' { param($c) $newBase + "`n### S01 — Other`n" } -Files $newTaskFiles
    Check-Case 'new-stage-checked-with-open-task' 1 'S01 checked with open tasks: T02' { param($c) $newBase.Replace('### S01 — Only', '### S01 — Only ✓') } -Files $newTaskFiles
    Check-Case 'new-stage-unmarked-line' 1 'a stage holds criteria' { param($c) $newBase.Replace('- [ ] **AC01 — First**', '- [ ] AC01 First') } -Files $newTaskFiles
    Check-Case 'new-task-unknown-criterion' 1 'T02 covers AC09, which does not exist' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC09') })
    Check-Case 'new-task-criterion-of-other-stage' 1 'T02 Plan names AC03, which belongs to S02, not S01' { param($c) $newBase + "`n### S02 — Other`n`n- [ ] **AC03 — Third**`n  When it is other → The system must answer.`n" } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC03') })
    Check-Case 'new-task-file-missing' 1 'T02 file tasks/T02-second\.md does not exist' { param($c) $newBase } -Files @{ 'tasks/T01-first.md' = $newTaskFiles['tasks/T01-first.md'] }
    Check-Case 'new-task-inline-rejected' 1 'a stage holds criteria' { param($c) $newBase.Replace('- [ ] [T02 — Second](tasks/T02-second.md)', "- [ ] **T02 — Second**") } -Files $newTaskFiles
    Check-Case 'new-stage-seven-criteria-no-warning' 0 'OK: ' { param($c) $newBase.Replace('- [x] [T01', ((3..7 | ForEach-Object { "- [ ] **AC0$_ — Extra**`n  When it is extra → The system must answer.`n`n" }) -join '') + '- [x] [T01') } -Files $newTaskFiles -Absent 'WARNING:'
    Check-Case 'new-format-size-checked' 1 'Size row Tasks: expected 80-120k' { param($c) $newBase + $newTail.Replace('80-120k', '80-130k').Replace('115-180k', '115-190k') } -Files $newTaskFiles

    # New format: the criterion body (trigger → response, Tested in, Evidence or Pending) and the stage Review line
    $reviewLine = '- **Review:** pending'
    $reviewed = '- **Review:** round 1 · no blockers → [review](review.md#s01)'
    $implementedFiles = Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC02' $doneImplemented) }
    Check-Case 'new-criterion-pending-line' 0 'OK: ' { param($c) $newBase.Replace('  Tested in `Tests.Happens`', '  Tested in `Tests.Happens` · Pending: verify in the app') } -Files $newTaskFiles
    Check-Case 'new-criterion-evidence-own-line' 0 'OK: ' { param($c) $newBase.Replace('  Tested in `Tests.Fails` · Evidence: 3 cases OK · commit `abc1234`', "  Tested in ``Tests.Fails```n  Evidence: 3 cases OK · commit ``abc1234``") } -Files $newTaskFiles
    Check-Case 'new-criterion-all-ears-triggers' 0 'OK: ' { param($c) $newBase.Replace('  When something happens', '  While it runs and Where it is enabled and If it fails and When it ends') } -Files $newTaskFiles
    Check-Case 'new-criterion-without-response' 1 'AC01 without «The system must»' { param($c) $newBase.Replace('  When something happens → The system must respond.', '  Something happens and it responds.') } -Files $newTaskFiles
    Check-Case 'new-criterion-response-without-trigger' 1 'AC01 without «The system must»' { param($c) $newBase.Replace('  When something happens → The system must respond.', '  The system must respond.') } -Files $newTaskFiles
    Check-Case 'new-criterion-without-body' 1 'AC01 without «The system must»' { param($c) $newBase.Replace("  When something happens → The system must respond.`n  Tested in ``Tests.Happens```n", '') } -Files $newTaskFiles
    Check-Case 'new-criterion-checked-without-evidence' 1 'AC02 checked without «Evidence»' { param($c) $newBase.Replace(' · Evidence: 3 cases OK · commit `abc1234`', '') } -Files $newTaskFiles
    Check-Case 'new-criterion-checked-with-pending-only' 1 'AC02 checked without «Evidence»' { param($c) $newBase.Replace('Evidence: 3 cases OK', 'Pending: verify in the app') } -Files $newTaskFiles
    Check-Case 'new-criterion-unknown-body-line' 1 'AC01: an indented line' { param($c) $newBase.Replace('  Tested in `Tests.Happens`', "  Tested in ``Tests.Happens```n  Some loose note.") } -Files $newTaskFiles
    Check-Case 'new-criterion-bullet-detail-rejected' 1 'AC01: an indented line' { param($c) $newBase.Replace('  When something happens → The system must respond.', '  - **When:** something happens') } -Files $newTaskFiles
    Check-Case 'new-stage-covers-rejected' 1 'S01 takes no Covers' { param($c) $newBase.Replace($reviewLine, "$reviewLine`n- **Covers:** AC01, AC02") } -Files $newTaskFiles
    Check-Case 'new-stages-after-criteria-rule-not-applied' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles -Absent 'after ## Acceptance criteria'

    Check-Case 'new-review-pending' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles
    Check-Case 'new-review-at-the-end' 0 'OK: ' { param($c) $newBase.Replace($reviewLine, '- **Review:** at the end') + "`n### S02 — Last`n`n- **Review:** pending`n`n- [ ] **AC03 — Third**`n  When it is last → The system must answer.`n" } -Files $newTaskFiles
    Check-Case 'new-review-at-the-end-last-stage' 1 'last stage and cannot carry Review: at the end' { param($c) $newBase.Replace($reviewLine, '- **Review:** at the end') } -Files $newTaskFiles
    Check-Case 'new-review-round-with-link' 0 'OK: ' { param($c) $newBase.Replace($reviewLine, $reviewed) } -Files $implementedFiles -Review "# Review`n`n## S01`n"
    Check-Case 'new-review-round-needs-no-reviewer' 0 'OK: ' { param($c) $newBase.Replace($reviewLine, $reviewed) } -Files $implementedFiles -Review "# Review`n`n## S01`n" -Absent 'without reviewer'
    Check-Case 'new-review-round-result-with-blockers' 0 'OK: ' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 2 · 1 blocker → [review](review.md#s01)') } -Files $implementedFiles -Review "# Review`n`n## S01`n"
    Check-Case 'new-review-round-without-link' 1 'S01 Review must be' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 1 · no blockers') } -Files $implementedFiles
    Check-Case 'new-review-round-with-executors-rejected' 1 'S01 Review must be' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 1 · no blockers → [review](review.md#s01) · Claude · model-b · medium') } -Files $implementedFiles -Review "# Review`n`n## S01`n"
    Check-Case 'new-review-free-text' 1 'S01 Review must be' { param($c) $newBase.Replace($reviewLine, '- **Review:** done') } -Files $newTaskFiles
    Check-Case 'new-review-link-to-log' 1 'S01 Review must be' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 1 · no blockers → [log](log.md)') } -Files $implementedFiles
    Check-Case 'new-review-link-missing-file' 1 'local link does not exist: review-x\.md#s01' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 1 · no blockers → [review](review-x.md#s01)') } -Files $implementedFiles
    Check-Case 'new-review-link-missing-anchor' 1 'link anchor does not exist: review\.md#s09' { param($c) $newBase.Replace($reviewLine, '- **Review:** round 1 · no blockers → [review](review.md#s09)') } -Files $implementedFiles -Review "# Review`n`n## S01`n"
    Check-Case 'new-review-round-task-without-implemented' 1 'T02 of S01 with review and without «Implemented»' { param($c) $newBase.Replace($reviewLine, $reviewed) } -Files $newTaskFiles -Review "# Review`n`n## S01`n"
    Check-Case 'new-review-pending-tasks-without-implemented' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles
    $twoStages = { param($c) $c.Replace('- **Status:** Ready for approval', '- **Status:** Closed').Replace($newStatus, '- **Created · Approved · Closed · Updated:** 2026-10-23 · 2026-10-23 — chat · 2026-10-24 · 2026-10-24').Replace($reviewLine, '- **Review:** at the end') + "`n### S02 — Last`n`n- **Review:** REVIEW`n- **Implemented:** Claude · model-a · medium`n`n- [x] **AC03 — Third**`n  When it is last → The system must answer.`n  Tested in ``Tests.Last`` · Evidence: 1 case OK · commit ``abc1234```n" }
    Check-Case 'new-closed-last-review-done' 0 'OK: ' { param($c) (& $twoStages $newBase).Replace('REVIEW', 'round 1 · no blockers → [review](review.md#s02)') } -Files $implementedFiles -Review "# Review`n`n## S02`n"
    Check-Case 'new-closed-last-review-pending' 1 'Closed plan with Review: at the end in earlier stages' { param($c) (& $twoStages $newBase).Replace('REVIEW', 'pending') } -Files $implementedFiles

    # New format: the task file (Plan with stage and criterion, range-only Estimate, sections, Implemented fields)
    $pendingNoIndex = $newBase.Replace(' · 50k / 40-60k', '')
    Check-Case 'new-task-plan-without-criterion' 1 'T02 Plan must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask ' · S01 · AC02' ' · S01') })
    Check-Case 'new-task-plan-without-stage' 1 'T02 Plan must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask ' · S01 · AC02' ' · AC02') })
    Check-Case 'new-task-plan-wrong-link' 1 'T02 Plan must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '[plan.md](../plan.md)' '[plan](plan.md)') })
    Check-Case 'new-task-plan-other-stage' 1 'T02 Plan says S02 but S01 links it' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask ' · S01 · AC02' ' · S02 · AC02') })
    Check-Case 'new-task-plan-criterion-other-stage-rejected' 1 'T02 Plan names AC03, which belongs to S02, not S01' { param($c) $newBase + "`n### S02 — Other`n`n- [ ] **AC03 — Third**`n  When it is other → The system must answer.`n" } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC03') })
    Check-Case 'new-task-plan-two-criteria' 1 'T02 Plan must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC01 · AC02') })
    Check-Case 'new-task-plan-criterion-valid-no-warning' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles -Absent 'WARNING:'
    Check-Case 'new-task-covers-field-rejected' 1 'T02 takes no Covers' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- **Blocked by:** —`n" "- **Blocked by:** —`n- **Covers:** AC02`n") })
    Check-Case 'new-task-without-skills' 1 'T02 file without field «Skills»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- **Skills:** write-skill`n" '') })
    Check-Case 'new-task-old-skills-field-rejected' 1 'T02 file without field «Skills»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '**Skills:**' '**Skills to load:**') })
    Check-Case 'new-task-without-blocked-by' 1 'T02 file without field «Blocked by»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- **Blocked by:** —`n" '') })
    Check-Case 'new-task-blocked-by-earlier' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '**Blocked by:** —' '**Blocked by:** T01') })
    Check-Case 'new-task-blocked-by-later' 1 'T01 is blocked by T02, which is not earlier' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('**Blocked by:** —', '**Blocked by:** T02') })

    # Model line: optional; format; each piece looked for in the repo's glossary, data model and contracts (warning only)
    $inRepo = 'docs/plans/2026-10-23-fixture'
    $glossaryFile = "# Glossary`n`n| Term | What it is | In code | Avoid |`n|---|---|---|---|`n| **Pedido** | Purchase. | ``Order`` | compra |`n"
    $dataModelFile = "# Data model`n`n## Cliente`n`n| Field | Type |`n|---|---|`n"
    $contractFile = "openapi: 3.0.3`ninfo:`n  description: POST /pedidos creates an order`n"
    $repoDocs = @{ '../../glossary.md' = $glossaryFile; '../../technical-design/data-model.md' = $dataModelFile; '../../contracts/api.yaml' = $contractFile }
    function Add-Model([string] $Model) { return New-NewSecondTask "- **Skills:** write-skill`n" "- **Skills:** write-skill`n- **Model:** $Model`n" }
    function Merge-Model([string] $Model, [hashtable] $Repo = @{}) {
        $files = Merge-NewFiles @{ 'tasks/T02-second.md' = (Add-Model $Model) }
        foreach ($key in $Repo.Keys) { $files[$key] = $Repo[$key] }
        return $files
    }
    Check-Case 'model-absent' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-NewFiles $repoDocs) -Absent 'WARNING:'
    Check-Case 'model-malformed-empty-piece' 1 'T02 Model must be entities separated by commas' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido,, Cliente' $repoDocs)
    Check-Case 'model-malformed-trailing-comma' 1 'T02 Model must be entities separated by commas' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, ' $repoDocs)
    Check-Case 'model-malformed-empty-contracts' 1 'T02 Model must be entities separated by commas' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido · ' $repoDocs)
    Check-Case 'model-malformed-two-separators' 1 'T02 Model must be entities separated by commas' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido · POST /pedidos · GET /pedidos' $repoDocs)
    Check-Case 'model-pieces-found' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, cliente · POST /pedidos' $repoDocs) -Absent 'WARNING:'
    Check-Case 'model-found-by-in-code-column' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'order' $repoDocs) -Absent 'WARNING:'
    Check-Case 'model-entity-not-found-warns' 0 'WARNING: .*T02 Model names «Factura», which is not in' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, Factura' $repoDocs)
    Check-Case 'model-only-the-missing-piece-warns' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, Factura' $repoDocs) -Absent '«Pedido»'
    Check-Case 'model-contract-not-found-warns' 0 'WARNING: .*T02 Model names the contract «DELETE /facturas»' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido · DELETE /facturas' $repoDocs)
    Check-Case 'model-contract-without-contracts-folder-no-warning' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido · DELETE /facturas' @{ '../../glossary.md' = $glossaryFile }) -Absent 'WARNING:'
    Check-Case 'model-technical-design-without-data-model-warns' 0 'WARNING: .*T02 Model names «Pedido»' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido' @{ '../../technical-design/index.md' = "# Technical Design`n" })
    $rulesFile = "# Rules and calculations`n`n## Descuento por volumen`n`nFormula and examples.`n"
    Check-Case 'model-rule-found-in-rules' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, descuento por volumen' ($repoDocs + @{ '../../technical-design/rules.md' = $rulesFile })) -Absent 'WARNING:'
    Check-Case 'model-rule-not-found-warns' 0 'WARNING: .*T02 Model names «Redondeo de IVA», which is not in' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, Redondeo de IVA' ($repoDocs + @{ '../../technical-design/rules.md' = $rulesFile }))
    Check-Case 'model-rule-without-rules-file-warns' 0 'WARNING: .*T02 Model names «Descuento por volumen»' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Descuento por volumen' $repoDocs)
    Check-Case 'model-repo-without-glossary-nor-design-no-warning' 0 'OK: ' { param($c) $newBase } -Folder $inRepo -Files (Merge-Model 'Pedido, Factura · POST /facturas') -Absent 'WARNING:'
    Check-Case 'model-old-format-unaffected' 0 'OK: ' { param($c) Add-IndexTasks $c } -Folder $inRepo -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '**Skills to load:** write-skill' "**Skills to load:** write-skill`n- **Model:** Pedido,, ·") }) -Absent 'WARNING:'
    # New format: Estimate is the range alone
    Check-Case 'new-task-estimate-with-locations-rejected' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · a.ps1') })
    Check-Case 'new-task-estimate-malformed' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '60-40k') })
    Check-Case 'new-task-estimate-missing' 0 'WARNING: .*T02 without «Estimate»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- **Estimate:** 40-60k`n" '') })
    Check-Case 'new-task-estimate-single-value' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '50k') })
    Check-Case 'new-task-estimate-reestimate' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 90-110k (after T01)') })
    Check-Case 'new-task-estimate-reestimate-with-locations-rejected' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 90-110k (after T01) · a.ps1') })
    Check-Case 'new-task-estimate-discovery' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' 'open (discovery) · budget 60k') })
    Check-Case 'new-task-estimate-discovery-with-locations-rejected' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' 'open (discovery) · budget 60k · a.ps1') })
    Check-Case 'new-task-estimate-cap-pending-fails' 1 'T02 Estimate ceiling is 180k, which reaches the 180k task cap' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '150-180k') })
    Check-Case 'new-task-estimate-cap-reestimate-fails' 1 'T02 Estimate ceiling is 200k' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 150-200k (after T01)') })
    Check-Case 'new-task-estimate-cap-done-warns' 0 'WARNING: .*T01 Estimate ceiling is 200k' { param($c) $newBase.Replace(' · 50k / 40-60k', ' · 50k / 150-200k') } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', '150-200k') })
    Check-Case 'new-task-size-sum-uses-estimates' 1 'Size row Tasks: expected 90-120k' { param($c) $newBase + $newTail } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '50-60k') })

    # The correction part of an Estimate (`· correction <lo>-<hi>k`), in both formats
    $correctionTail = $newTail.Replace('| Tasks | 80-120k |', '| Tasks | 90-140k |').Replace('| Total | 115-180k |', '| Total | 125-200k |')
    Check-Case 'new-task-estimate-correction' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 10-20k') })
    Check-Case 'new-task-estimate-reestimate-correction' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 90-110k (after T01) · correction 10-20k') })
    Check-Case 'new-task-estimate-correction-inverted' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 20-10k') })
    Check-Case 'new-task-estimate-correction-without-unit' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 10-20') })
    Check-Case 'new-task-estimate-correction-with-locations-rejected' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 10-20k · a.ps1') })
    Check-Case 'new-task-estimate-correction-cap-pending-fails' 1 'T02 Estimate ceiling is 180k, which reaches the 180k task cap' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 100-180k') })
    Check-Case 'new-task-estimate-correction-cap-done-warns' 0 'WARNING: .*T01 Estimate ceiling is 180k' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', '40-60k · correction 100-180k') })
    Check-Case 'new-task-estimate-correction-parts-under-cap-ok' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '100-150k · correction 100-150k') })
    Check-Case 'new-task-size-sum-includes-correction' 1 'Size row Tasks: expected 90-140k' { param($c) $newBase + $newTail } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 10-20k') })
    Check-Case 'new-task-size-sum-with-correction-ok' 0 'OK: ' { param($c) $newBase + $correctionTail } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k · correction 10-20k') })
    Check-Case 'estimate-correction-with-locations' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k · correction 10-20k · a.ps1') })
    Check-Case 'estimate-correction-inverted' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k · correction 20-10k · a.ps1') })
    Check-Case 'estimate-correction-malformed' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k · correction soon · a.ps1') })
    Check-Case 'cap-pending-correction-fails' 1 'T02 Estimate ceiling is 180k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k · correction 100-180k · a.ps1') })
    Check-Case 'size-inline-tasks-include-correction' 1 'Size row Tasks: expected 90-140k' { param($c) Add-Size (Add-Tasks $c).Replace('40-60k · b.ps1', '40-60k · correction 10-20k · b.ps1') '80-120k' '20-30k' '10-20k' '5-10k' '115-180k' }

    # New format: sections of the task file
    Check-Case 'new-task-assignment-instead-of-goal' 1 'T02 file needs exactly one ## Goal section' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '## Goal' '## Assignment') })
    Check-Case 'new-task-without-where' 1 'T02 file needs exactly one ## Where section' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "## Where`n`n- ``a.ps1`` — the change`n`n" '') })
    Check-Case 'new-task-without-done-when' 1 'T02 file needs exactly one ## Done when section' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "## Done when`n`n- The tests pass`n`n" '') })
    Check-Case 'new-task-without-notes' 1 'T02 file needs exactly one ## Notes section' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "## Notes`n`n—`n" '') })
    Check-Case 'new-task-repeated-section' 1 'T02 file needs exactly one ## Notes section' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "## Notes`n`n—`n" "## Notes`n`n—`n`n## Notes`n`n—`n") })
    Check-Case 'new-task-empty-goal' 1 'T02 ## Goal is empty' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- Do it.`n" '') })
    Check-Case 'new-task-empty-where' 1 'T02 ## Where is empty' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- ``a.ps1`` — the change`n" '') })
    Check-Case 'new-task-where-not-a-list' 1 'T02 ## Where is a list of locations' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '- `a.ps1` — the change' 'Touch a.ps1') })
    Check-Case 'new-task-empty-done-when' 1 'T02 ## Done when is empty' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask "- The tests pass`n" '') })
    Check-Case 'new-task-done-when-not-a-list' 1 'T02 ## Done when is a list' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '- The tests pass' 'The tests pass') })
    Check-Case 'new-task-old-assignment-still-valid-in-old-plans' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files $taskFiles

    # New format: Implemented, and the index line against the file
    $fieldsOnly = { param($tokens) "- **Executor:** Claude · model-a · medium`n- **Commit:** ``abc1234```n- **Tokens:** $tokens`n- **Locations:** 0 outside, 0 wrong" }
    Check-Case 'new-implemented-pending-dash' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles
    Check-Case 'new-implemented-done-dash' 1 'T01 checked without «Implemented»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01') })
    Check-Case 'new-implemented-free-text-rejected' 1 'T01 Implemented takes the fields' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' 'Claude · model-a · medium') })
    foreach ($field in @('Executor', 'Commit', 'Tokens', 'Locations')) {
        $withoutField = ($doneImplemented -split "`n" | Where-Object { $_ -notmatch "^- \*\*${field}:" }) -join "`n"
        Check-Case "new-implemented-without-$($field.ToLower())" 1 "T01 Implemented without «$field»" { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $withoutField) })
    }
    Check-Case 'new-implemented-unknown-field' 1 'T01 Implemented has the unknown field «Duration»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' ($doneImplemented + "`n- **Duration:** 3 h")) })
    Check-Case 'new-implemented-repeated-field' 1 'T01 Implemented repeats «Tokens»' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' ($doneImplemented + "`n- **Tokens:** 60k")) })
    Check-Case 'new-implemented-tokens-malformed' 1 'T01 Implemented Tokens must be <n>k' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' (& $fieldsOnly '50')) })
    Check-Case 'new-implemented-tokens-range-rejected' 1 'T01 Implemented Tokens must be <n>k' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' (& $fieldsOnly '40-60k')) })
    foreach ($time in @('48s', '3m 12s', '1h 05m', '3m 12s · resumed', '—')) {
        Check-Case "new-implemented-time-valid-$($time -replace '\W', '')" 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' ($doneImplemented + "`n- **Time:** $time")) })
    }
    foreach ($time in @('48', '3m 2s', '1h 5m', '3 min', '48s resumed')) {
        Check-Case "new-implemented-time-malformed-$($time -replace '\W', '')" 1 'T01 Implemented Time must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' ($doneImplemented + "`n- **Time:** $time")) })
    }
    Check-Case 'new-implemented-pending-with-fields' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewTaskFile 'T02' 'AC02' $doneImplemented) })
    Check-Case 'new-index-real-equals-tokens' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles
    Check-Case 'new-index-real-equals-tokens-thousands' 0 'OK: ' { param($c) $newBase.Replace('50k / 40-60k', '1.050k / 40-60k') } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' (& $fieldsOnly '1,050k')) })
    Check-Case 'new-index-real-differs-from-tokens' 1 'T01 index real is 50k but Implemented Tokens is 74k' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' (& $fieldsOnly '74k')) })
    Check-Case 'new-index-estimate-differs-from-file' 1 'T01 index estimate is 40-70k but Estimate is 40-60k' { param($c) $newBase.Replace('50k / 40-60k', '50k / 40-70k') } -Files $newTaskFiles
    Check-Case 'new-index-estimate-is-original-of-reestimate' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', '40-60k → 90-110k (after T02)') })
    Check-Case 'new-index-estimate-of-reestimate-rejected' 1 'T01 index estimate is 90-110k but Estimate is 40-60k' { param($c) $newBase.Replace('50k / 40-60k', '50k / 90-110k') } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', '40-60k → 90-110k (after T02)') })
    Check-Case 'new-index-estimate-discovery-budget' 0 'OK: ' { param($c) $newBase.Replace('50k / 40-60k', '50k / 60k') } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' $doneImplemented).Replace('40-60k', 'open (discovery) · budget 60k') })
    Check-Case 'new-index-done-without-suffix-skips-comparison' 0 'OK: ' { param($c) $pendingNoIndex } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (New-NewTaskFile 'T01' 'AC01' (& $fieldsOnly '74k')) })

    # Lessons in ## Notes that name pending tasks (both formats): the named task needs `(after TNN)` of the lesson's task
    function Add-Lesson([string] $TaskFile, [string] $Lesson) {
        return $TaskFile.Replace("## Notes`n`n—", "## Notes`n`n$Lesson")
    }
    $lessonToSecond = 'Lesson: the checker was slower than planned → T02'
    $oldDone = (New-TaskFile 'T01' 'AC01' 'Claude · model-a · medium')
    $newDone = (New-NewTaskFile 'T01' 'AC01' $doneImplemented)
    Check-Case 'lesson-names-pending-without-reestimate-warns' 0 'WARNING: .*T01 has a lesson that applies to T02, which is pending and has no \(after T01\) in its Estimate' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone $lessonToSecond) })
    Check-Case 'lesson-names-pending-reestimated-no-warning' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone $lessonToSecond); 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) · a.ps1') }) -Absent 'WARNING:'
    Check-Case 'lesson-reestimate-of-another-task-warns' 0 'WARNING: .*T01 has a lesson that applies to T02' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone $lessonToSecond); 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T09) · a.ps1') })
    Check-Case 'lesson-names-done-task-no-warning' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (Add-Lesson (New-TaskFile 'T02' 'AC02') 'Lesson: a done task was fine → T01') }) -Absent 'WARNING:'
    Check-Case 'lesson-without-tasks-no-warning' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: the budget was tight') }) -Absent 'WARNING:'
    Check-Case 'lesson-unknown-task-warns' 0 'WARNING: .*T01 has a lesson that names T09, which is not in the plan' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T09') })
    Check-Case 'lesson-several-tasks-warns-each-pending' 0 'WARNING: .*T01 has a lesson that applies to T03' { param($c) (Add-IndexTasks $c).Replace('  - [ ] [T02 — Second](tasks/T02-second.md)', "  - [ ] [T02 — Second](tasks/T02-second.md)`n  - [ ] [T03 — Third](tasks/T03-third.md)") } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T02, T03'); 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) · a.ps1'); 'tasks/T03-third.md' = (New-TaskFile 'T03' 'AC02') })
    Check-Case 'lesson-in-list-item-is-read' 0 'WARNING: .*T01 has a lesson that applies to T02' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone '- Lesson: the checker was slower than planned → T02') })
    Check-Case 'lesson-outside-notes-is-ignored' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = $oldDone.Replace("Do it.", "Lesson: not in notes → T02") }) -Absent 'WARNING:'
    Check-Case 'new-lesson-names-pending-without-reestimate-warns' 0 'WARNING: .*T01 has a lesson that applies to T02, which is pending and has no \(after T01\) in its Estimate' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone $lessonToSecond) })
    Check-Case 'new-lesson-names-pending-reestimated-no-warning' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone $lessonToSecond); 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 70-90k (after T01) · correction 10-20k') }) -Absent 'WARNING:'
    Check-Case 'new-lesson-names-done-task-no-warning' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (Add-Lesson (New-NewTaskFile 'T02' 'AC02') 'Lesson: a done task was fine → T01') }) -Absent 'WARNING:'
    Check-Case 'new-lesson-without-tasks-no-warning' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone 'Lesson: the budget was tight') }) -Absent 'WARNING:'
    Check-Case 'new-lesson-unknown-task-warns' 0 'WARNING: .*T01 has a lesson that names T09, which is not in the plan' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone 'Lesson: it grew → T09') })

    # «What changed in the model»: required in the summary of a new-format plan, optional in an old-format one
    $modelSection = "## What changed in the model`n`nNone.`n`n"
    $summaryWithModel = $summary.Replace("## Surprises and lessons`n", $modelSection + "## Surprises and lessons`n")
    Check-Case 'new-summary-with-model-section' 0 'OK: ' { param($c) $newBase } -Files $newTaskFiles -Summary $summaryWithModel -Absent 'WARNING:'
    Check-Case 'new-summary-without-model-section' 1 'template ## titles, in order: .*What changed in the model' { param($c) $newBase } -Files $newTaskFiles -Summary $summary
    Check-Case 'new-summary-model-section-renamed' 1 'template ## titles' { param($c) $newBase } -Files $newTaskFiles -Summary $summaryWithModel.Replace('## What changed in the model', '## Model changes')
    Check-Case 'new-summary-model-section-before-contract-changes' 1 'template ## titles' { param($c) $newBase } -Files $newTaskFiles -Summary $summary.Replace("## Contract changes`n", $modelSection + "## Contract changes`n")
    Check-Case 'new-summary-model-section-last' 1 'template ## titles' { param($c) $newBase } -Files $newTaskFiles -Summary ($summary + $modelSection)
    Check-Case 'new-summary-from-template' 1 'template comment' { param($c) $newBase } -Files $newTaskFiles -Summary $template
    Check-Case 'old-summary-without-model-section-valid' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files $taskFiles -Summary $summary -Absent 'WARNING:'
    Check-Case 'old-summary-with-model-section-valid' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files $taskFiles -Summary $summaryWithModel -Absent 'WARNING:'
    Check-Case 'old-summary-model-section-misplaced' 1 'template ## titles' { param($c) Add-IndexTasks $c } -Files $taskFiles -Summary ($summary + $modelSection)
    # F01: the format is detected outside code blocks
    $fencedHeading = "``````text`n## Acceptance criteria`n``````"
    Check-Case 'new-format-heading-in-code-block-stays-new' 0 'OK: ' { param($c) $newBase.Replace('- One component.', "- One component.`n`n$fencedHeading") } -Files $newTaskFiles -Absent 'WARNING:'

    # F02: the polish task names `polish` in Plan instead of a criterion
    $polishTask = (New-NewTaskFile 'T02' 'AC02').Replace('S01 · AC02', 'S01 · polish')
    Check-Case 'new-task-plan-polish' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = $polishTask }) -Absent 'WARNING:'
    Check-Case 'new-task-plan-polish-wrong-stage' 1 'T02 Plan says S09 but S01 links it' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = $polishTask.Replace('S01', 'S09') })
    Check-Case 'new-task-plan-unknown-word-rejected' 1 'T02 Plan must be' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = $polishTask.Replace('polish', 'cleanup') })

    # F06: ` · correction` is looked for only after the range or the re-estimate
    Check-Case 'estimate-locations-mention-correction' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k · a.ps1 · correction loop in b.ps1') })

    # F07: ranges in the lesson arrow, and a warning for an arrow that is not a task list
    $threeTasks = { param($c) (Add-IndexTasks $c).Replace('  - [ ] [T02 — Second](tasks/T02-second.md)', "  - [ ] [T02 — Second](tasks/T02-second.md)`n  - [ ] [T03 — Third](tasks/T03-third.md)") }
    Check-Case 'lesson-range-names-each-task' 0 'WARNING: .*T01 has a lesson that applies to T03' $threeTasks -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T02-T03'); 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) · a.ps1'); 'tasks/T03-third.md' = (New-TaskFile 'T03' 'AC02') })
    Check-Case 'lesson-range-mixed-with-list' 0 'WARNING: .*T01 has a lesson that names T09, which is not in the plan' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T02, T08-T09'); 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) · a.ps1') })
    Check-Case 'lesson-arrow-with-y-warns' 0 'WARNING: .*T01 has a lesson whose arrow does not end in a list of tasks' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T02 y T03') })
    Check-Case 'lesson-arrow-with-final-period-is-read' 0 'WARNING: .*T01 has a lesson that applies to T02' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: it grew → T02.') })
    Check-Case 'lesson-arrow-to-prose-no-warning' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T01-first.md' = (Add-Lesson $oldDone 'Lesson: 40k → 70k when the checker grew') }) -Absent 'WARNING:'
    Check-Case 'new-lesson-arrow-unreadable-warns' 0 'WARNING: .*T01 has a lesson whose arrow does not end in a list of tasks' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone 'Lesson: it grew → T02 y T03') })

    # F08: chained re-estimates, in both formats
    Check-Case 'estimate-chained-reestimates' 0 'OK: ' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) → 90-110k (after T03) · correction 10-20k · a.ps1') })
    Check-Case 'estimate-chained-second-malformed' 1 'T02 Estimate is malformed' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) → 110-90k (after T03) · a.ps1') })
    Check-Case 'cap-pending-chained-last-fails' 1 'T02 Estimate ceiling is 250k, which reaches the 180k task cap' { param($c) Add-IndexTasks $c } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) → 200-250k (after T03) · a.ps1') })
    Check-Case 'size-uses-first-range-of-chain' 0 'OK: ' { param($c) Add-Size (Add-IndexTasks $c) '80-120k' '20-30k' '10-20k' '5-10k' '115-180k' } -Files (Merge-Files @{ 'tasks/T02-second.md' = (New-SecondTask '40-60k · a.ps1' '40-60k → 70-90k (after T01) → 90-110k (after T03) · a.ps1') })
    Check-Case 'new-task-estimate-chained-reestimates' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 70-90k (after T01) → 90-110k (after T03) · correction 10-20k') })
    Check-Case 'new-task-estimate-chained-with-locations-rejected' 1 'T02 Estimate is malformed' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 70-90k (after T01) → 90-110k (after T03) · a.ps1') })
    Check-Case 'new-lesson-second-after-in-chain-no-warning' 0 'OK: ' { param($c) $newBase } -Files (Merge-NewFiles @{ 'tasks/T01-first.md' = (Add-Lesson $newDone $lessonToSecond); 'tasks/T02-second.md' = (New-NewSecondTask '40-60k' '40-60k → 70-90k (after T09) → 90-110k (after T01)') }) -Absent 'WARNING:'

    Test-GlossaryCoverage

    Write-Output "OK: $passed scenarios; the checker does not modify plans."
}
finally {
    $resolved = [IO.Path]::GetFullPath($fixtureRoot)
    if ((Split-Path -Parent $resolved).TrimEnd('\', '/') -ne $tempBase.TrimEnd('\', '/') -or (Split-Path -Leaf $resolved) -notmatch '^plan-check-[0-9a-f]{32}$') { throw 'Unexpected cleanup target.' }
    if (Test-Path -LiteralPath $resolved) { Remove-Item -LiteralPath $resolved -Recurse -Force }
}
