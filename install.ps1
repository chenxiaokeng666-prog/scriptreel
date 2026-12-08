# Installs ScriptReel as a Claude Code skill on Windows (user scope) and runs setup.ps1.
#   powershell -ExecutionPolicy Bypass -File install.ps1              -> %USERPROFILE%\.claude\skills\scriptreel
#   powershell -ExecutionPolicy Bypass -File install.ps1 D:\skills    -> D:\skills\scriptreel
$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path (Split-Path -Parent $MyInvocation.MyCommand.Path)).Path
$Base = if ($args.Count -gt 0) { $args[0] } else { Join-Path $env:USERPROFILE '.claude\skills' }
$Dest = Join-Path $Base 'scriptreel'
if ($Root -ne $Dest) {
  if (Test-Path $Dest) { Remove-Item -Recurse -Force $Dest }
  New-Item -ItemType Directory -Force -Path $Dest | Out-Null
  Get-ChildItem -Force $Root | Where-Object { $_.Name -ne '.git' } | ForEach-Object { Copy-Item -Recurse -Force $_.FullName $Dest }
  Get-ChildItem (Join-Path $Dest 'docs') -Include *.mp4, *.gif -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force
}
& (Join-Path $Dest 'setup.ps1')
Write-Host "installed skill -> $Dest   (CLI: $Dest\bin\reel.cmd)"
