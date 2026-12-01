<#
.SYNOPSIS
    UAS (uas-skill) Cross-Agent Installer for Windows.
.DESCRIPTION
    Establishes ~/.agents/ as the Canonical Hub using zero-duplication Directory Junctions
    (no Admin privilege required on Windows) and synchronizes AGENTS.md / skills across
    Antigravity, OpenAI Codex, Claude Code, Cursor, Windsurf, Hermes, and OpenClaw.
#>

[CmdletBinding(PositionalBinding = $false)]
param (
    [ValidateSet('all', 'antigravity', 'codex', 'claude', 'cursor', 'windsurf', 'hermes', 'openclaw')]
    [string]$Target = 'all',
    [ValidateSet('global', 'project')]
    [string]$Scope = 'global',
    [string[]]$ExtraSkillDirs = @(),
    [string[]]$SkipSkills = @(),
    [switch]$Update,
    [switch]$RulesOnly,
    [switch]$Backup,
    [switch]$Rollback,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$skillsSource = Join-Path $repoRoot 'skills'
$rulesSource = Join-Path $repoRoot 'rules'
$templatesSource = Join-Path $repoRoot 'templates'

function Get-HomeBase {
    if ($env:UAS_TEST_HOME) { return $env:UAS_TEST_HOME }
    return $env:USERPROFILE
}

function Get-LocalAppDataBase {
    if ($env:UAS_TEST_HOME) { return Join-Path $env:UAS_TEST_HOME 'AppData\Local' }
    return $env:LOCALAPPDATA
}

function Get-Entry([string]$Path) {
    try { Get-Item -LiteralPath $Path -Force }
    catch [System.Management.Automation.ItemNotFoundException] { $null }
}

function Test-ReparsePoint($Entry) {
    if (-not $Entry) { return $false }
    return [bool]($Entry.Attributes -band [IO.FileAttributes]::ReparsePoint)
}

function Move-ToBackup([string]$Path) {
    $entry = Get-Entry $Path
    if (-not $entry) { return }
    if (Test-ReparsePoint $entry) {
        if ($DryRun) { Write-Host "[DRY] remove link: $Path"; return }
        [IO.Directory]::Delete($Path, $false)
        return
    }
    $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
    $bak = "$Path.bak.$stamp"
    if ($DryRun) { Write-Host "[DRY] backup: $Path -> $bak"; return }
    Move-Item -LiteralPath $Path -Destination $bak -Force
    Write-Host "[BACKUP] $Path -> $bak" -ForegroundColor DarkCyan
}

function Ensure-Dir([string]$Path) {
    if (Test-Path -LiteralPath $Path -PathType Container) {
        return
    }
    $entry = Get-Entry $Path
    if ($entry) {
        if ($DryRun) { Write-Host "[DRY] replace broken link or file with dir: $Path"; return }
        if (Test-ReparsePoint $entry) {
            [IO.Directory]::Delete($Path, $false)
        } else {
            Move-ToBackup $Path
        }
    }
    if ($DryRun) { Write-Host "[DRY] mkdir: $Path"; return }
    [IO.Directory]::CreateDirectory($Path) | Out-Null
}

function Ensure-Junction([string]$LinkPath, [string]$TargetPath) {
    $resolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path
    $parent = Split-Path -Parent $LinkPath
    Ensure-Dir $parent

    $entry = Get-Entry $LinkPath
    if ($entry) {
        if (Test-ReparsePoint $entry) {
            $currentTarget = @($entry.Target)[0]
            if ($currentTarget -and ((Resolve-Path -LiteralPath $currentTarget -ErrorAction SilentlyContinue).Path -eq $resolvedTarget)) {
                Write-Host "[OK-LINK] $LinkPath -> $resolvedTarget"
                return
            }
            if (-not $Update) {
                Write-Host "[KEEP-LINK] $LinkPath"
                return
            }
            if ($DryRun) { Write-Host "[DRY] relink: $LinkPath -> $resolvedTarget"; return }
            [IO.Directory]::Delete($LinkPath, $false)
        } else {
            if (-not $Update) {
                Write-Host "[KEEP-DIR] $LinkPath"
                return
            }
            Move-ToBackup $LinkPath
        }
    }

    if ($DryRun) {
        Write-Host "[DRY] junction: $LinkPath -> $resolvedTarget"
        return
    }
    New-Item -ItemType Junction -Path $LinkPath -Target $resolvedTarget | Out-Null
    Write-Host "[LINK] $LinkPath -> $resolvedTarget" -ForegroundColor Green
}

function Sync-SkillDir([string]$DestDir, [string]$SourceDir) {
    $resolvedSource = (Resolve-Path -LiteralPath $SourceDir).Path
    $parent = Split-Path -Parent $DestDir
    Ensure-Dir $parent

    $entry = Get-Entry $DestDir
    if ($entry) {
        if (Test-ReparsePoint $entry) {
            if (-not $Update) {
                Write-Host "[KEEP-LINK] $DestDir"
                return
            }
            if ($DryRun) { Write-Host "[DRY] replace junction with dir: $DestDir"; return }
            [IO.Directory]::Delete($DestDir, $false)
        } elseif ($entry.PSIsContainer) {
            if (-not $Update) {
                Write-Host "[PRESENT-DIR] $DestDir"
                return
            }
        } else {
            if (-not $Update) {
                Write-Host "[KEEP] $DestDir"
                return
            }
            Move-ToBackup $DestDir
        }
    }

    if ($DryRun) {
        Write-Host "[DRY] sync skill: $DestDir <- $resolvedSource"
        return
    }
    if (-not (Test-Path -LiteralPath $DestDir -PathType Container)) {
        [IO.Directory]::CreateDirectory($DestDir) | Out-Null
    }
    # Codex treats a .claude-plugin directory as a plugin boundary and skips its SKILL.md.
    $pluginMetadata = Join-Path $DestDir '.claude-plugin'
    if (Get-Entry $pluginMetadata) {
        $backupParent = Join-Path (Split-Path -Parent $parent) '.plugin-metadata'
        $backup = Join-Path $backupParent ("$((Split-Path -Leaf $DestDir)).$([guid]::NewGuid().ToString('N'))")
        Ensure-Dir $backupParent
        Move-Item -LiteralPath $pluginMetadata -Destination $backup
        Write-Host "[BACKUP] $pluginMetadata -> $backup"
    }
    & robocopy $resolvedSource $DestDir /MIR /XD .git .claude-plugin node_modules .venv __pycache__ .tmp /XF .DS_Store Thumbs.db /NFL /NDL /NJH /NJS /NP | Out-Null
    $rc = $LASTEXITCODE
    $global:LASTEXITCODE = 0
    if ($rc -ge 8) {
        throw "Robocopy failed for '$DestDir' with exit code $rc"
    }
    Write-Host "[SYNC-SKILL] $DestDir <- $resolvedSource" -ForegroundColor Green
}

function Sync-File([string]$SrcPath, [string]$DestPath) {
    $parent = Split-Path -Parent $DestPath
    Ensure-Dir $parent
    $srcBytes = [IO.File]::ReadAllBytes($SrcPath)

    if ($Rollback) {
        $name = Split-Path -Leaf $DestPath
        $baks = @(Get-ChildItem -LiteralPath $parent -Filter "$name.bak.*" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
        if ($baks.Count -gt 0) {
            if (-not $DryRun) { Copy-Item -LiteralPath $baks[0].FullName -Destination $DestPath -Force }
            Write-Host "[ROLLBACK] $DestPath <- $($baks[0].Name)" -ForegroundColor Green
        } else {
            Write-Host "[ROLLBACK-SKIP] No backup for $DestPath" -ForegroundColor Yellow
        }
        return
    }

    $entry = Get-Entry $DestPath
    if ($entry) {
        if (-not $entry.PSIsContainer -and -not (Test-ReparsePoint $entry)) {
            $destBytes = [IO.File]::ReadAllBytes($DestPath)
            if ([Convert]::ToBase64String($srcBytes) -ceq [Convert]::ToBase64String($destBytes)) {
                Write-Host "[PRESENT] $DestPath"
                return
            }
        }
        if (-not $Update) {
            Write-Host "[KEEP] $DestPath"
            return
        }
        if ($Backup -and -not $DryRun) {
            $stamp = (Get-Date).ToString('yyyyMMdd-HHmmss')
            Copy-Item -LiteralPath $DestPath -Destination "$DestPath.bak.$stamp" -Force
        }
        if ($DryRun) { Write-Host "[DRY] update file: $DestPath"; return }
        if (Test-ReparsePoint $entry) { [IO.File]::Delete($DestPath) }
        [IO.File]::WriteAllBytes($DestPath, $srcBytes)
        Write-Host "[UPDATE] $DestPath" -ForegroundColor Cyan
        return
    }

    if ($DryRun) { Write-Host "[DRY] write file: $DestPath"; return }
    [IO.File]::WriteAllBytes($DestPath, $srcBytes)
    Write-Host "[INSTALL] $DestPath" -ForegroundColor Green
}

# Collect skill folders: uas-skill/skills/* + valid ExtraSkillDirs (excluding -SkipSkills)
$skipSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($rawSkip in $SkipSkills) {
    foreach ($part in ($rawSkip -split ',')) {
        $trimmed = $part.Trim()
        if ($trimmed) { [void]$skipSet.Add($trimmed) }
    }
}

$skillMap = [ordered]@{}
Get-ChildItem -LiteralPath $skillsSource -Directory | Sort-Object Name | ForEach-Object {
    if ($skipSet.Contains($_.Name)) { return }
    if (Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md') -PathType Leaf) {
        $skillMap[$_.Name] = $_.FullName
    }
}
foreach ($rawExtra in $ExtraSkillDirs) {
    foreach ($extra in ($rawExtra -split ',')) {
        $extra = $extra.Trim()
        if (-not $extra) { continue }
        if (Test-Path -LiteralPath (Join-Path $extra 'SKILL.md') -PathType Leaf) {
            $leaf = Split-Path -Leaf (Resolve-Path -LiteralPath $extra).Path
            if (-not $skipSet.Contains($leaf)) {
                $skillMap[$leaf] = (Resolve-Path -LiteralPath $extra).Path
            }
        } else {
            Write-Warning "Skipping ExtraSkillDir without SKILL.md: $extra"
        }
    }
}

if ($Scope -eq 'project') {
    $projectRoot = (Get-Location).ProviderPath
    if (-not $RulesOnly) {
        $projSkills = Join-Path $projectRoot '.agents\skills'
        Ensure-Dir $projSkills
        foreach ($kv in $skillMap.GetEnumerator()) {
            Sync-SkillDir (Join-Path $projSkills $kv.Key) $kv.Value
        }
    }
    $projAgents = Join-Path $projectRoot 'AGENTS.md'
    if (-not (Test-Path -LiteralPath $projAgents)) {
        Sync-File (Join-Path $templatesSource 'workspace-AGENTS.md') $projAgents
    } else {
        Write-Host "[PRESENT] $projAgents"
    }
    exit 0
}

# --- Global Canonical Hub (~/.agents/) ---
$homeBase = Get-HomeBase
$localAppData = Get-LocalAppDataBase
$hubRoot = Join-Path $homeBase '.agents'
$hubSkills = Join-Path $hubRoot 'skills'
$hubRules = Join-Path $hubRoot 'rules'
$hubAgentsMd = Join-Path $hubRoot 'AGENTS.md'

Ensure-Dir $hubRoot
Ensure-Dir $hubSkills

if (-not $Rollback) {
    if (-not $RulesOnly) {
        # Prune stale entries inside ~/.agents/skills when -Update is active (preserving -SkipSkills)
        if ($Update -and (Test-Path -LiteralPath $hubSkills)) {
            Get-ChildItem -LiteralPath $hubSkills -Force | ForEach-Object {
                if ($skipSet.Contains($_.Name)) {
                    Write-Host "[SKIP-PRESERVE] $($_.FullName)" -ForegroundColor DarkYellow
                    return
                }
                if (-not $skillMap.Contains($_.Name)) {
                    if (Test-ReparsePoint $_) {
                        if (-not $DryRun) { [IO.Directory]::Delete($_.FullName, $false) }
                        Write-Host "[PRUNE-LINK] $($_.FullName)" -ForegroundColor Yellow
                    } else {
                        Move-ToBackup $_.FullName
                    }
                }
            }
        }
        foreach ($kv in $skillMap.GetEnumerator()) {
            Sync-SkillDir (Join-Path $hubSkills $kv.Key) $kv.Value
        }
    }
    Ensure-Junction $hubRules $rulesSource
}
Sync-File (Join-Path $repoRoot 'AGENTS.md') $hubAgentsMd

$targets = if ($Target -eq 'all') {
    @('antigravity', 'codex', 'claude', 'hermes', 'openclaw', 'cursor', 'windsurf')
} else {
    @($Target)
}

foreach ($t in $targets) {
    switch ($t) {
        'antigravity' {
            $geminiDir = Join-Path $homeBase '.gemini'
            Ensure-Dir (Join-Path $geminiDir 'config')
            Ensure-Junction (Join-Path $geminiDir 'config\skills') $hubSkills
            Sync-File $hubAgentsMd (Join-Path $homeBase 'AGENTS.md')
            Sync-File $hubAgentsMd (Join-Path $geminiDir 'AGENTS.md')
            Sync-File (Join-Path $rulesSource 'adapters\GEMINI.md') (Join-Path $geminiDir 'GEMINI.md')
        }
        'codex' {
            $codexDir = Join-Path $homeBase '.codex'
            Ensure-Dir $codexDir
            Sync-File $hubAgentsMd (Join-Path $codexDir 'AGENTS.md')
        }
        'claude' {
            $claudeDir = Join-Path $homeBase '.claude'
            Ensure-Dir $claudeDir
            Ensure-Junction (Join-Path $claudeDir 'skills') $hubSkills
            Sync-File (Join-Path $rulesSource 'adapters\CLAUDE.md') (Join-Path $claudeDir 'CLAUDE.md')
        }
        'hermes' {
            $hermesDot = Join-Path $homeBase '.hermes'
            if ((Test-Path -LiteralPath $hermesDot) -or $Target -eq 'hermes') {
                Ensure-Dir $hermesDot
                Sync-File (Join-Path $rulesSource 'adapters\HERMES.md') (Join-Path $hermesDot 'RULES.md')
            }
            $hermesLocal = Join-Path $localAppData 'hermes'
            if (Test-Path -LiteralPath $hermesLocal) {
                Sync-File (Join-Path $rulesSource 'adapters\HERMES.md') (Join-Path $hermesLocal 'SOUL.md')
                $hermesSkills = Join-Path $hermesLocal 'skills'
                if (Test-Path -LiteralPath $hermesSkills -PathType Container) {
                    Ensure-Junction (Join-Path $hermesSkills 'antigravity_skills') $hubSkills
                }
            }
        }
        'openclaw' {
            Sync-File (Join-Path $rulesSource 'adapters\OPENCLAW.md') (Join-Path $hubRoot 'OPENCLAW.md')
        }
        'cursor' {
            $cursorDir = Join-Path $homeBase '.cursor'
            if ((Test-Path -LiteralPath $cursorDir) -or $Target -eq 'cursor') {
                Ensure-Dir $cursorDir
                Ensure-Junction (Join-Path $cursorDir 'skills') $hubSkills
            }
        }
        'windsurf' {
            $windsurfDir = Join-Path $homeBase '.windsurf'
            if ((Test-Path -LiteralPath $windsurfDir) -or $Target -eq 'windsurf') {
                Ensure-Dir $windsurfDir
                Ensure-Junction (Join-Path $windsurfDir 'skills') $hubSkills
            }
        }
    }
}

if ($RulesOnly) {
    Write-Host "`n[DONE] UAS Hub rules & junctions synced at $hubRoot (skills preserved)." -ForegroundColor Green
} else {
    Write-Host "`n[DONE] UAS Hub configured at $hubRoot ($($skillMap.Count) skills linked)." -ForegroundColor Green
}
