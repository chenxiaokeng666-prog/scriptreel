# ScriptReel setup for Windows (PowerShell). User scope only: no admin rights, nothing global.
#   Python 3.11 env: chatterbox-tts (PyTorch), faster-whisper, imageio-ffmpeg  -> %LOCALAPPDATA%\scriptreel\.venv
#   three.js (pinned, integrity-checked from the npm registry)                  -> %LOCALAPPDATA%\scriptreel\vendor\three
# Needs: Node 22+, Google Chrome or Microsoft Edge, uv (winget install --id astral-sh.uv -e).
# Run:   powershell -ExecutionPolicy Bypass -File setup.ps1
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ReelHome = if ($env:REEL_HOME) { $env:REEL_HOME } else { Join-Path $env:LOCALAPPDATA 'scriptreel' }
$ThreeVersion = '0.160.0'
$ThreeSha512 = 'sha512-DLU8lc0zNIPkM7rH5/e1Ks1Z8tWCGRq6g8mPowdDJpw1CFBJMU7UoJjC6PefXW7z//SSl0b2+GCw14LB+uDhng=='
New-Item -ItemType Directory -Force -Path (Join-Path $ReelHome 'vendor') | Out-Null

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Need Node 22+ (https://nodejs.org)' }
$uvCmd = Get-Command uv -ErrorAction SilentlyContinue
if ($uvCmd) { $uv = $uvCmd.Source }
elseif (Test-Path (Join-Path $env:USERPROFILE '.local\bin\uv.exe')) { $uv = Join-Path $env:USERPROFILE '.local\bin\uv.exe' }
else { throw 'Need uv: winget install --id astral-sh.uv -e   (then open a new terminal)' }

Write-Host '>> voice env (PyTorch backend: CPU, or CUDA if you install a CUDA build of torch yourself)'
$venv = Join-Path $ReelHome '.venv'
$py = Join-Path $venv 'Scripts\python.exe'
if (-not (Test-Path $py)) { & $uv venv --python 3.11 $venv; if ($LASTEXITCODE) { throw 'uv venv failed' } }
& $uv pip install --python $py 'chatterbox-tts==0.1.7' 'faster-whisper==1.2.1' 'imageio-ffmpeg==0.7.0' 'setuptools==75.8.0' pillow scipy
if ($LASTEXITCODE) { throw 'package install failed' }

Write-Host ">> three.js $ThreeVersion"
$three = Join-Path $ReelHome 'vendor\three'
if (-not (Test-Path (Join-Path $three 'three.module.js'))) {
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ('reel-' + [guid]::NewGuid())
  New-Item -ItemType Directory -Path $tmp | Out-Null
  Push-Location $tmp
  try { npm pack --silent "three@$ThreeVersion" | Out-Null } finally { Pop-Location }
  $tgz = Join-Path $tmp "three-$ThreeVersion.tgz"
  $hex = (Get-FileHash -Algorithm SHA512 $tgz).Hash
  $bytes = New-Object byte[] ($hex.Length / 2)
  for ($i = 0; $i -lt $bytes.Length; $i++) { $bytes[$i] = [Convert]::ToByte($hex.Substring($i * 2, 2), 16) }
  if (('sha512-' + [Convert]::ToBase64String($bytes)) -ne $ThreeSha512) { throw 'three.js integrity mismatch' }
  tar -xzf $tgz -C $tmp
  New-Item -ItemType Directory -Force -Path (Join-Path $three 'addons\environments') | Out-Null
  Copy-Item (Join-Path $tmp 'package\build\three.module.js'), (Join-Path $tmp 'package\LICENSE') -Destination $three
  Copy-Item (Join-Path $tmp 'package\examples\jsm\environments\RoomEnvironment.js') -Destination (Join-Path $three 'addons\environments')
  Remove-Item -Recurse -Force $tmp
}

& $py -c "import torch, imageio_ffmpeg; print('ready - voice on PyTorch', 'cuda' if torch.cuda.is_available() else 'cpu', '| ffmpeg', imageio_ffmpeg.get_ffmpeg_version())"
Write-Host "  try:  $Root\bin\reel.cmd new my-film --auto   then   $Root\bin\reel.cmd all my-film"
