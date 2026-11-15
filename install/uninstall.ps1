<#
.SYNOPSIS
  Universal Claude Development Framework uninstaller for Windows (also runs on PowerShell 7 for macOS and Linux).

.DESCRIPTION
  .\install\uninstall.ps1                dry run: report only, removes nothing
  .\install\uninstall.ps1 -Apply         remove files recorded in the install log
  .\install\uninstall.ps1 -Target DIR    use DIR instead of %USERPROFILE%\.claude

  Removes only files listed in the install log, and only when they are unchanged since
  installation. Files you edited are kept and reported. Nothing else is touched.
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

$LogDir = Join-Path $Target 'ucdf'
$Log = Join-Path $LogDir 'installed-files.txt'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Get-Hash([string]$Path) {
  (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Remove-IfEmpty([string]$Dir) {
  if ((Test-Path -LiteralPath $Dir) -and
      (@(Get-ChildItem -LiteralPath $Dir -Force).Count -eq 0)) {
    Remove-Item -LiteralPath $Dir
  }
}

$mode = if ($Apply) { 'apply' } else { 'dry run (no files will be removed)' }
Write-Output 'Universal Claude Development Framework uninstaller'
Write-Output "Mode:   $mode"
Write-Output "Target: $Target"
Write-Output ''

if (-not (Test-Path -LiteralPath $Log)) {
  Write-Output "No install log found at $Log. Nothing to do."
  exit 0
}

$removed = 0; $missing = 0; $kept = 0
$keptList = New-Object System.Collections.ArrayList
$remain = New-Object System.Collections.ArrayList

foreach ($line in [System.IO.File]::ReadAllLines($Log)) {
  if (-not $line.Trim()) { continue }
  $idx = $line.IndexOf('  ')
  if ($idx -lt 1) { continue }
  $recorded = $line.Substring(0, $idx)
  $rel = $line.Substring($idx + 2)
  if ($rel.StartsWith('/') -or $rel.Contains('..') -or $rel.Contains(':')) {
    Write-Output "  ignoring unsafe log entry: $rel"
    continue
  }
  $file = Join-Path $Target $rel
  if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { $missing++; continue }
  if ((Get-Hash $file) -eq $recorded) {
    $removed++
    if ($Apply) {
      Remove-Item -LiteralPath $file
      Remove-IfEmpty (Split-Path -Parent $file)
    }
  } else {
    $kept++
    [void]$keptList.Add("  $rel")
    [void]$remain.Add($line)
  }
}

$verb = if ($Apply) { 'removed' } else { 'to remove' }
Write-Output "Unchanged framework files ${verb}: $removed"
Write-Output "Already absent:            $missing"
Write-Output "Modified since install (kept): $kept"
if ($keptList.Count -gt 0) {
  Write-Output ''
  Write-Output 'Kept because you changed them:'
  $keptList | ForEach-Object { Write-Output $_ }
}
Write-Output ''
if ($Apply) {
  if ($remain.Count -gt 0) {
    [System.IO.File]::WriteAllText($Log, (($remain -join "`n") + "`n"), $Utf8NoBom)
    Write-Output "Install log updated to list only the kept files: $Log"
  } else {
    Remove-Item -LiteralPath $Log
    Remove-IfEmpty (Join-Path $LogDir 'docs')
    Remove-IfEmpty $LogDir
    Write-Output 'Framework removed.'
  }
} else {
  Write-Output 'Dry run complete. Nothing was removed. Re-run with -Apply to uninstall.'
}
