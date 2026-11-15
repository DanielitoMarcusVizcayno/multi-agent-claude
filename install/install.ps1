<#
.SYNOPSIS
  Universal Claude Development Framework installer for Windows (also runs on PowerShell 7 for macOS and Linux).

.DESCRIPTION
  .\install\install.ps1                 dry run: report only, writes nothing
  .\install\install.ps1 -Apply          install files that do not already exist
  .\install\install.ps1 -Target DIR     use DIR instead of %USERPROFILE%\.claude

  Guarantees: never overwrites or deletes an existing file, never touches CLAUDE.md,
  settings.json, hooks, or MCP configuration, and makes no network calls.
  Compatible with Windows PowerShell 5.1 and later.
#>
[CmdletBinding()]
param(
  [switch]$Apply,
  [string]$Target
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

if (-not $Target) {
  if ($env:CLAUDE_CONFIG_DIR) { $Target = $env:CLAUDE_CONFIG_DIR }
  else { $Target = Join-Path $HOME '.claude' }
}

$Src = Join-Path (Split-Path -Parent $PSScriptRoot) 'framework'
$LogDir = Join-Path $Target 'ucdf'
$Log = Join-Path $LogDir 'installed-files.txt'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not ((Test-Path (Join-Path $Src 'agents')) -and (Test-Path (Join-Path $Src 'skills')) -and
    (Test-Path (Join-Path $Src 'rules/development-framework.md')))) {
  Write-Error "Framework source not found at $Src"
  exit 1
}
$Src = (Resolve-Path $Src).Path

function Get-Hash([string]$Path) {
  (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Get-Count([string]$Dir, [string]$Filter) {
  if (Test-Path -LiteralPath $Dir) {
    @(Get-ChildItem -LiteralPath $Dir -Recurse -File -Filter $Filter -ErrorAction SilentlyContinue).Count
  } else { 0 }
}

function Get-Rel([string]$Root, [string]$Full) {
  $Full.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
}

# ------------------------------------------------------------------ discovery
$mode = if ($Apply) { 'apply' } else { 'dry run (no files will be written)' }
Write-Output 'Universal Claude Development Framework installer'
Write-Output "Mode:    $mode"
Write-Output "Source:  $Src"
Write-Output "Target:  $Target"
Write-Output ''
Write-Output 'Existing configuration (read-only inspection):'

$claude = Get-Command claude -ErrorAction SilentlyContinue
if ($claude) {
  $version = 'installed, version unknown'
  try { $v = (& claude --version 2>$null | Select-Object -First 1); if ($v) { $version = $v } } catch { }
  Write-Output "  Claude Code:   $version"
} else {
  Write-Output "  Claude Code:   'claude' not found on PATH (version not verified)"
}

$claudeMd = Join-Path $Target 'CLAUDE.md'
if (Test-Path -LiteralPath $claudeMd) {
  $lines = @(Get-Content -LiteralPath $claudeMd).Count
  Write-Output "  CLAUDE.md:     present, $lines lines (will not be modified)"
} else {
  Write-Output '  CLAUDE.md:     none'
}
Write-Output "  Agents:        $(Get-Count (Join-Path $Target 'agents') '*.md') file(s)"
Write-Output "  Skills:        $(Get-Count (Join-Path $Target 'skills') 'SKILL.md') skill(s)"
Write-Output "  Rules:         $(Get-Count (Join-Path $Target 'rules') '*.md') file(s)"
Write-Output "  Commands:      $(Get-Count (Join-Path $Target 'commands') '*.md') file(s)"
$settings = Join-Path $Target 'settings.json'
if (Test-Path -LiteralPath $settings) {
  if (Select-String -LiteralPath $settings -Pattern '"hooks"' -Quiet) {
    Write-Output '  settings.json: present, defines hooks (will not be modified)'
  } else {
    Write-Output '  settings.json: present (will not be modified)'
  }
} else {
  Write-Output '  settings.json: none'
}
Write-Output ''

# ------------------------------------------------------------------ plan
$plan = New-Object System.Collections.ArrayList
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $Src 'agents') -Recurse -File -Filter '*.md' | Sort-Object FullName)) {
  $rel = Get-Rel $Src $f.FullName
  [void]$plan.Add(@{ Rel = $rel; Dest = $rel })
}
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $Src 'skills') -Recurse -File | Sort-Object FullName)) {
  $rel = Get-Rel $Src $f.FullName
  [void]$plan.Add(@{ Rel = $rel; Dest = $rel })
}
[void]$plan.Add(@{ Rel = 'rules/development-framework.md'; Dest = 'rules/development-framework.md' })
foreach ($f in (Get-ChildItem -LiteralPath (Join-Path $Src 'docs') -Recurse -File | Sort-Object FullName)) {
  $rel = Get-Rel $Src $f.FullName
  [void]$plan.Add(@{ Rel = $rel; Dest = "ucdf/$rel" })
}

function Test-AgentNameTaken([string]$Name, [string]$OwnDest) {
  $dir = Join-Path $Target 'agents'
  if (-not (Test-Path -LiteralPath $dir)) { return $false }
  $pattern = '^name:\s*' + [regex]::Escape($Name) + '\s*$'
  foreach ($f in (Get-ChildItem -LiteralPath $dir -Recurse -File -Filter '*.md')) {
    if ($f.FullName -eq $OwnDest) { continue }
    if (Select-String -LiteralPath $f.FullName -Pattern $pattern -CaseSensitive -Quiet) { return $true }
  }
  return $false
}

$new = 0; $same = 0; $conflict = 0; $installed = 0
$conflicts = New-Object System.Collections.ArrayList
$logLines = New-Object System.Collections.ArrayList

foreach ($item in $plan) {
  $srcFile = Join-Path $Src $item.Rel
  $dest = Join-Path $Target $item.Dest
  $status = 'new'
  if (Test-Path -LiteralPath $dest) {
    if ((Get-Hash $srcFile) -eq (Get-Hash $dest)) { $status = 'same' } else { $status = 'conflict' }
  } elseif ($item.Rel -like 'agents/*') {
    $name = [System.IO.Path]::GetFileNameWithoutExtension($item.Rel)
    if (Test-AgentNameTaken $name $dest) { $status = 'name-conflict' }
  }
  switch ($status) {
    'same' { $same++ }
    'conflict' {
      $conflict++
      [void]$conflicts.Add("  $($item.Dest) (a different file already exists; skipped)")
    }
    'name-conflict' {
      $conflict++
      [void]$conflicts.Add("  $($item.Dest) (another agent already uses this name; skipped)")
    }
    'new' {
      $new++
      if ($Apply) {
        $destDir = Split-Path -Parent $dest
        if (-not (Test-Path -LiteralPath $destDir)) { [void](New-Item -ItemType Directory -Path $destDir -Force) }
        Copy-Item -LiteralPath $srcFile -Destination $dest
        [void]$logLines.Add("$(Get-Hash $dest)  $($item.Dest)")
        $installed++
      }
    }
  }
}

if ($Apply -and $logLines.Count -gt 0) {
  if (-not (Test-Path -LiteralPath $LogDir)) { [void](New-Item -ItemType Directory -Path $LogDir -Force) }
  $existing = @()
  if (Test-Path -LiteralPath $Log) { $existing = @([System.IO.File]::ReadAllLines($Log)) }
  $all = @($existing) + @($logLines)
  [System.IO.File]::WriteAllText($Log, (($all -join "`n") + "`n"), $Utf8NoBom)
}

Write-Output 'Plan:'
Write-Output "  New files:               $new"
Write-Output "  Already installed:       $same"
Write-Output "  Skipped (conflicts):     $conflict"
if ($conflicts.Count -gt 0) {
  Write-Output ''
  Write-Output 'Conflicts (your existing files were left untouched):'
  $conflicts | ForEach-Object { Write-Output $_ }
}
Write-Output ''
if ($Apply) {
  Write-Output "Installed $installed file(s). Install log: $Log"
  Write-Output 'Next: restart Claude Code, then run /agents and /doctor to confirm everything loaded.'
} else {
  Write-Output 'Dry run complete. Nothing was written. Re-run with -Apply to install.'
}
