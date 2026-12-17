#requires -Version 5.1
<#
.SYNOPSIS
Validates the structure of one or more plans without modifying files.
Usage: powershell -NoProfile -File check_plan.ps1 <project>\docs\plans\2026-11-03-description
Accepts the plan folder or its plan.md. Exit code: 0 valid, 1 with errors, 2 not evaluable.
Two plan formats are valid: the old one (has ## Acceptance criteria) and the new one (compact Status, criteria inside each stage, no Acceptance criteria section); the old one keeps every rule it had.
Warns (WARNING, exit code unchanged) about a Closed plan without summary.md, tasks without Estimate and lessons (Lesson: ... → TNN in a task file's Notes) that name an unknown task or a pending one not re-estimated (after TNN), or whose closing arrow is not a list of tasks; in the old format also about stages whose Covers lists more than 6 distinct criteria and tasks with more than one criterion in Covers.
Task files are also checked for Blocked by (earlier tasks), Estimate format, Plan stage and template leftovers; in the new format also the criterion in Plan, the sections and the Implemented fields, and the index line (real, estimate) against the file; the optional Model line (format; WARNING for a piece missing from the repo's glossary, data model, rules or contracts); a ## Size table is checked against the task estimates (Tasks) and its own rows (Total).
If the folder has summary.md, checks its fixed titles and that no template leftovers remain; the section 'What changed in the model' is required only when the plan is in the new format (an old-format plan accepts the summary with or without it).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Paths
)

$ErrorActionPreference = 'Stop'
$fields = @('Status', 'Type', 'Risk', 'Created', 'Approved', 'Closed', 'Updated')
$types = @('BUG', 'FEATURE', 'CHANGE', 'REFACTOR', 'TEST', 'CI', 'DOCS', 'CHORE')
$risks = @('Low', 'Moderate', 'Critical')
$modes = @('Minimal plan', 'One pass', 'Staged')
# New format: Status carries combined lines; the old per-field lines and Orchestrator, Log and Review do not belong to it.
$newStatusKeys = @('Status', 'Type · Risk · Mode', 'Created · Approved · Closed · Updated', 'Origin', 'Summary')
$newSectionOrder = @('Status', 'Problem', 'Solution', 'Decisions', 'Stages', 'Size', 'Risks', 'Out of scope')
$fieldOutside = '^\s*-\s+\*\*(' + ($fields -join '|') + '):\*\*'
$summaryTitles = @('What was done', 'Decisions', 'Discarded', 'Contract changes', 'Surprises and lessons', 'Accepted limits', 'Left for other work', 'How it went')
$summaryTitlesWithModel = @('What was done', 'Decisions', 'Discarded', 'Contract changes', 'What changed in the model', 'Surprises and lessons', 'Accepted limits', 'Left for other work', 'How it went')
$hasErrors = $false

function Test-IsoDate([string] $Value) {
    $parsed = [datetime]::MinValue
    return [datetime]::TryParseExact($Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$parsed)
}

# The ## titles of summary.md are fixed and ordered so the summaries of all plans can be compared.
function Get-SummaryProblems([string] $Path, [bool] $IsNew) {
    $found = New-Object 'System.Collections.Generic.List[string]'
    $titles = New-Object 'System.Collections.Generic.List[string]'
    $source = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    $fence = $null
    $n = 0
    foreach ($line in [regex]::Split(($source -replace "`r`n?", "`n"), "`n")) {
        $n++
        $marker = [regex]::Match($line, '^\s*(`{3,}|~{3,})(.*)$')
        if ($marker.Success) {
            $token = $marker.Groups[1].Value
            if ($null -eq $fence) { $fence = $token }
            elseif ($token[0] -eq $fence[0] -and $token.Length -ge $fence.Length -and [string]::IsNullOrWhiteSpace($marker.Groups[2].Value)) { $fence = $null }
            continue
        }
        if ($null -ne $fence) { continue }
        if ($line -match '<!--') { $found.Add("summary.md line ${n}: template comment left in place") }
        $noCode = [regex]::Replace($line, '`[^`]*`', '')
        foreach ($tag in [regex]::Matches($noCode, '<[^>\s][^>]*>')) {
            if ($tag.Value -notmatch '^</?(details|summary|br)\b') { $found.Add("summary.md line ${n}: unfilled placeholder: $($tag.Value)") }
        }
        if ($line -match '^##\s+(.+?)\s*#*\s*$') { $titles.Add($matches[1]) }
    }
    $expected = if ($IsNew) { $script:summaryTitlesWithModel } else { $script:summaryTitles }
    $withModelInOldPlan = -not $IsNew -and ($titles -join '|') -ceq ($script:summaryTitlesWithModel -join '|')
    if (($titles -join '|') -cne ($expected -join '|') -and -not $withModelInOldPlan) {
        $found.Add("summary.md requires the template ## titles, in order: $($expected -join ', ')")
    }
    return $found
}

# Anchors of a Markdown file as GitHub builds them: lowercase, punctuation dropped, spaces to hyphens,
# repeated headings suffixed -1, -2. Headings inside code fences do not count.
$anchorCache = @{}
function Get-HeadingAnchors([string] $Path) {
    if ($script:anchorCache.ContainsKey($Path)) { return $script:anchorCache[$Path] }
    $anchors = New-Object 'System.Collections.Generic.HashSet[string]'
    $seen = @{}
    $source = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    $fence = $null
    foreach ($line in [regex]::Split(($source -replace "`r`n?", "`n"), "`n")) {
        $marker = [regex]::Match($line, '^\s*(`{3,}|~{3,})(.*)$')
        if ($marker.Success) {
            $token = $marker.Groups[1].Value
            if ($null -eq $fence) { $fence = $token }
            elseif ($token[0] -eq $fence[0] -and $token.Length -ge $fence.Length -and [string]::IsNullOrWhiteSpace($marker.Groups[2].Value)) { $fence = $null }
            continue
        }
        if ($null -ne $fence) { continue }
        $heading = [regex]::Match($line, '^#{1,6}\s+(.+?)\s*#*\s*$')
        if (-not $heading.Success) { continue }
        $slug = ([regex]::Replace($heading.Groups[1].Value.ToLowerInvariant(), '[^\p{L}\p{N}_\- ]', '')) -replace ' ', '-'
        if ($seen.ContainsKey($slug)) {
            $seen[$slug]++
            [void]$anchors.Add("$slug-$($seen[$slug])")
        }
        else {
            $seen[$slug] = 0
            [void]$anchors.Add($slug)
        }
    }
    $script:anchorCache[$Path] = $anchors
    return $anchors
}

# Numbers in k: plain (100) or with a thousands separator, dot or comma, in groups of 3 (1.165, 1,165). Only the k unit exists: a decimal (1.5k) or M is malformed.
$numPattern = '(?:\d{1,3}(?:[.,]\d{3})+|\d+)'
function ConvertTo-Thousands([string] $Text) { return [int]($Text -replace '[.,]', '') }

# A whole text that is a range `<lo>-<hi>k` or `<n>k`; returns @{ Lo; Hi } or $null when malformed or lo > hi.
function Get-Range([string] $Text) {
    $m = [regex]::Match($Text, "^(?<lo>$script:numPattern)(?:-(?<hi>$script:numPattern))?k$")
    if (-not $m.Success) { return $null }
    $lo = ConvertTo-Thousands $m.Groups['lo'].Value
    $hi = if ($m.Groups['hi'].Success) { ConvertTo-Thousands $m.Groups['hi'].Value } else { $lo }
    if ($lo -gt $hi) { return $null }
    return @{ Lo = $lo; Hi = $hi }
}

# Estimate of a task: `<lo>-<hi>k · locations`, optionally `<lo>-<hi>k → <lo>-<hi>k (after TNN) → <lo>-<hi>k (after TNN) … · correction <lo>-<hi>k · locations`, or `open (discovery) · budget <N>k`.
# The re-estimates chain, one arrow each. Only a suffix that starts with `correction` right after the range or the chain is parsed (the correction round, estimated apart); any other suffix is the old format's locations.
# Returns the ORIGINAL range (before any arrow; a discovery task counts its budget at both ends) or $null when malformed.
$reestimatePattern = ' → \S+?k \(after T\d+\)'
function Get-EstimateRange([string] $Text) {
    $discovery = [regex]::Match($Text, "^open \(discovery\) · budget (?<n>$script:numPattern)k(?: · .+)?$")
    if ($discovery.Success) {
        $budget = ConvertTo-Thousands $discovery.Groups['n'].Value
        return @{ Lo = $budget; Hi = $budget }
    }
    $arrow = [regex]::Match($Text, "^(?<first>\S+?k)(?<chain>(?:$script:reestimatePattern)*)(?<tail>(?: · .+)?)$")
    if (-not $arrow.Success) { return $null }
    foreach ($step in [regex]::Matches($arrow.Groups['chain'].Value, '→ (?<range>\S+?k) \(after T\d+\)')) {
        if ($null -eq (Get-Range $step.Groups['range'].Value)) { return $null }
    }
    if ($arrow.Groups['tail'].Value -cmatch '^ · correction' -and $null -eq (Get-EstimateCorrection $Text)) { return $null }
    return Get-Range $arrow.Groups['first'].Value
}

# The correction part of an Estimate (`· correction <lo>-<hi>k`) as @{ Lo; Hi }; $null when absent or malformed.
function Get-EstimateCorrection([string] $Text) {
    $m = [regex]::Match($Text, "^\S+?k(?:$script:reestimatePattern)* · correction (?<correction>\S+?k)(?: · .+)?$")
    if (-not $m.Success) { return $null }
    return Get-Range $m.Groups['correction'].Value
}

# New-format Estimate: the range alone, `<lo>-<hi>k` with optional chained `→ <lo>-<hi>k (after TNN)` and `· correction <lo>-<hi>k`, or `open (discovery) · budget <N>k`; no locations after it.
function Test-RangeOnlyEstimate([string] $Text) {
    if ($null -eq (Get-EstimateRange $Text)) { return $false }
    return $Text -cmatch "^(?:open \(discovery\) · budget $script:numPattern" + "k|\S+?k(?:$script:reestimatePattern)*(?: · correction \S+?k)?)$"
}

# Highest ceiling of an Estimate in k: the original upper end, each re-estimated one after an arrow, the correction's or the discovery budget (each part against the cap on its own); $null when malformed.
$taskCapK = 180
function Get-EstimateCeiling([string] $Text) {
    $original = Get-EstimateRange $Text
    if ($null -eq $original) { return $null }
    $ceiling = $original.Hi
    foreach ($reestimate in [regex]::Matches($Text, '→ (?<range>\S+?k) \(after T\d+\)')) {
        $ceiling = [Math]::Max($ceiling, (Get-Range $reestimate.Groups['range'].Value).Hi)
    }
    $correction = Get-EstimateCorrection $Text
    if ($null -ne $correction) { $ceiling = [Math]::Max($ceiling, $correction.Hi) }
    return $ceiling
}

# The tasks a lesson names: a closing `→ T46, T47`, with ranges (`T50-T57` is every task from T50 to T57) and an optional final period.
# An arrow whose text starts with a task ID but is not such a list (`→ T46 y T47`) comes back as Unreadable; an arrow to prose names no tasks.
function Get-LessonTasks([string] $Line) {
    $result = @{ Ids = @(); Unreadable = $null }
    $arrow = [regex]::Match($Line, '→(?<tail>[^→]*)$')
    if (-not $arrow.Success) { return $result }
    $tail = $arrow.Groups['tail'].Value.Trim()
    if ($tail -cnotmatch '^T\d') { return $result }
    $item = 'T\d+(?:\s*-\s*T\d+)?'
    if ($tail -cnotmatch "^$item(?:\s*,\s*$item)*\.?$") { $result.Unreadable = $tail; return $result }
    $ids = New-Object 'System.Collections.Generic.List[string]'
    foreach ($part in ($tail.TrimEnd('.') -split '\s*,\s*')) {
        $bounds = [regex]::Matches($part, '\d+')
        $first = [int]$bounds[0].Value
        $last = if ($bounds.Count -gt 1) { [int]$bounds[1].Value } else { $first }
        if ($last -lt $first) { $result.Unreadable = $tail; $result.Ids = @(); return $result }
        foreach ($number in $first..$last) { $ids.Add('T{0:D2}' -f $number) }
    }
    $result.Ids = $ids.ToArray()
    return $result
}

# A task file (tasks/TNN-<slug>.md): H1, header fields before the first ##, ## sections, the content of ## Implemented and the lessons of ## Notes.
# A lesson is a `Lesson: <text>` line (also as a list item); a closing `→ T46, T47` or `→ T46-T47` names the tasks it applies to.
# Leftovers: lines with the template's rules comment or a <placeholder> outside code.
function Get-TaskFileData([string] $Path) {
    $data = @{ H1 = $null; H1Count = 0; Fields = @{}; Sections = New-Object 'System.Collections.Generic.List[string]'; SectionLines = @{}; Implemented = ''; Lessons = New-Object 'System.Collections.Generic.List[string[]]'; UnreadableLessons = New-Object 'System.Collections.Generic.List[string]'; Leftovers = New-Object 'System.Collections.Generic.List[string]' }
    $source = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    $fence = $null
    $section = ''
    $n = 0
    foreach ($line in [regex]::Split(($source -replace "`r`n?", "`n"), "`n")) {
        $n++
        $marker = [regex]::Match($line, '^\s*(`{3,}|~{3,})(.*)$')
        if ($marker.Success) {
            $token = $marker.Groups[1].Value
            if ($null -eq $fence) { $fence = $token }
            elseif ($token[0] -eq $fence[0] -and $token.Length -ge $fence.Length -and [string]::IsNullOrWhiteSpace($marker.Groups[2].Value)) { $fence = $null }
            continue
        }
        if ($null -ne $fence) { continue }
        if ($line -match '<!--') { $data.Leftovers.Add("line ${n}: template comment left in place") }
        foreach ($tag in [regex]::Matches([regex]::Replace($line, '`[^`]*`', ''), '<[^>\s][^>]*>')) {
            if ($tag.Value -notmatch '^</?(details|summary|br)\b') { $data.Leftovers.Add("line ${n}: unfilled placeholder: $($tag.Value)") }
        }
        $heading = [regex]::Match($line, '^(#{1,6})\s+(.+?)\s*#*\s*$')
        if ($heading.Success) {
            if ($heading.Groups[1].Value.Length -eq 1) { $data.H1Count++; if ($null -eq $data.H1) { $data.H1 = $heading.Groups[2].Value }; $section = '' }
            elseif ($heading.Groups[1].Value.Length -eq 2) { $section = $heading.Groups[2].Value; $data.Sections.Add($section) }
            continue
        }
        if ($section -eq '') {
            $field = [regex]::Match($line, '^- \*\*([^*:]+):\*\*\s*(.*)$')
            if ($field.Success) { $data.Fields[$field.Groups[1].Value] = $field.Groups[2].Value.Trim() }
        }
        elseif ($line.Trim().Length -gt 0) {
            if (-not $data.SectionLines.ContainsKey($section)) { $data.SectionLines[$section] = New-Object 'System.Collections.Generic.List[string]' }
            $data.SectionLines[$section].Add($line)
            if ($section -ceq 'Implemented') { $data.Implemented = ($data.Implemented + ' ' + $line.Trim()).Trim() }
            if ($section -ceq 'Notes' -and $line -cmatch '^\s*(?:[-*]\s+)?Lesson:') {
                $lesson = Get-LessonTasks $line
                $data.Lessons.Add($lesson.Ids)
                if ($null -ne $lesson.Unreadable) { $data.UnreadableLessons.Add($lesson.Unreadable) }
            }
        }
    }
    return $data
}

# Problems of a new-format task file's ## Implemented: `—` while pending, or the four fields, each once.
$implementedFields = @('Executor', 'Commit', 'Tokens', 'Locations')
$optionalImplementedFields = @('Time')
function Get-ImplementedProblems([string[]] $Lines, [string] $Prefix) {
    $found = New-Object 'System.Collections.Generic.List[string]'
    $seen = @{}
    foreach ($text in $Lines) {
        $field = [regex]::Match($text, '^- \*\*([^*:]+):\*\*\s*(\S.*)$')
        if (-not $field.Success) { $found.Add("$Prefix Implemented takes the fields - **Executor:** …, - **Commit:** …, - **Tokens:** <n>k, - **Locations:** … (or — while pending); found: $text"); continue }
        $name = $field.Groups[1].Value
        if ($name -cnotin $script:implementedFields -and $name -cnotin $script:optionalImplementedFields) { $found.Add("$Prefix Implemented has the unknown field «$name»"); continue }
        if ($seen.ContainsKey($name)) { $found.Add("$Prefix Implemented repeats «$name»"); continue }
        $seen[$name] = $field.Groups[2].Value.Trim()
    }
    foreach ($name in $script:implementedFields) {
        if (-not $seen.ContainsKey($name) -and $found.Count -eq 0) { $found.Add("$Prefix Implemented without «$name»") }
    }
    if ($seen.ContainsKey('Tokens') -and $seen['Tokens'] -cnotmatch "^$($script:numPattern)k$") { $found.Add("$Prefix Implemented Tokens must be <n>k; found: $($seen['Tokens'])") }
    # Time is optional: `48s`, `3m 12s` or `1h 05m`, optionally followed by ` · resumed`; `—` for a trivial change by the orchestrator.
    if ($seen.ContainsKey('Time') -and $seen['Time'] -cnotmatch '^(?:(?:\d+s|\d+m \d{2}s|\d+h \d{2}m)(?: · resumed)?|—)$') { $found.Add("$Prefix Implemented Time must be 48s, 3m 12s or 1h 05m (then · resumed if resumed) or —; found: $($seen['Time'])") }
    return @{ Problems = $found; Fields = $seen }
}

# What the repo documents, to look for the pieces of a task's Model line. Null when the repo has neither
# docs/glossary.md nor docs/technical-design/ (the check is then skipped). Names are lowercase.
# Entities: the Term and In code cells of the glossary table, and the headings of data-model.md and rules.md (rules are named like entities).
# Contracts: the text of every file under docs/contracts/ (null if the folder does not exist).
function Get-ModelKnowledge([string] $RepoRoot) {
    $glossary = Join-Path $RepoRoot 'docs/glossary.md'
    $design = Join-Path $RepoRoot 'docs/technical-design'
    $contracts = Join-Path $RepoRoot 'docs/contracts'
    if (-not ([IO.File]::Exists($glossary) -or [IO.Directory]::Exists($design))) { return $null }
    $entities = New-Object 'System.Collections.Generic.HashSet[string]'
    if ([IO.File]::Exists($glossary)) {
        foreach ($line in [IO.File]::ReadAllLines($glossary, [Text.Encoding]::UTF8)) {
            if ($line -notmatch '^\s*\|') { continue }
            $cells = @($line.Trim().Trim('|') -split '\|')
            $names = @($cells[0]) + $(if ($cells.Count -gt 2) { @($cells[2] -split ',') } else { @() })
            foreach ($name in $names) { [void]$entities.Add(($name -replace '[*`]', '').Trim().ToLowerInvariant()) }
        }
    }
    $dataModel = Join-Path $design 'data-model.md'
    if ([IO.File]::Exists($dataModel)) {
        foreach ($line in [IO.File]::ReadAllLines($dataModel, [Text.Encoding]::UTF8)) {
            $heading = [regex]::Match($line, '^#{1,6}\s+(.+?)\s*#*\s*$')
            if ($heading.Success) { [void]$entities.Add(($heading.Groups[1].Value -replace '[*`]', '').Trim().ToLowerInvariant()) }
        }
    }
    $rules = Join-Path $design 'rules.md'
    if ([IO.File]::Exists($rules)) {
        foreach ($line in [IO.File]::ReadAllLines($rules, [Text.Encoding]::UTF8)) {
            $heading = [regex]::Match($line, '^#{1,6}\s+(.+?)\s*#*\s*$')
            if ($heading.Success) { [void]$entities.Add(($heading.Groups[1].Value -replace '[*`]', '').Trim().ToLowerInvariant()) }
        }
    }
    $contractText = $null
    if ([IO.Directory]::Exists($contracts)) {
        $contractText = (@(Get-ChildItem -LiteralPath $contracts -File -Recurse | ForEach-Object { [IO.File]::ReadAllText($_.FullName, [Text.Encoding]::UTF8) }) -join "`n").ToLowerInvariant()
    }
    return @{ Entities = $entities; Contracts = $contractText }
}
# Whether a `## <title>` heading exists outside code blocks (same fence rule as the plan scan).
function Test-HeadingOutsideCode([string[]] $Lines, [string] $Title) {
    $fence = $null
    foreach ($line in $Lines) {
        $marker = [regex]::Match($line, '^\s*(`{3,}|~{3,})(.*)$')
        if ($marker.Success) {
            $token = $marker.Groups[1].Value
            if ($null -eq $fence) { $fence = $token }
            elseif ($token[0] -eq $fence[0] -and $token.Length -ge $fence.Length -and [string]::IsNullOrWhiteSpace($marker.Groups[2].Value)) { $fence = $null }
            continue
        }
        if ($null -eq $fence -and $line -cmatch ('^##\s+' + [regex]::Escape($Title) + '\s*#*\s*$')) { return $true }
    }
    return $false
}

foreach ($inputPath in $Paths) {
    $problems = New-Object 'System.Collections.Generic.List[string]'
    $warnings = New-Object 'System.Collections.Generic.List[string]'
    try {
        $fullPath = [IO.Path]::GetFullPath($inputPath)
        if ([IO.Directory]::Exists($fullPath)) { $fullPath = Join-Path $fullPath 'plan.md' }
        if (-not [IO.File]::Exists($fullPath)) {
            $problems.Add('the plan does not exist')
        }
        else {
            $folderName = Split-Path -Leaf (Split-Path -Parent $fullPath)
            $folderMatch = [regex]::Match($folderName, '^(\d{4}-\d{2}-\d{2})-[a-z0-9]+(?:-[a-z0-9]+)*$')
            if ([IO.Path]::GetFileName($fullPath) -cne 'plan.md') { $problems.Add('the file must be named plan.md') }
            if (-not $folderMatch.Success -or -not (Test-IsoDate $folderMatch.Groups[1].Value)) {
                $problems.Add('the folder requires YYYY-MM-DD-description with a real date')
            }

            $source = [IO.File]::ReadAllText($fullPath, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
            $lines = [regex]::Split(($source -replace "`r`n?", "`n"), "`n")
            # New format = no ## Acceptance criteria section (criteria live inside each stage)
            $isNew = -not (Test-HeadingOutsideCode $lines 'Acceptance criteria')
            $sections = New-Object 'System.Collections.Generic.List[string]'
            $state = @{}
            $criteria = New-Object 'System.Collections.Generic.List[object]'
            $stages = New-Object 'System.Collections.Generic.List[object]'
            $tasks = New-Object 'System.Collections.Generic.List[object]'
            $sizeRows = New-Object 'System.Collections.Generic.List[object]'
            $current = $null
            $currentTask = $null
            $section = ''
            $h1 = 0
            $fence = $null
            $n = 0

            foreach ($line in $lines) {
                $n++
                $marker = [regex]::Match($line, '^\s*(`{3,}|~{3,})(.*)$')
                if ($marker.Success) {
                    $token = $marker.Groups[1].Value
                    if ($null -eq $fence) { $fence = $token }
                    elseif ($token[0] -eq $fence[0] -and $token.Length -ge $fence.Length -and [string]::IsNullOrWhiteSpace($marker.Groups[2].Value)) { $fence = $null }
                    continue
                }
                if ($null -ne $fence) { continue }

                # Template leftovers
                if ($line -match '<!--') { $problems.Add("line ${n}: template comment left in place") }
                $noCode = [regex]::Replace($line, '`[^`]*`', '')
                foreach ($tag in [regex]::Matches($noCode, '<[^>\s][^>]*>')) {
                    if ($tag.Value -notmatch '^</?(details|summary|br)\b') { $problems.Add("line ${n}: unfilled placeholder: $($tag.Value)") }
                }

                # Paths and links
                if ($line -match '[A-Za-z]:[/\\]Users[/\\]') { $problems.Add("line ${n}: absolute user path") }
                foreach ($link in [regex]::Matches($noCode, '(?<!!)\[[^\]]+\]\(([^)]+)\)')) {
                    $uri = $link.Groups[1].Value.Trim().Split(' ')[0].Trim([char[]]@('<', '>'))
                    if ($uri -match '^(?i:https?:|mailto:)') { continue }
                    if ($uri -match '^[/\\]' -or $uri -match '^[A-Za-z]:[/\\]') { $problems.Add("line ${n}: non-relative link: $uri"); continue }
                    $target = $uri.Split('#')[0]
                    $anchor = if ($uri.Contains('#')) { [Uri]::UnescapeDataString($uri.Substring($uri.IndexOf('#') + 1)).ToLowerInvariant() } else { '' }
                    $linked = $fullPath
                    if ($target.Length -gt 0) {
                        $linked = Join-Path (Split-Path -Parent $fullPath) ($target -replace '/', [IO.Path]::DirectorySeparatorChar)
                        if (-not [IO.File]::Exists($linked) -and -not [IO.Directory]::Exists($linked)) { $problems.Add("line ${n}: local link does not exist: $uri"); continue }
                    }
                    if ($anchor.Length -gt 0 -and [IO.File]::Exists($linked) -and $linked -match '\.md$' -and -not (Get-HeadingAnchors $linked).Contains($anchor)) {
                        $problems.Add("line ${n}: link anchor does not exist: $uri")
                    }
                }

                # Headings
                if ($line -match '^(#{1,6})\s+(.+?)\s*#*\s*$') {
                    $level = $matches[1].Length
                    if ($isNew -and $level -eq 3 -and $section -eq 'Stages') {
                        $stageHeading = [regex]::Match($matches[2], '^(S\d+)\s+[—–-]\s+\S.*?(\s+✓)?$')
                        $currentTask = $null
                        if ($stageHeading.Success) {
                            $current = @{ Id = $stageHeading.Groups[1].Value; Checked = $stageHeading.Groups[2].Success; Line = $n; Labels = @{}; Tasks = @() }
                            $stages.Add($current)
                        }
                        else {
                            $current = $null
                            $problems.Add("line ${n}: each stage goes as ### SNN — title (✓ at the end when done)")
                        }
                        continue
                    }
                    if ($level -eq 1) { $h1++; $section = '' }
                    if ($level -eq 2) { $section = $matches[2]; $sections.Add($section) }
                    $current = $null
                    $currentTask = $null
                    continue
                }
                if ($section -ne 'Status' -and $line -match $fieldOutside) {
                    $problems.Add("line ${n}: field $($matches[1]) outside ## Status")
                }
                if ($section -eq 'Size' -and $line -match '^\s*\|') { $sizeRows.Add(@{ Line = $n; Text = $line }); continue }
                if ($line.Trim().Length -eq 0) { continue }

                # Status: one line per field
                if ($section -eq 'Status') {
                    $field = [regex]::Match($line, '^- \*\*([^*:]+):\*\*\s*(.*)$')
                    if (-not $field.Success) { $problems.Add("line ${n}: Status takes one field per line: - **Field:** value"); continue }
                    $key = $field.Groups[1].Value
                    if ($isNew -and $key -cnotin $newStatusKeys) { $problems.Add("line ${n}: field $key is not part of the Status of the new format (use $($newStatusKeys -join ', '))"); continue }
                    if ($state.ContainsKey($key)) { $problems.Add("line ${n}: field $key repeated") }
                    $state[$key] = $field.Groups[2].Value.Trim()
                    continue
                }

                # New format, inside a stage: detail fields, criteria and task index lines
                if ($isNew -and $section -eq 'Stages') {
                    $newDetail = [regex]::Match($line, '^- \*\*([^*:]+):\*\*\s*(\S.*)$')
                    $newCriterion = [regex]::Match($line, '^- \[([ xX])\] \*\*(AC\d+)\s+[—–-]\s+\S.*\*\*\s*$')
                    $newIndex = [regex]::Match($line, "^- \[([ xX])\] \[(T\d+)\s+[—–-]\s+\S[^\]]*\]\((tasks/[^)\s]+)\)(?: · (?<real>$numPattern)k / (?<est>\S+k))?\s*$")
                    if ($null -eq $current) { $problems.Add("line ${n}: content of ## Stages goes under a ### SNN — title heading"); continue }
                    if ($newDetail.Success) {
                        # The stage's criteria are the ones inside it: it carries no Covers of its own
                        if ($newDetail.Groups[1].Value -ceq 'Covers') { $problems.Add("line ${n}: $($current.Id) takes no Covers; the criteria inside the stage are what it covers") }
                        else { $current.Labels[$newDetail.Groups[1].Value] = $newDetail.Groups[2].Value }
                        $currentTask = $null
                    }
                    elseif ($newCriterion.Success) {
                        $criteria.Add(@{ Id = $newCriterion.Groups[2].Value; Checked = $newCriterion.Groups[1].Value -ne ' '; Line = $n; Labels = @{}; Stage = $current })
                        $currentTask = $null
                    }
                    elseif ($newIndex.Success) {
                        $isDone = $newIndex.Groups[1].Value -ne ' '
                        $taskId = $newIndex.Groups[2].Value
                        if ($newIndex.Groups['real'].Success -and -not $isDone) { $problems.Add("line ${n}: $taskId is pending and carries no real/estimated suffix") }
                        elseif ($newIndex.Groups['est'].Success -and $null -eq (Get-Range $newIndex.Groups['est'].Value)) { $problems.Add("line ${n}: $taskId index suffix must be · <real>k / <lo>-<hi>k; found estimate «$($newIndex.Groups['est'].Value)»") }
                        $currentTask = @{ Id = $taskId; Checked = $isDone; Line = $n; Where = "line $n ($($newIndex.Groups[3].Value))"; Index = $true; Link = $newIndex.Groups[3].Value; Real = $newIndex.Groups['real'].Value; IndexEstimate = $newIndex.Groups['est'].Value; Labels = @{}; Stage = $current }
                        $current.Tasks += $currentTask
                        $tasks.Add($currentTask)
                    }
                    elseif ($line -match '^\s+\S' -and $criteria.Count -gt 0 -and $criteria[$criteria.Count - 1].Stage -eq $current) {
                        # Body of the criterion, under its checkbox: trigger → response, Tested in, Evidence or Pending.
                        # The labels carry the names the old format uses, so the criteria rules below read both formats.
                        $body = $criteria[$criteria.Count - 1]
                        $trigger = [regex]::Match($line, '^\s+(?:When|While|If|Where)\s+\S.*→\s*The system must\s+\S')
                        $testedIn = [regex]::Match($line, '^\s+Tested in\s+\S')
                        $outcome = [regex]::Match($line, '(?:^\s+|\s·\s)(Evidence|Pending):\s*\S')
                        if ($trigger.Success) { $body.Labels['The system must'] = $line.Trim() }
                        elseif ($testedIn.Success -or $outcome.Success) {
                            if ($testedIn.Success) { $body.Labels['Tested in'] = $line.Trim() }
                            if ($outcome.Success) { $body.Labels[$outcome.Groups[1].Value] = $line.Trim() }
                        }
                        else { $problems.Add("line ${n}: $($body.Id): an indented line under a criterion is When/While/If/Where <trigger> → The system must <response> [→ And <more>], Tested in <interface> [· Evidence: <proof> or Pending: <what is missing>], or Evidence/Pending on its own") }
                    }
                    else { $problems.Add("line ${n}: a stage holds criteria (- [ ] **ACNN — title**, text indented below), task index lines (- [ ] [TNN — title](tasks/TNN-<slug>.md) · <real>k / <lo>-<hi>k, suffix only when done) and - **Label:** value details") }
                    continue
                }

                # Criteria and stages: checkbox with bold ID and vertical lines below
                $kind = $null
                if ($section -eq 'Acceptance criteria') { $kind = @{ Prefix = 'AC'; List = $criteria; Name = 'criterion' } }
                if ($section -eq 'Stages') { $kind = @{ Prefix = 'S'; List = $stages; Name = 'stage' } }
                if ($null -eq $kind) { continue }
                $item = [regex]::Match($line, '^- \[([ xX])\] \*\*(' + $kind.Prefix + '\d+)\s+[—–-]\s+\S.*\*\*\s*$')
                $detail = [regex]::Match($line, '^\s{2,}- \*\*([^*:]+):\*\*\s*(\S.*)$')
                # Tasks: go inside a stage, indented 2 spaces, with their details indented 4
                $inStages = $kind.Prefix -eq 'S'
                $taskItem = [regex]::Match($line, '^  - \[([ xX])\] \*\*(T\d+)\s+[—–-]\s+\S.*\*\*\s*$')
                $taskDetail = [regex]::Match($line, '^    - \*\*([^*:]+):\*\*\s*(\S.*)$')
                # Index line of a task kept in its own file: [x] and link; the content lives in tasks/TNN-<slug>.md
                $indexItem = [regex]::Match($line, '^  - \[([ xX])\] \[(T\d+)\s+[—–-]\s+\S[^\]]*\]\((tasks/[^)\s]+)\)\s*$')
                if ($item.Success) {
                    $current = @{ Id = $item.Groups[2].Value; Checked = $item.Groups[1].Value -ne ' '; Line = $n; Labels = @{}; Tasks = @() }
                    $currentTask = $null
                    $kind.List.Add($current)
                }
                elseif ($inStages -and $taskItem.Success -and $null -ne $current) {
                    $currentTask = @{ Id = $taskItem.Groups[2].Value; Checked = $taskItem.Groups[1].Value -ne ' '; Line = $n; Where = "line $n"; Index = $false; Labels = @{}; Stage = $current }
                    $current.Tasks += $currentTask
                    $tasks.Add($currentTask)
                }
                elseif ($inStages -and $indexItem.Success -and $null -ne $current) {
                    $currentTask = @{ Id = $indexItem.Groups[2].Value; Checked = $indexItem.Groups[1].Value -ne ' '; Line = $n; Where = "line $n ($($indexItem.Groups[3].Value))"; Index = $true; Link = $indexItem.Groups[3].Value; Labels = @{}; Stage = $current }
                    $current.Tasks += $currentTask
                    $tasks.Add($currentTask)
                }
                elseif ($inStages -and $taskDetail.Success -and $null -ne $currentTask) {
                    if ($currentTask.Index) { $problems.Add("line ${n}: $($currentTask.Id) is an index line; its fields go in $($currentTask.Link), not below the line") }
                    else { $currentTask.Labels[$taskDetail.Groups[1].Value] = $taskDetail.Groups[2].Value }
                }
                elseif ($detail.Success -and $null -ne $current) {
                    $current.Labels[$detail.Groups[1].Value] = $detail.Groups[2].Value
                    $currentTask = $null
                }
                elseif ($inStages -and $line -match '^\s+- \[') {
                    $problems.Add("line ${n}: each task goes inside a stage as   - [ ] [TNN — title](tasks/TNN-<slug>.md) (2-space indent), or inline as   - [ ] **TNN — title** with lines     - **Label:** value below (4-space indent)")
                }
                else {
                    $problems.Add("line ${n}: each $($kind.Name) goes as - [ ] **$($kind.Prefix)NN — title** with lines - **Label:** value below")
                }
            }

            # Tasks in files: one format per plan; each linked file exists, has its own ID, fields and sections, and no file is left unlinked.
            # The fields the checks below read (Covers, Estimate, Implemented) are taken from the file.
            $indexTasks = @($tasks | Where-Object { $_.Index })
            if ($indexTasks.Count -gt 0) {
                $planDir = Split-Path -Parent $fullPath
                foreach ($t in @($tasks | Where-Object { -not $_.Index })) {
                    $problems.Add("line $($t.Line): $($t.Id) is inline but this plan keeps tasks in files: use one format per plan")
                }
                $linkedFiles = @{}
                $taskNumbers = @{}
                foreach ($t in $tasks) { $taskNumbers[$t.Id] = [int]$t.Id.Substring(1) }
                foreach ($t in $indexTasks) {
                    $fileName = Split-Path -Leaf $t.Link
                    $file = [IO.Path]::GetFullPath((Join-Path $planDir ($t.Link -replace '/', [IO.Path]::DirectorySeparatorChar)))
                    if ($fileName -cnotmatch ('^' + $t.Id + '-[a-z0-9]+(?:-[a-z0-9]+)*\.md$')) {
                        $problems.Add("$($t.Where): $($t.Id) links $($t.Link); the file is named $($t.Id)-<slug>.md")
                    }
                    if ($linkedFiles.ContainsKey($file)) { $problems.Add("$($t.Where): $($t.Id) links $($t.Link), already linked by $($linkedFiles[$file])") }
                    $linkedFiles[$file] = $t.Id
                    if (-not [IO.File]::Exists($file)) { $problems.Add("$($t.Where): $($t.Id) file $($t.Link) does not exist"); continue }
                    $data = Get-TaskFileData $file
                    if ($data.H1Count -ne 1) { $problems.Add("$($t.Link): $($t.Id) file has $($data.H1Count) H1 titles; it needs one") }
                    $h1Id = [regex]::Match([string]$data.H1, '^(T\d+)\s+[—–-]\s+\S')
                    if (-not $h1Id.Success) { $problems.Add("$($t.Link): $($t.Id) file title must be # $($t.Id) — <result>") }
                    elseif ($h1Id.Groups[1].Value -cne $t.Id) { $problems.Add("$($t.Link): title says $($h1Id.Groups[1].Value) but the plan lists it as $($t.Id)") }
                    # New format: the criterion goes in Plan and there is no Covers; the skills field is Skills
                    $requiredFields = if ($isNew) { @('Plan', 'Blocked by', 'Estimate', 'Skills') } else { @('Plan', 'Covers', 'Blocked by', 'Skills to load') }
                    foreach ($required in $requiredFields) {
                        if (-not $data.Fields.ContainsKey($required) -or $data.Fields[$required].Length -eq 0) {
                            if ($required -ne 'Covers' -and $required -ne 'Estimate') { $problems.Add("$($t.Link): $($t.Id) file without field «$required»") }
                        }
                        elseif ($required -eq 'Covers') { $t.Labels['Covers'] = $data.Fields['Covers'] }
                    }
                    if ($isNew -and $data.Fields.ContainsKey('Covers')) { $problems.Add("$($t.Link): $($t.Id) takes no Covers: the criterion goes in Plan, as [plan.md](../plan.md) · $($t.Stage.Id) · ACNN") }
                    foreach ($leftover in $data.Leftovers) { $problems.Add("$($t.Link): $($t.Id) $leftover") }
                    # Plan: link and stage; the stage must be the one whose index line links this file
                    if ($isNew -and $data.Fields.ContainsKey('Plan') -and $data.Fields['Plan'].Length -gt 0) {
                        $planLine = [regex]::Match($data.Fields['Plan'], '^\[plan\.md\]\(\.\./plan\.md\) · (?<stage>S\d+) · (?<criterion>AC\d+|polish)$')
                        if (-not $planLine.Success) { $problems.Add("$($t.Link): $($t.Id) Plan must be [plan.md](../plan.md) · $($t.Stage.Id) · ACNN (its stage and one criterion) or · polish") }
                        else {
                            # A polish task serves the open suggestions of the review, not a criterion
                            if ($planLine.Groups['criterion'].Value -ceq 'polish') { $t.Polish = $true } else { $t.Labels['Covers'] = $planLine.Groups['criterion'].Value }
                            if ($planLine.Groups['stage'].Value -cne $t.Stage.Id) { $problems.Add("$($t.Link): $($t.Id) Plan says $($planLine.Groups['stage'].Value) but $($t.Stage.Id) links it") }
                            else {
                                $named = @($criteria | Where-Object { $_.Id -ceq $planLine.Groups['criterion'].Value })
                                if ($named.Count -gt 0 -and $named[0].Stage -ne $t.Stage) { $problems.Add("$($t.Link): $($t.Id) Plan names $($named[0].Id), which belongs to $($named[0].Stage.Id), not $($t.Stage.Id)") }
                            }
                        }
                    }
                    elseif ($data.Fields.ContainsKey('Plan') -and $data.Fields['Plan'].Length -gt 0) {
                        $planStage = [regex]::Match($data.Fields['Plan'], '·\s*(S\d+)\s*$')
                        if (-not $planStage.Success) { $problems.Add("$($t.Link): $($t.Id) Plan must end with the stage: [plan.md](../plan.md) · $($t.Stage.Id)") }
                        elseif ($planStage.Groups[1].Value -cne $t.Stage.Id) { $problems.Add("$($t.Link): $($t.Id) Plan says $($planStage.Groups[1].Value) but $($t.Stage.Id) links it") }
                    }
                    # Blocked by: — or IDs of earlier tasks of the plan (earlier only, so a cycle cannot exist)
                    if ($data.Fields.ContainsKey('Blocked by') -and $data.Fields['Blocked by'].Length -gt 0 -and $data.Fields['Blocked by'] -cne '—') {
                        $blockedBy = $data.Fields['Blocked by']
                        if ($blockedBy -cnotmatch '^T\d+(\s*,\s*T\d+)*$') { $problems.Add("$($t.Link): $($t.Id) Blocked by must be — or task IDs separated by commas (T01, T02); found: $blockedBy") }
                        else {
                            foreach ($dependency in ($blockedBy -split '\s*,\s*')) {
                                if ($dependency -ceq $t.Id) { $problems.Add("$($t.Link): $($t.Id) is blocked by itself") }
                                elseif (-not $taskNumbers.ContainsKey($dependency)) { $problems.Add("$($t.Link): $($t.Id) is blocked by $dependency, which does not exist in the plan") }
                                elseif ($taskNumbers[$dependency] -gt $taskNumbers[$t.Id]) { $problems.Add("$($t.Link): $($t.Id) is blocked by $dependency, which is not earlier (Blocked by lists earlier tasks only)") }
                            }
                        }
                    }
                    if ($data.Fields.ContainsKey('Estimate') -and $data.Fields['Estimate'].Length -gt 0) {
                        $t.Labels['Estimate'] = $data.Fields['Estimate']
                        if ($isNew -and -not (Test-RangeOnlyEstimate $data.Fields['Estimate'])) {
                            $problems.Add("$($t.Link): $($t.Id) Estimate is malformed: «$($data.Fields['Estimate'])»; use the range alone <lo>-<hi>k (also <n>k), with optional → <lo>-<hi>k (after TNN) (as many as re-estimates) and · correction <lo>-<hi>k, or open (discovery) · budget <N>k; the locations go in ## Where")
                        }
                        elseif (-not $isNew -and $null -eq (Get-EstimateRange $data.Fields['Estimate'])) {
                            $problems.Add("$($t.Link): $($t.Id) Estimate is malformed: «$($data.Fields['Estimate'])»; use <lo>-<hi>k · locations (also <n>k), with optional → <lo>-<hi>k (after TNN) (as many as re-estimates) and · correction <lo>-<hi>k, or open (discovery) · budget <N>k")
                        }
                        elseif ($isNew -and $t.IndexEstimate.Length -gt 0) {
                            $original = Get-EstimateRange $data.Fields['Estimate']
                            $indexed = Get-Range $t.IndexEstimate
                            if ($null -ne $indexed -and ($indexed.Lo -ne $original.Lo -or $indexed.Hi -ne $original.Hi)) {
                                $problems.Add("$($t.Link): $($t.Id) index estimate is $($t.IndexEstimate) but Estimate is $($original.Lo)-$($original.Hi)k (the index carries the original range)")
                            }
                        }
                    }
                    # Model (optional, new format): pieces separated by ", ", contracts after " · "; each piece is looked for in the repo's glossary, data model, rules and contracts
                    if ($isNew -and $data.Fields.ContainsKey('Model')) {
                        $modelLine = [regex]::Match($data.Fields['Model'], '^(?<entities>[^,·\s][^,·]*(?:, [^,·\s][^,·]*)*)(?: · (?<contracts>[^,·\s][^,·]*(?:, [^,·\s][^,·]*)*))?$')
                        if (-not $modelLine.Success) { $problems.Add("$($t.Link): $($t.Id) Model must be entities separated by commas, then optional contracts after ' · ' (Pedido, Cliente · POST /pedidos); found: «$($data.Fields['Model'])»") }
                        else {
                            $knowledge = Get-ModelKnowledge ([IO.Path]::GetFullPath((Join-Path $planDir '../../..')))
                            if ($null -ne $knowledge) {
                                foreach ($piece in @($modelLine.Groups['entities'].Value -split ', ')) {
                                    if (-not $knowledge.Entities.Contains($piece.Trim().ToLowerInvariant())) { $warnings.Add("$($t.Link): $($t.Id) Model names «$piece», which is not in docs/glossary.md or in the data model or rules of docs/technical-design/") }
                                }
                                if ($modelLine.Groups['contracts'].Success -and $null -ne $knowledge.Contracts) {
                                    foreach ($piece in @($modelLine.Groups['contracts'].Value -split ', ')) {
                                        if (-not $knowledge.Contracts.Contains($piece.Trim().ToLowerInvariant())) { $warnings.Add("$($t.Link): $($t.Id) Model names the contract «$piece», which is not in docs/contracts/") }
                                    }
                                }
                            }
                        }
                    }
                    $sectionNames = if ($isNew) { @('Goal', 'Where', 'Done when', 'Implemented', 'Notes') } else { @('Assignment', 'Implemented', 'Notes') }
                    foreach ($required in $sectionNames) {
                        if (@($data.Sections | Where-Object { $_ -ceq $required }).Count -ne 1) { $problems.Add("$($t.Link): $($t.Id) file needs exactly one ## $required section") }
                    }
                    if ($isNew) {
                        foreach ($sectionName in @('Goal', 'Where', 'Done when')) {
                            if (@($data.Sections | Where-Object { $_ -ceq $sectionName }).Count -ne 1) { continue }
                            $body = if ($data.SectionLines.ContainsKey($sectionName)) { @($data.SectionLines[$sectionName]) } else { @() }
                            if ($body.Count -eq 0) { $problems.Add("$($t.Link): $($t.Id) ## $sectionName is empty"); continue }
                            $listed = @($body | Where-Object { $_ -match '^(- |\s+\S)' }).Count -eq $body.Count
                            if ($sectionName -ceq 'Where' -and -not $listed) { $problems.Add("$($t.Link): $($t.Id) ## Where is a list of locations: - ``path:lines`` — what changes") }
                            if ($sectionName -ceq 'Done when' -and -not $listed) { $problems.Add("$($t.Link): $($t.Id) ## Done when is a list of checks: - <command or condition>") }
                        }
                    }
                    if ($isNew -and @($data.Sections | Where-Object { $_ -ceq 'Implemented' }).Count -eq 1 -and $data.Implemented.Length -gt 0 -and $data.Implemented -ne '—') {
                        $implemented = Get-ImplementedProblems @($data.SectionLines['Implemented'] | ForEach-Object { $_.Trim() }) "$($t.Link): $($t.Id)"
                        foreach ($problem in $implemented.Problems) { $problems.Add($problem) }
                        # The real cost on the index line is the Tokens of the file
                        if ($implemented.Fields.ContainsKey('Tokens') -and $t.Real.Length -gt 0 -and $implemented.Fields['Tokens'] -cmatch "^$($script:numPattern)k$" -and (ConvertTo-Thousands $implemented.Fields['Tokens'].TrimEnd('k')) -ne (ConvertTo-Thousands $t.Real)) {
                            $problems.Add("$($t.Link): $($t.Id) index real is $($t.Real)k but Implemented Tokens is $($implemented.Fields['Tokens'])")
                        }
                    }
                    if ($data.Implemented.Length -gt 0 -and $data.Implemented -ne '—') { $t.Labels['Implemented'] = $data.Implemented }
                    $t.Lessons = $data.Lessons
                    $t.UnreadableLessons = $data.UnreadableLessons
                }
                $tasksDir = Join-Path $planDir 'tasks'
                if ([IO.Directory]::Exists($tasksDir)) {
                    foreach ($f in [IO.Directory]::GetFiles($tasksDir, '*.md')) {
                        if (-not $linkedFiles.ContainsKey([IO.Path]::GetFullPath($f))) { $problems.Add("tasks/$([IO.Path]::GetFileName($f)): file is not linked from any stage (orphan task file)") }
                    }
                }
            }
            elseif ($tasks.Count -gt 0 -and [IO.Directory]::Exists((Join-Path (Split-Path -Parent $fullPath) 'tasks'))) {
                $warnings.Add('a tasks/ folder sits next to a plan whose tasks are inline: use one format per plan (task files or inline)')
            }

            # General structure
            if ($null -ne $fence) { $problems.Add('unclosed code block') }
            if ($h1 -ne 1 -or $source -notmatch '^# \S') { $problems.Add('the plan starts with a single H1 title') }
            if ($sections.Count -gt 0 -and $sections[0] -eq 'Estado') { $problems.Add('the first section must be ## Status: this plan uses the pre-1.0 Spanish format, which is not supported; rewrite it with the plan template') }
            elseif ($sections.Count -eq 0 -or $sections[0] -ne 'Status') { $problems.Add('the first section must be ## Status') }
            if ($isNew) {
                foreach ($required in @('Status', 'Problem', 'Stages')) {
                    if (@($sections | Where-Object { $_ -eq $required }).Count -ne 1) { $problems.Add("exactly one ## $required section is required") }
                }
                $present = @($sections | Where-Object { $_ -cin $newSectionOrder })
                $positions = @($present | ForEach-Object { [array]::IndexOf($newSectionOrder, $_) })
                for ($i = 1; $i -lt $positions.Count; $i++) {
                    if ($positions[$i] -lt $positions[$i - 1]) { $problems.Add("sections go in this order: $($newSectionOrder -join ', '); ## $($present[$i]) is out of place"); break }
                }
            }
            else {
                foreach ($required in @('Status', 'Problem', 'Acceptance criteria')) {
                    if (@($sections | Where-Object { $_ -eq $required }).Count -ne 1) { $problems.Add("exactly one ## $required section is required") }
                }
                if (@($sections | Where-Object { $_ -eq 'Stages' }).Count -gt 1) { $problems.Add('only one ## Stages section is allowed') }
                if ($sections.IndexOf('Stages') -ge 0 -and $sections.IndexOf('Stages') -lt $sections.IndexOf('Acceptance criteria')) {
                    $problems.Add('## Stages goes after ## Acceptance criteria')
                }
            }

            # Status fields. The new format packs them in combined lines; they are unpacked into the same names the rules below read.
            if ($isNew) {
                foreach ($f in $newStatusKeys) {
                    if (-not $state.ContainsKey($f) -or $state[$f].Length -eq 0) { $problems.Add("missing field $f in ## Status") }
                }
                if ($state.ContainsKey('Type · Risk · Mode') -and $state['Type · Risk · Mode'].Length -gt 0) {
                    $typeParts = @($state['Type · Risk · Mode'] -split ' · ')
                    if ($typeParts.Count -ne 3) { $problems.Add("Type · Risk · Mode takes three values separated by ' · '; found: $($state['Type · Risk · Mode'])") }
                    else { $state['Type'] = $typeParts[0]; $state['Risk'] = $typeParts[1]; $state['Mode'] = $typeParts[2] }
                }
                if ($state.ContainsKey('Created · Approved · Closed · Updated') -and $state['Created · Approved · Closed · Updated'].Length -gt 0) {
                    $dates = [regex]::Match($state['Created · Approved · Closed · Updated'], '^(?<created>\S+) · (?<approved>.+) · (?<closed>\S+) · (?<updated>\S+)$')
                    if (-not $dates.Success) { $problems.Add("Created · Approved · Closed · Updated takes four values separated by ' · '; found: $($state['Created · Approved · Closed · Updated'])") }
                    else { $state['Created'] = $dates.Groups['created'].Value; $state['Approved'] = $dates.Groups['approved'].Value; $state['Closed'] = $dates.Groups['closed'].Value; $state['Updated'] = $dates.Groups['updated'].Value }
                }
            }
            else {
                foreach ($f in $fields) {
                    if (-not $state.ContainsKey($f) -or $state[$f].Length -eq 0) { $problems.Add("missing field $f in ## Status") }
                }
            }
            if ($state.ContainsKey('Type') -and $state['Type'] -cnotin $types) { $problems.Add("invalid Type: $($state['Type'])") }
            if ($state.ContainsKey('Risk') -and $state['Risk'] -cnotin $risks) { $problems.Add("invalid Risk: $($state['Risk']); use Low, Moderate or Critical") }
            # Mode is optional: earlier plans do not carry it and are not migrated; with tasks it is required.
            if ($tasks.Count -gt 0 -and -not $state.ContainsKey('Mode')) { $problems.Add('a plan with tasks declares Mode in ## Status') }
            if ($state.ContainsKey('Mode') -and $state['Mode'] -cnotin $modes) { $problems.Add("invalid Mode: $($state['Mode']); use $($modes -join ', ')") }
            if ($state.ContainsKey('Mode') -and $state['Mode'] -ceq 'Minimal plan') {
                # A minimal plan does not require Solution, Size, Risks, Out of scope or Decisions: only one stage.
                if ($stages.Count -ne 1) { $problems.Add("Minimal plan carries a single stage; it has $($stages.Count)") }
                # New format only: the old one keeps its inline tasks.
                if ($isNew -and $stages.Count -eq 1 -and $tasks.Count -ne 1) { $problems.Add("Minimal plan carries a single task; it has $($tasks.Count)") }
            }
            if ($state.ContainsKey('Created') -and (-not (Test-IsoDate $state['Created']) -or $state['Created'] -ne $folderMatch.Groups[1].Value)) {
                $problems.Add('Created must be a real date equal to the folder date')
            }
            if ($state.ContainsKey('Approved') -and $state['Approved'] -ne '—') {
                $approved = [regex]::Match($state['Approved'], '^(\d{4}-\d{2}-\d{2}) — \S')
                if (-not $approved.Success -or -not (Test-IsoDate $approved.Groups[1].Value)) { $problems.Add('Approved requires — or «YYYY-MM-DD — source»') }
            }
            if ($state.ContainsKey('Closed') -and $state['Closed'] -ne '—' -and -not (Test-IsoDate $state['Closed'])) { $problems.Add('Closed requires — or a real date') }
            if ($state.ContainsKey('Updated') -and -not (Test-IsoDate $state['Updated'])) { $problems.Add('Updated requires a real date') }

            # Criteria
            # New format: the criteria sit inside the stages; the stage covers what it holds, so the task checks below read the same label.
            if (-not $isNew -and $sections.Contains('Acceptance criteria') -and $criteria.Count -eq 0) { $problems.Add('Acceptance criteria without checkboxes') }
            if ($isNew) {
                foreach ($s in $stages) {
                    $held = @($criteria | Where-Object { $_.Stage -eq $s } | ForEach-Object { $_.Id })
                    if ($held.Count -gt 0) { $s.Labels['Covers'] = $held -join ', ' }
                }
            }
            $criteriaIds = @{}
            foreach ($c in $criteria) {
                if ($criteriaIds.ContainsKey($c.Id)) { $problems.Add("line $($c.Line): $($c.Id) repeated") }
                $criteriaIds[$c.Id] = $true
                if (-not $c.Labels.ContainsKey('The system must')) { $problems.Add("line $($c.Line): $($c.Id) without «The system must»") }
                if ($c.Checked -and -not $c.Labels.ContainsKey('Evidence')) { $problems.Add("line $($c.Line): $($c.Id) checked without «Evidence»") }
            }

            # Stages
            $stageIds = @{}
            foreach ($s in $stages) {
                if ($stageIds.ContainsKey($s.Id)) { $problems.Add("line $($s.Line): $($s.Id) repeated") }
                $stageIds[$s.Id] = $true
                # Who did what (plans with Orchestrator; earlier ones are not migrated):
                # a finished review names the reviewer and the stage says who implemented
                # Review at the end (review_timing final): earlier stages defer it; the last one carries the real or pending review
                if ($s.Labels.ContainsKey('Review') -and $s.Labels['Review'] -match '^at the end' -and $s.Line -eq $stages[$stages.Count - 1].Line) {
                    $problems.Add("line $($s.Line): $($s.Id) is the last stage and cannot carry Review: at the end; it carries the real or pending review")
                }
                # New format: the line is pending, at the end, or round N · result → link to review.md; reviewer and tokens live in review.md
                if ($isNew -and $s.Labels.ContainsKey('Review') -and $s.Labels['Review'] -cnotmatch '^(pending|at the end|round \d+ · \S.*? → \[[^\]]+\]\(review\.md#[^)\s]+\))$') {
                    $problems.Add("line $($s.Line): $($s.Id) Review must be pending, at the end, or round N · <result> → [review](review.md#anchor)")
                }
                # A reviewed stage: tasks (or the stage, with no tasks) say who implemented. Old plans ask for it only with Orchestrator
                # (earlier ones are not migrated); the new format always does. The reviewer in the line is old-format only.
                if (($isNew -or $state.ContainsKey('Orchestrator')) -and $s.Labels.ContainsKey('Review') -and $s.Labels['Review'] -notmatch '^(pending|at the end)') {
                    # With tasks, «Implemented» is carried by each task and not by the stage
                    if ($s.Tasks.Count -gt 0) {
                        foreach ($t in $s.Tasks) {
                            if (-not $t.Labels.ContainsKey('Implemented')) { $problems.Add("$($t.Where): $($t.Id) of $($s.Id) with review and without «Implemented»") }
                        }
                    }
                    elseif (-not $s.Labels.ContainsKey('Implemented')) { $problems.Add("line $($s.Line): $($s.Id) with review and without «Implemented»") }
                    if (-not $isNew) {
                        $reviewText = [regex]::Replace($s.Labels['Review'], '\[[^\]]*\]\([^)]*\)|`[^`]*`', '')
                        if (($reviewText -split ' · ').Count -lt 5) { $problems.Add("line $($s.Line): $($s.Id) Review without reviewer (… · tool · model · effort)") }
                    }
                }
                if ($s.Labels.ContainsKey('Covers')) {
                    $covered = @{}
                    foreach ($ref in [regex]::Matches($s.Labels['Covers'], 'AC\d+')) {
                        $covered[$ref.Value] = $true
                        if (-not $criteriaIds.ContainsKey($ref.Value)) { $problems.Add("line $($s.Line): $($s.Id) covers $($ref.Value), which does not exist") }
                    }
                    if (-not $isNew -and $covered.Count -gt 6) { $warnings.Add("line $($s.Line): $($s.Id) covers $($covered.Count) criteria (more than 6): split it into smaller stages or assignments") }
                }
            }

            # Closed plan with deferred review: the last stage's review must be done and name a reviewer
            $deferred = @($stages | Where-Object { $_.Labels.ContainsKey('Review') -and $_.Labels['Review'] -match '^at the end' })
            if ($deferred.Count -gt 0 -and $state['Status'] -ceq 'Closed') {
                $last = $stages[$stages.Count - 1]
                if (-not $last.Labels.ContainsKey('Review') -or $last.Labels['Review'] -match '^(pending|at the end)') {
                    $problems.Add("line $($last.Line): Closed plan with Review: at the end in earlier stages, but $($last.Id) has no real review with a reviewer")
                }
                elseif (-not $isNew -and -not $state.ContainsKey('Orchestrator')) {
                    $lastReview = [regex]::Replace($last.Labels['Review'], '\[[^\]]*\]\([^)]*\)|`[^`]*`', '')
                    if (($lastReview -split ' · ').Count -lt 5) { $problems.Add("line $($last.Line): $($last.Id) Review without reviewer (… · tool · model · effort)") }
                }
            }

            # Tasks: consecutive numbering across the plan, Covers with existing criteria, [x] with Implemented
            $taskIds = @{}
            foreach ($t in $tasks) {
                $expectedId = 'T{0:D2}' -f ($taskIds.Count + 1)
                if ($taskIds.ContainsKey($t.Id)) { $problems.Add("$($t.Where): $($t.Id) repeated") }
                elseif ($t.Id -cne $expectedId) { $problems.Add("$($t.Where): $($t.Id) out of order; expected $expectedId") }
                $taskIds[$t.Id] = $true
                $taskRefs = @([regex]::Matches($(if ($t.Labels.ContainsKey('Covers')) { $t.Labels['Covers'] } else { '' }), 'AC\d+'))
                if ($taskRefs.Count -eq 0 -and -not $t.ContainsKey('Polish')) { $problems.Add("$($t.Where): $($t.Id) without «Covers» with criteria") }
                foreach ($ref in $taskRefs) {
                    if (-not $criteriaIds.ContainsKey($ref.Value)) { $problems.Add("$($t.Where): $($t.Id) covers $($ref.Value), which does not exist") }
                }
                # What a task covers comes from what its stage covers; otherwise warn without failing
                $stageCovers = if ($t.Stage.Labels.ContainsKey('Covers')) { $t.Stage.Labels['Covers'] } else { '' }
                $stageRefs = @([regex]::Matches($stageCovers, 'AC\d+') | ForEach-Object { $_.Value })
                foreach ($ref in @($taskRefs | ForEach-Object { $_.Value } | Select-Object -Unique)) {
                    if (-not $isNew -and $criteriaIds.ContainsKey($ref) -and $ref -cnotin $stageRefs) {
                        $warnings.Add("$($t.Where): $($t.Id) covers $ref, which is not in the «Covers» of $($t.Stage.Id)")
                    }
                }
                if ($t.Checked -and -not $t.Labels.ContainsKey('Implemented')) { $problems.Add("$($t.Where): $($t.Id) checked without «Implemented»") }
                # Size: a task is estimated and has a single criterion; otherwise warn without failing
                if (-not $t.Labels.ContainsKey('Estimate')) { $warnings.Add("$($t.Where): $($t.Id) without «Estimate»: estimate it to measure the size") }
                else {
                    # Task cap: a pending task at or over it must be split; a done one only warns
                    $ceiling = Get-EstimateCeiling $t.Labels['Estimate']
                    if ($null -ne $ceiling -and $ceiling -ge $script:taskCapK) {
                        $capMessage = "$($t.Where): $($t.Id) Estimate ceiling is ${ceiling}k, which reaches the ${script:taskCapK}k task cap: split the task before delegating it"
                        if ($t.Checked) { $warnings.Add($capMessage) } else { $problems.Add($capMessage) }
                    }
                }
                $taskCovered = @($taskRefs | ForEach-Object { $_.Value } | Select-Object -Unique)
                if ($taskCovered.Count -gt 1) { $warnings.Add("$($t.Where): $($t.Id) covers $($taskCovered.Count) criteria: split it into one-criterion tasks") }
            }
            # Lessons that name tasks: a pending named task is re-estimated `(after TNN)` for that lesson; an unknown one is a typo
            foreach ($t in @($tasks | Where-Object { $_.ContainsKey('Lessons') })) {
                foreach ($unreadable in $t.UnreadableLessons) {
                    $warnings.Add("$($t.Where): $($t.Id) has a lesson whose arrow does not end in a list of tasks (T01, T02 or T01-T03): «$unreadable»")
                }
                foreach ($lesson in $t.Lessons) {
                    foreach ($namedId in $lesson) {
                        $named = @($tasks | Where-Object { $_.Id -ceq $namedId })
                        if ($named.Count -eq 0) { $warnings.Add("$($t.Where): $($t.Id) has a lesson that names $namedId, which is not in the plan"); continue }
                        $estimate = if ($named[0].Labels.ContainsKey('Estimate')) { $named[0].Labels['Estimate'] } else { '' }
                        if (-not $named[0].Checked -and $estimate -cnotmatch "\(after $($t.Id)\)") {
                            $warnings.Add("$($t.Where): $($t.Id) has a lesson that applies to $namedId, which is pending and has no (after $($t.Id)) in its Estimate: re-estimate it (or split it at the cap)")
                        }
                    }
                }
            }
            foreach ($s in $stages) {
                $openTasks = @($s.Tasks | Where-Object { -not $_.Checked })
                if ($s.Checked -and $openTasks.Count -gt 0) {
                    $problems.Add("line $($s.Line): $($s.Id) checked with open tasks: $(($openTasks | ForEach-Object { $_.Id }) -join ', ')")
                }
            }

            # Size table (a ## Size in prose is not checked): five rows with ranges in k;
            # Tasks = sum of the original task Estimates plus their corrections, Total = sum of the other four rows
            if ($sizeRows.Count -gt 0) {
                $sizeLabels = @('Tasks', 'Reviews', 'Orchestrator and runs', 'Reserve', 'Total')
                $sizeValues = @{}
                $sizeSeen = @{}
                foreach ($row in $sizeRows) {
                    $cells = @($row.Text.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
                    if ($cells.Count -lt 2 -or $cells[0] -cnotin $sizeLabels) { continue }
                    if ($sizeSeen.ContainsKey($cells[0])) { $problems.Add("line $($row.Line): Size row $($cells[0]) repeated"); continue }
                    $sizeSeen[$cells[0]] = $true
                    $range = Get-Range $cells[1]
                    if ($null -eq $range) { $problems.Add("line $($row.Line): Size row $($cells[0]) must be a range in k (<lo>-<hi>k or <n>k, thousands separated by . or ,); found: «$($cells[1])»"); continue }
                    $sizeValues[$cells[0]] = @{ Lo = $range.Lo; Hi = $range.Hi; Text = $cells[1] }
                }
                foreach ($label in $sizeLabels) {
                    if (-not $sizeSeen.ContainsKey($label)) { $problems.Add("the ## Size table needs the row «$label»") }
                }
                $sums = @{ Tasks = @{ Lo = 0; Hi = 0; Known = $tasks.Count -gt 0 } }
                foreach ($t in $tasks) {
                    $estimate = if ($t.Labels.ContainsKey('Estimate')) { Get-EstimateRange $t.Labels['Estimate'] } else { $null }
                    if ($null -eq $estimate) { $sums.Tasks.Known = $false; continue }
                    $sums.Tasks.Lo += $estimate.Lo
                    $sums.Tasks.Hi += $estimate.Hi
                    $correction = Get-EstimateCorrection $t.Labels['Estimate']
                    if ($null -ne $correction) { $sums.Tasks.Lo += $correction.Lo; $sums.Tasks.Hi += $correction.Hi }
                }
                if ($sums.Tasks.Known -and $sizeValues.ContainsKey('Tasks') -and ($sizeValues['Tasks'].Lo -ne $sums.Tasks.Lo -or $sizeValues['Tasks'].Hi -ne $sums.Tasks.Hi)) {
                    $problems.Add("Size row Tasks: expected $($sums.Tasks.Lo)-$($sums.Tasks.Hi)k (sum of the task estimates), found $($sizeValues['Tasks'].Text)")
                }
                if (@($sizeLabels | Where-Object { -not $sizeValues.ContainsKey($_) }).Count -eq 0) {
                    $totalLo = 0; $totalHi = 0
                    foreach ($label in @('Tasks', 'Reviews', 'Orchestrator and runs', 'Reserve')) { $totalLo += $sizeValues[$label].Lo; $totalHi += $sizeValues[$label].Hi }
                    if ($sizeValues['Total'].Lo -ne $totalLo -or $sizeValues['Total'].Hi -ne $totalHi) {
                        $problems.Add("Size row Total: expected $totalLo-$($totalHi)k (sum of the rows above), found $($sizeValues['Total'].Text)")
                    }
                }
            }

            # Summary
            $summaryPath = Join-Path (Split-Path -Parent $fullPath) 'summary.md'
            if ([IO.File]::Exists($summaryPath)) {
                foreach ($problem in (Get-SummaryProblems $summaryPath $isNew)) { $problems.Add($problem) }
            }
            elseif ($state['Status'] -ceq 'Closed') {
                $warnings.Add('Closed plan without summary.md: write it with the summary template (skill close-task)')
            }
        }
    }
    catch {
        [Console]::Error.WriteLine("NOT EVALUABLE: ${inputPath}: $($_.Exception.Message)")
        exit 2
    }

    foreach ($warning in $warnings) { Write-Output "WARNING: ${inputPath}: ${warning}" }
    if ($problems.Count -gt 0) {
        $hasErrors = $true
        foreach ($problem in $problems) { [Console]::Error.WriteLine("ERROR: ${inputPath}: ${problem}") }
    }
    else {
        Write-Output "OK: $inputPath"
    }
}
if ($hasErrors) { exit 1 }
exit 0
