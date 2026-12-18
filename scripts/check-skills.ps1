<#
.SYNOPSIS
    Validates the kit's skills: frontmatter, names, structure, plugin.json, links, old terms and named models.

.DESCRIPTION
    Read-only. Exits with code 1 if it finds problems.
    Run by the pre-commit hook and, in the future, by CI.

.EXAMPLE
    pwsh -NoProfile -File scripts/check-skills.ps1
#>
[CmdletBinding()]
param(
    [string] $Root = (Split-Path -Parent $PSScriptRoot),
    [switch] $SkipPluginValidate
)

$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$problems = [System.Collections.Generic.List[string]]::new()

# Terms the kit no longer uses. Add the ones that are retired here.
$oldTerms = @(
    'TL;DR',
    'R0/R1/R2',
    'Exploración proporcional',
    'Análisis persistido',
    'contrato común',
    'finalize-work-item',
    'verify-running-api',
    'DIRECTO',
    'DOCUMENTADO',
    'shape-change'
)

# Skills talk about roles, not models: which model fills each role is up to each person (skill delegate-work).
$modelNames = '(?i)\b(opus|sonnet|haiku|fable|gpt-\d[\w.-]*)\b'

function Get-Relative([string] $path) {
    return [System.IO.Path]::GetRelativePath($Root, $path).Replace('\', '/')
}

function Get-Frontmatter([string] $text) {
    $match = [regex]::Match($text, '\A---\r?\n(?<body>.*?)\r?\n---\r?\n', 'Singleline')
    if (-not $match.Success) { return $null }
    $fields = @{}
    foreach ($line in $match.Groups['body'].Value -split '\r?\n') {
        $field = [regex]::Match($line, '^(?<key>[a-z-]+):\s?(?<value>.*)$')
        if ($field.Success) { $fields[$field.Groups['key'].Value] = $field.Groups['value'].Value }
    }
    return $fields
}

function Remove-Fences([string] $text) {
    # Links inside code (blocks or inline) are examples, not kit links.
    $withoutBlocks = [regex]::Replace($text, '(?ms)^(`{3,}).*?^\1[ \t]*$', '')
    return [regex]::Replace($withoutBlocks, '`[^`\r\n]+`', '')
}

# 1. Discover skills: plugins/<plugin>/skills/<name>/SKILL.md
$skillFiles = @(
    Get-ChildItem -Path $Root -Filter 'SKILL.md' -Recurse -File |
        Where-Object { (Get-Relative $_.FullName) -match '^plugins/[^/.][^/]*/skills/[^/]+/SKILL\.md$' }
)
if ($skillFiles.Count -eq 0) { $problems.Add('no skill found with the shape plugins/<plugin>/skills/<name>/SKILL.md') }

# Claude Code cuts long descriptions in the skill list
$MaxDescriptionLength = 200

$names = @{}
foreach ($file in $skillFiles) {
    $rel = Get-Relative $file.FullName
    $dir = $file.Directory
    $text = Get-Content -Raw -Encoding utf8 $file.FullName
    $front = Get-Frontmatter $text

    # 2. Frontmatter
    if ($null -eq $front) { $problems.Add("${rel}: missing frontmatter --- name / description ---"); continue }
    $name = $front['name']
    $description = $front['description']
    if ([string]::IsNullOrWhiteSpace($name)) { $problems.Add("${rel}: missing name") }
    elseif ($name -cne $dir.Name) { $problems.Add("${rel}: name «$name» differs from the folder «$($dir.Name)»") }
    elseif ($name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $problems.Add("${rel}: name «$name» is not kebab-case") }
    if ([string]::IsNullOrWhiteSpace($description)) { $problems.Add("${rel}: missing description") }
    else {
        if ($description.Contains('"')) { $problems.Add("${rel}: description with double quotes (they break the YAML and the skill list)") }
        if ($description.StartsWith("'")) { $problems.Add("${rel}: description in single quotes") }
        if ($description.Contains(': ')) { $problems.Add("${rel}: description with «: » (breaks the YAML)") }
        if ($description.Length -gt $MaxDescriptionLength) { $problems.Add("${rel}: description of $($description.Length) characters (maximum $MaxDescriptionLength)") }
        if ($description -notmatch 'Use when') { $problems.Add("${rel}: description without «Use when» (when to activate it)") }
    }

    # 3. Unique names: the plugin and the skill folders are flat
    if ($name) {
        if ($names.ContainsKey($name)) { $problems.Add("${rel}: name «$name» repeated in $($names[$name])") }
        else { $names[$name] = $rel }
    }

    # 4. Structure: SKILL.md and assets/
    foreach ($entry in Get-ChildItem -Path $dir.FullName -Force) {
        if ($entry.Name -notin @('SKILL.md', 'assets')) {
            $problems.Add("$(Get-Relative $entry.FullName): out of place; everything that is not SKILL.md goes in assets/")
        }
    }

    # 5. Relative links of SKILL.md: they exist and do not enter another skill
    foreach ($link in [regex]::Matches((Remove-Fences $text), '\]\((?<target>[^)\s#]+)(?:#[^)]*)?\)')) {
        $target = $link.Groups['target'].Value
        if ($target -match '^(https?:|mailto:|<)') { continue }
        $full = [System.IO.Path]::GetFullPath((Join-Path $dir.FullName $target))
        if (-not (Test-Path $full)) { $problems.Add("${rel}: broken link ($target)") }
        elseif (-not $full.StartsWith($dir.FullName)) { $problems.Add("${rel}: links to files of another skill ($target); name it (skill ``x``)") }
    }
}

# 6. Each plugin.json lists exactly the skills of its plugin. Core is required; a domain has one once it is registered.
function Test-Manifest([string] $pluginName) {
    $manifest = Join-Path $Root "plugins/$pluginName/.claude-plugin/plugin.json"
    $label = "plugins/$pluginName/.claude-plugin/plugin.json"
    if (-not (Test-Path $manifest)) { return }
    $declared = @((Get-Content -Raw -Encoding utf8 $manifest | ConvertFrom-Json).skills | ForEach-Object { "plugins/$pluginName/" + $_.TrimStart('.', '/') })
    $found = @($skillFiles | ForEach-Object { (Get-Relative $_.Directory.FullName) } | Where-Object { $_ -like "plugins/$pluginName/skills/*" })
    foreach ($missing in $found | Where-Object { $_ -notin $declared }) { $problems.Add("${label}: missing skill ./$missing") }
    foreach ($stale in $declared | Where-Object { $_ -notin $found }) { $problems.Add("${label}: lists ./$stale, which does not exist") }
}
if (-not (Test-Path (Join-Path $Root 'plugins/core/.claude-plugin/plugin.json'))) { $problems.Add('plugins/core/.claude-plugin/plugin.json: does not exist') }
foreach ($pluginDir in Get-ChildItem -Path (Join-Path $Root 'plugins') -Directory | Where-Object { $_.Name -notlike '.*' }) { Test-Manifest $pluginDir.Name }

# 6b. The marketplace sources exist
$marketplace = Join-Path $Root '.claude-plugin/marketplace.json'
if (Test-Path $marketplace) {
    foreach ($entry in @((Get-Content -Raw -Encoding utf8 $marketplace | ConvertFrom-Json).plugins)) {
        $source = [string] $entry.source
        if (-not (Test-Path (Join-Path $Root $source))) { $problems.Add(".claude-plugin/marketplace.json: source $source of «$($entry.name)» does not exist") }
    }
}

# 6c. A core skill does not name a skill that lives outside core (only the skill-to-skill maps may).
$outsideNames = @($skillFiles | Where-Object { (Get-Relative $_.FullName) -notlike 'plugins/core/*' } | ForEach-Object { $_.Directory.Name })
$coreMapFiles = @('plugins/core/skills/ground-rules/assets/skills-by-touch.md', 'plugins/core/skills/coordinator/assets/domains.md')
$domainFolders = @(Get-ChildItem -Path (Join-Path $Root 'plugins') -Directory | Where-Object { $_.Name -ne 'core' -and $_.Name -notlike '.*' } | ForEach-Object { $_.Name })
foreach ($file in Get-ChildItem -Path (Join-Path $Root 'plugins/core') -Recurse -File -Include '*.md', '*.sh', '*.json', '*.ps1', '*.tsx') {
    $fileRel = Get-Relative $file.FullName
    if ($fileRel -in $coreMapFiles -or $fileRel -like 'plugins/core/evals/*') { continue }
    $fileText = Get-Content -Raw -Encoding utf8 $file.FullName
    foreach ($outside in $outsideNames) {
        if ($fileText -match ('skills? `' + [regex]::Escape($outside) + '`')) { $problems.Add("${fileRel}: core names the skill «$outside», which is outside core; move the pointer to skills-by-touch.md or the coordinator domain map") }
    }
    foreach ($domain in $domainFolders) {
        if ($fileText -match ('\.\./\.\./\.\./' + [regex]::Escape($domain) + '/')) { $problems.Add("${fileRel}: core links into the domain «$domain»") }
    }
}

# 6d. Each `Stack:` row of the domain map (read by the start hook) has file patterns, a marketplace plugin and one of its skills.
$domainMap = Join-Path $Root 'plugins/core/skills/coordinator/assets/domains.md'
if ((Test-Path $domainMap) -and (Test-Path $marketplace)) {
    $sources = @{}
    foreach ($entry in @((Get-Content -Raw -Encoding utf8 $marketplace | ConvertFrom-Json).plugins)) { $sources[[string] $entry.name] = [string] $entry.source }
    foreach ($row in @(Get-Content -Encoding utf8 $domainMap | Where-Object { $_ -like '| Stack:*' })) {
        $cells = $row.Split('|')
        $globs = @([regex]::Matches($cells[1], '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value })
        $plugin = @([regex]::Matches($cells[2], '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value }) | Select-Object -First 1
        $skill = @([regex]::Matches($cells[3], '`([^`]+)`') | ForEach-Object { $_.Groups[1].Value }) | Select-Object -First 1
        if ($globs.Count -eq 0) { $problems.Add("plugins/core/skills/coordinator/assets/domains.md: Stack row without file patterns: $row"); continue }
        if (-not $plugin -or -not $sources.ContainsKey($plugin)) { $problems.Add("plugins/core/skills/coordinator/assets/domains.md: Stack row plugin «$plugin» is not in the marketplace"); continue }
        if (-not $skill -or -not (Test-Path (Join-Path $Root (Join-Path $sources[$plugin] "skills/$skill/SKILL.md")))) { $problems.Add("plugins/core/skills/coordinator/assets/domains.md: Stack row skill «$skill» is not in plugin «$plugin»") }
    }
}

# 7. Old terms in the kit's live Markdown.
#    The CHANGELOG and the records of their time (plans, analyses, .cazul) are left out: they keep the names of then.
$markdown = Get-ChildItem -Path $Root -Filter '*.md' -Recurse -File |
    Where-Object { (Get-Relative $_.FullName) -notmatch '^(\.git|CHANGELOG\.md$|docs/plans/|docs/analysis/|docs/audits/|\.cazul/)' }
foreach ($file in $markdown) {
    $text = Get-Content -Raw -Encoding utf8 $file.FullName
    foreach ($term in $oldTerms) {
        if ($text.Contains($term)) { $problems.Add("$(Get-Relative $file.FullName): old term «$term»") }
    }
}

# 8. Models named in what agents load: skills (SKILL.md and assets) and role agents (plugins/core/agents/).
#    The README, the records (plans, .cazul, CHANGELOG) and the agent-routing template, which carries the
#    default models of the personal configuration, may name them.
$routingTemplate = Join-Path $Root 'plugins/core/skills/delegate-work/assets/agent-routing-template.json'
$agentFolders = @($skillFiles | ForEach-Object { $_.Directory.FullName }) + @(Join-Path $Root 'plugins/core/agents' | Where-Object { Test-Path $_ })
$agentFiles = $agentFolders |
    ForEach-Object { Get-ChildItem -Path $_ -Recurse -File } |
    Where-Object { $_.FullName -ne [System.IO.Path]::GetFullPath($routingTemplate) }
foreach ($file in $agentFiles) {
    $text = Get-Content -Raw -Encoding utf8 $file.FullName
    foreach ($model in [regex]::Matches($text, $modelNames) | ForEach-Object { $_.Value } | Select-Object -Unique) {
        $problems.Add("$(Get-Relative $file.FullName): names the model «$model»; use the role (skill delegate-work)")
    }
}

# 9. The agent-routing template is valid JSON, with the claude-code list, criteria and the required fields of each row.
$routingName = 'plugins/core/skills/delegate-work/assets/agent-routing-template.json'
if (-not (Test-Path -LiteralPath $routingTemplate)) { $problems.Add("${routingName}: does not exist; the kit needs it") }
else {
    $routing = $null
    try { $routing = Get-Content -LiteralPath $routingTemplate -Raw -Encoding utf8 | ConvertFrom-Json -ErrorAction Stop }
    catch { $problems.Add("${routingName}: is not valid JSON ($($_.Exception.Message))") }
    if ($routing) {
        foreach ($key in 'claude-code', 'criteria') {
            if ($null -eq $routing.PSObject.Properties[$key]) { $problems.Add("${routingName}: missing key $key") }
        }
        $rows = @($routing.'claude-code')
        for ($index = 0; $index -lt $rows.Count; $index++) {
            foreach ($field in 'role', 'priority', 'tool', 'model') {
                if ($null -eq $rows[$index].PSObject.Properties[$field]) { $problems.Add("${routingName}: claude-code[$index]: missing $field") }
            }
        }
    }
}

# 10. docs/skills.md lists each skill in a single row and each arrow of its diagram is backed by the skills.
$skillsDocName = 'docs/skills.md'
$skillsDoc = Join-Path $Root $skillsDocName
if (-not (Test-Path -LiteralPath $skillsDoc)) { $problems.Add("${skillsDocName}: does not exist; it lists the kit's skills and draws the flow") }
else {
    $skillsDocText = Get-Content -LiteralPath $skillsDoc -Raw -Encoding utf8

    # One row per skill: the first cell is `name`.
    $rowCounts = @{}
    foreach ($row in [regex]::Matches($skillsDocText, '(?m)^\|\s*`(?<name>[^`]+)`\s*\|')) {
        $rowName = $row.Groups['name'].Value
        $rowCounts[$rowName] = 1 + [int] $rowCounts[$rowName]
    }
    foreach ($skillName in $names.Keys | Sort-Object) {
        if (-not $rowCounts.ContainsKey($skillName)) { $problems.Add("${skillsDocName}: missing the row of skill «$skillName»") }
        elseif ($rowCounts[$skillName] -gt 1) { $problems.Add("${skillsDocName}: skill «$skillName» has $($rowCounts[$skillName]) rows; it must have one") }
    }
    foreach ($rowName in $rowCounts.Keys | Sort-Object | Where-Object { -not $names.ContainsKey($_) }) {
        $problems.Add("${skillsDocName}: there is a row for «$rowName», which is not a skill")
    }

    # Each arrow between two skills is backed by one of them: its SKILL.md names the other in backticks.
    $diagram = [regex]::Match($skillsDocText, '(?s)```mermaid\r?\n(?<body>.*?)\r?\n```')
    if ($diagram.Success) {
        $diagramLines = $diagram.Groups['body'].Value -split '\r?\n'
        $labels = @{}
        foreach ($definition in [regex]::Matches($diagram.Groups['body'].Value, '(?<id>\b[A-Za-z0-9_]+)\[(?<label>[^\]]+)\]')) {
            $labels[$definition.Groups['id'].Value] = $definition.Groups['label'].Value
        }
        $skillTexts = @{}
        foreach ($skillName in $names.Keys) { $skillTexts[$skillName] = Get-Content -LiteralPath (Join-Path $Root $names[$skillName]) -Raw -Encoding utf8 }
        foreach ($line in $diagramLines) {
            # A line can chain: A --> B -->|label| C
            $nodes = @($line -split '-->(?:\|[^|]*\|)?' | ForEach-Object { [regex]::Match($_, '^\s*(?<id>[A-Za-z0-9_]+)').Groups['id'].Value })
            for ($index = 0; $index -lt $nodes.Count - 1; $index++) {
                $from = $labels[$nodes[$index]]
                $to = $labels[$nodes[$index + 1]]
                if (-not $from -or -not $to -or -not $names.ContainsKey($from) -or -not $names.ContainsKey($to)) { continue }
                $namesTo = $skillTexts[$from].Contains('`' + $to + '`')
                $namesFrom = $skillTexts[$to].Contains('`' + $from + '`')
                if (-not $namesTo -and -not $namesFrom) {
                    $problems.Add("${skillsDocName}: the arrow $from --> $to has no backing; neither «$from» nor «$to» names the other")
                }
            }
        }
    }
}

# 11. Plugin manifests
if (-not $SkipPluginValidate) {
    if (Get-Command claude -ErrorAction SilentlyContinue) {
        foreach ($pluginDir in Get-ChildItem -Path (Join-Path $Root 'plugins') -Directory | Where-Object { $_.Name -notlike '.*' -and (Test-Path (Join-Path $_.FullName '.claude-plugin/plugin.json')) }) {
            $output = & claude plugin validate $pluginDir.FullName 2>&1
            if ($LASTEXITCODE -ne 0) { $problems.Add("claude plugin validate $($pluginDir.Name) failed:`n$($output -join "`n")") }
        }
    }
    else {
        Write-Warning 'claude is not installed: the plugin manifests were not validated.'
    }
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Host "✘ $_" -ForegroundColor Red }
    Write-Host "$($problems.Count) problem(s) in $($skillFiles.Count) skills." -ForegroundColor Red
    exit 1
}
Write-Host "✔ $($skillFiles.Count) skills without problems." -ForegroundColor Green
