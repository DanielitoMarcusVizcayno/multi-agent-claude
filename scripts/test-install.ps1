<#
.SYNOPSIS
  Round-trip test for install.ps1 and uninstall.ps1 against a throwaway target directory.
  Never touches the real .claude folder. Compatible with Windows PowerShell 5.1 and later.

  .\scripts\test-install.ps1
#>
Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
$T = Join-Path ([System.IO.Path]::GetTempPath()) ("ucdf-test-" + [System.Guid]::NewGuid().ToString('N'))
$Target = Join-Path $T 'claude home'   # the space is deliberate
$script:Fails = 0
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Check([string]$Description, [bool]$Ok) {
  if ($Ok) { Write-Output "  ok   $Description" } else { Write-Output "  FAIL $Description"; $script:Fails++ }
}
function Count([string]$Dir, [string]$Filter) {
  if (Test-Path -LiteralPath $Dir) { @(Get-ChildItem -LiteralPath $Dir -Recurse -File -Filter $Filter).Count } else { 0 }
}
function Put([string]$Rel, [string]$Text) {
  $p = Join-Path $Target $Rel
  [void](New-Item -ItemType Directory -Path (Split-Path -Parent $p) -Force)
  [System.IO.File]::WriteAllText($p, $Text, $Utf8NoBom)
}
function Snapshot {
  (Get-ChildItem -LiteralPath $Target -Recurse -File | Sort-Object FullName |
    ForEach-Object { $_.FullName + ':' + (Get-FileHash -Algorithm SHA256 -LiteralPath $_.FullName).Hash }) -join '|'
}
function LogCount { @([System.IO.File]::ReadAllLines((Join-Path $Target 'ucdf/installed-files.txt')) | Where-Object { $_.Trim() }).Count }

try {
  # Pre-existing user configuration that must survive untouched.
  Put 'CLAUDE.md' "my global instructions`n"
  Put 'settings.json' "{`"hooks`":{}}`n"
  Put 'agents/my-reviewer.md' "---`nname: code-reviewer`ndescription: mine`n---`nmy own reviewer`n"
  Put 'skills/debugging/SKILL.md' "---`nname: debugging`ndescription: mine`n---`nmy own skill`n"
  Put 'rules/personal.md' "my rule`n"
  $before = Snapshot

  Write-Output '1. Dry run writes nothing'
  $dry = & (Join-Path $Root 'install/install.ps1') -Target $Target | Out-String
  Check 'target unchanged after dry run' ($before -eq (Snapshot))
  Check 'no install log created' (-not (Test-Path -LiteralPath (Join-Path $Target 'ucdf')))
  Check 'two conflicts detected (agent name, skill file)' ($dry -match 'Skipped \(conflicts\):\s+2')

  Write-Output '2. Apply installs only new files'
  [void](& (Join-Path $Root 'install/install.ps1') -Apply -Target $Target | Out-String)
  Check '19 framework agents + 1 existing agent' ((Count (Join-Path $Target 'agents') '*.md') -eq 20)
  Check 'agent with a taken name was skipped' (-not (Test-Path -LiteralPath (Join-Path $Target 'agents/code-reviewer.md')))
  Check '29 framework skills + 1 existing skill' ((Count (Join-Path $Target 'skills') 'SKILL.md') -eq 30)
  Check 'existing skill not overwritten' ((Get-Content -Raw -LiteralPath (Join-Path $Target 'skills/debugging/SKILL.md')) -match 'my own skill')
  Check 'orchestration rule installed' (Test-Path -LiteralPath (Join-Path $Target 'rules/development-framework.md'))
  Check 'CLAUDE.md untouched' ((Get-Content -Raw -LiteralPath (Join-Path $Target 'CLAUDE.md')) -eq "my global instructions`n")
  Check 'settings.json untouched' ((Get-Content -Raw -LiteralPath (Join-Path $Target 'settings.json')) -eq "{`"hooks`":{}}`n")
  Check 'no manifest.json in skills directory' (-not (Test-Path -LiteralPath (Join-Path $Target 'skills/manifest.json')))
  Check 'install log lists 51 files' ((LogCount) -eq 51)
  $rule = [System.IO.File]::ReadAllText((Join-Path $Target 'rules/development-framework.md'))
  Check 'installed files keep LF line endings' (-not $rule.Contains("`r"))

  Write-Output '3. Second apply is idempotent'
  $again = & (Join-Path $Root 'install/install.ps1') -Apply -Target $Target | Out-String
  Check 'no new files on second run' ($again -match 'New files:\s+0')
  Check 'install log not duplicated' ((LogCount) -eq 51)

  Write-Output '4. Uninstall keeps edited and pre-existing files'
  Add-Content -LiteralPath (Join-Path $Target 'agents/qa-engineer.md') -Value 'my local edit'
  [void](& (Join-Path $Root 'install/uninstall.ps1') -Target $Target | Out-String)
  Check 'uninstall dry run removes nothing' (Test-Path -LiteralPath (Join-Path $Target 'agents/frontend-engineer.md'))
  [void](& (Join-Path $Root 'install/uninstall.ps1') -Apply -Target $Target | Out-String)
  Check 'edited framework file kept' (Test-Path -LiteralPath (Join-Path $Target 'agents/qa-engineer.md'))
  Check 'unchanged framework agent removed' (-not (Test-Path -LiteralPath (Join-Path $Target 'agents/frontend-engineer.md')))
  Check 'framework skill folder removed' (-not (Test-Path -LiteralPath (Join-Path $Target 'skills/code-review')))
  Check 'orchestration rule removed' (-not (Test-Path -LiteralPath (Join-Path $Target 'rules/development-framework.md')))
  Check 'pre-existing agent, skill, and rule kept' ((Test-Path -LiteralPath (Join-Path $Target 'agents/my-reviewer.md')) -and
    (Test-Path -LiteralPath (Join-Path $Target 'skills/debugging/SKILL.md')) -and (Test-Path -LiteralPath (Join-Path $Target 'rules/personal.md')))
  Check 'CLAUDE.md still untouched' ((Get-Content -Raw -LiteralPath (Join-Path $Target 'CLAUDE.md')) -eq "my global instructions`n")
  Check 'install log lists only the kept file' ((LogCount) -eq 1)
}
finally {
  if (Test-Path -LiteralPath $T) { Remove-Item -LiteralPath $T -Recurse -Force }
}

Write-Output ''
if ($script:Fails -eq 0) { Write-Output 'PASS: installer round trip' } else { Write-Output "FAIL: $($script:Fails) check(s) failed"; exit 1 }
