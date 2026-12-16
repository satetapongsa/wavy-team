# Install wavy-team on Windows.
#   powershell -ExecutionPolicy Bypass -File install.ps1            -> all projects
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Project   -> this project only
#   powershell -ExecutionPolicy Bypass -File install.ps1 -Zip       -> build wavy-team.zip for claude.ai
param([switch]$Project, [switch]$Zip)
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
if ($Zip) {
  $out = Join-Path $src 'wavy-team.zip'
  if (Test-Path $out) { Remove-Item $out }
  $tmp = Join-Path $env:TEMP 'wavy-team-pack'
  if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
  $stage = Join-Path $tmp 'wavy-team'
  New-Item -ItemType Directory -Path $stage -Force | Out-Null
  foreach ($p in 'SKILL.md','LICENSE','references','scripts','templates','tools') { Copy-Item (Join-Path $src $p) $stage -Recurse }
  Compress-Archive -Path $stage -DestinationPath $out
  Remove-Item $tmp -Recurse -Force
  Write-Host "Built $out"; exit 0
}
if ($Project) { $dest = Join-Path (Get-Location) '.claude\skills\wavy-team' }
else { $dest = Join-Path $env:USERPROFILE '.claude\skills\wavy-team' }
if ((Test-Path $dest) -and ((Resolve-Path $dest).Path -eq (Resolve-Path $src).Path)) { Write-Host "Already installed at $dest"; exit 0 }
if (Test-Path $dest) {
  $bakRoot = Join-Path (Split-Path (Split-Path $dest)) 'skills-backup'
  New-Item -ItemType Directory -Path $bakRoot -Force | Out-Null
  $bak = Join-Path $bakRoot ("wavy-team.bak-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
  Copy-Item $dest $bak -Recurse; Write-Host "Backed up old copy to $bak"
}
New-Item -ItemType Directory -Path $dest -Force | Out-Null
foreach ($p in 'SKILL.md','LICENSE','references','scripts','templates','tools') {
  $from = Join-Path $src $p
  if (Test-Path $from -PathType Container) { $to = Join-Path $dest $p; New-Item -ItemType Directory -Path $to -Force | Out-Null; Copy-Item (Join-Path $from '*') $to -Recurse -Force }
  else { Copy-Item $from $dest -Force }
}
Write-Host "Installed to $dest. Restart Claude, then type: /wavy-team status"
