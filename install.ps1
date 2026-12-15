# Install the fused rule globally for Claude Code and Antigravity.
# Usage: powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'rule.md'
if (-not (Test-Path $src)) { throw "Missing rule file: $src" }
$srcText = (Get-Content -Raw $src) -replace "`r`n", "`n"

foreach ($dst in @("$HOME\.claude\CLAUDE.md", "$HOME\.gemini\AGENTS.md")) {
  $dir = Split-Path -Parent $dst
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  if (Test-Path $dst) {
    $curText = (Get-Content -Raw $dst) -replace "`r`n", "`n"
    if ($curText -eq $srcText) {
      Write-Output "OK    already up to date: $dst"
      continue
    }
    Copy-Item $dst "$dst.bak" -Force
    Write-Output "INFO  backed up previous file to $dst.bak"
  }
  Copy-Item $src $dst -Force
  Write-Output "OK    installed $dst"
}
