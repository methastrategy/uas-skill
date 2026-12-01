<#
.SYNOPSIS
    Sync UAS (uas-skill) and auto-discovered sibling standalone skills into the ~/.agents/ Canonical Hub.
.DESCRIPTION
    Cross-platform helper for Windows setups where skills are materialized into ~/.agents/skills/
    so Antigravity, Codex, Claude Code, Cursor, Windsurf, Hermes, and OpenClaw see every skill immediately.
#>

[CmdletBinding(PositionalBinding = $false)]
param (
    [string[]]$ExtraSkillDirs = @(),
    [string[]]$SkipSkills = @(),
    [switch]$NoSiblings,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$parentDir = Split-Path -Parent $repoRoot
$installer = Join-Path $PSScriptRoot 'install.ps1'

if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
    throw "Installer not found: $installer"
}

$skipSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($raw in $SkipSkills) {
    foreach ($part in ($raw -split ',')) {
        $trimmed = $part.Trim()
        if ($trimmed) { [void]$skipSet.Add($trimmed) }
    }
}

$extraList = [System.Collections.Generic.List[string]]::new()
$seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)

function Add-ExtraSkill([string]$Candidate) {
    $trimmed = $Candidate.Trim()
    if (-not $trimmed) { return }
    if (-not (Test-Path -LiteralPath (Join-Path $trimmed 'SKILL.md') -PathType Leaf)) { return }
    $resolved = (Resolve-Path -LiteralPath $trimmed).Path
    $leaf = Split-Path -Leaf $resolved
    if ($skipSet.Contains($leaf)) { return }
    if ($seen.Add($resolved)) {
        [void]$extraList.Add($resolved)
    }
}

foreach ($raw in $ExtraSkillDirs) {
    foreach ($part in ($raw -split ',')) {
        Add-ExtraSkill $part
    }
}

if ($env:UAS_EXTRA_SKILLS) {
    foreach ($part in ($env:UAS_EXTRA_SKILLS -split ',')) {
        Add-ExtraSkill $part
    }
}

if (-not $NoSiblings -and -not $env:UAS_TEST_HOME -and $parentDir -and (Test-Path -LiteralPath $parentDir -PathType Container)) {
    Get-ChildItem -LiteralPath $parentDir -Directory | Sort-Object Name | ForEach-Object {
        if ($_.FullName -eq $repoRoot) { return }
        if ($_.Name.StartsWith('.') -or $_.Name.StartsWith('_')) { return }
        Add-ExtraSkill $_.FullName
    }
}

$params = @{
    Scope  = 'global'
    Target = 'all'
    Update = $true
}
if ($DryRun) {
    $params.DryRun = $true
}
if ($extraList.Count -gt 0) {
    $params.ExtraSkillDirs = ($extraList -join ',')
}
if ($skipSet.Count -gt 0) {
    $params.SkipSkills = ($skipSet -join ',')
}

& $installer @params
