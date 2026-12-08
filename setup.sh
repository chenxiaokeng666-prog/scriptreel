#!/usr/bin/env bash
# ScriptReel setup for macOS and Linux (Windows: setup.ps1). User scope only: no sudo, nothing global.
#   Apple Silicon Mac : Python 3.12 env with mlx-audio (voice on the Apple GPU) + Swift/AVFoundation tools
#   Linux, Intel Mac  : Python 3.11 env with chatterbox-tts (PyTorch, CUDA if present) + faster-whisper + ffmpeg (imageio-ffmpeg)
#   both              : three.js (pinned, integrity-checked from the npm registry) -> $REEL_HOME/vendor/three
#   override          : REEL_BACKEND=torch ./setup.sh   (use the PyTorch backend on any machine)
# Voice models download on first use into ~/.cache/huggingface (several GB).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REEL_HOME="${REEL_HOME:-$HOME/.local/share/scriptreel}"
THREE_VERSION=0.160.0
THREE_SHA512="sha512-DLU8lc0zNIPkM7rH5/e1Ks1Z8tWCGRq6g8mPowdDJpw1CFBJMU7UoJjC6PefXW7z//SSl0b2+GCw14LB+uDhng=="
mkdir -p "$REEL_HOME/bin" "$REEL_HOME/vendor"

command -v node >/dev/null || { echo "need Node 22+ (https://nodejs.org)"; exit 1; }
BACKEND="${REEL_BACKEND:-}"
if [ -z "$BACKEND" ]; then
  if [ "$(uname -s)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then BACKEND=mlx; else BACKEND=torch; fi
fi
if [ "$BACKEND" = "mlx" ]; then command -v swiftc >/dev/null || { echo "need Xcode command line tools: xcode-select --install"; exit 1; }; fi
UV="$(command -v uv || echo "$HOME/.local/bin/uv")"
[ -x "$UV" ] || { echo "need uv (https://docs.astral.sh/uv/)"; exit 1; }

echo "» voice env ($BACKEND backend)"
if [ "$BACKEND" = "mlx" ]; then
  [ -x "$REEL_HOME/.venv/bin/python" ] || "$UV" venv --python 3.12 "$REEL_HOME/.venv"
  "$UV" pip install --python "$REEL_HOME/.venv/bin/python" "mlx-audio[tts]==0.6.6" pillow
  echo "» swift tools"
  for t in encode probe stretch; do swiftc -O "$ROOT/engine/$t.swift" -o "$REEL_HOME/bin/$t" 2>/dev/null || swiftc -O "$ROOT/engine/$t.swift" -o "$REEL_HOME/bin/$t"; done
else
  [ -x "$REEL_HOME/.venv/bin/python" ] || "$UV" venv --python 3.11 "$REEL_HOME/.venv"
  "$UV" pip install --python "$REEL_HOME/.venv/bin/python" "chatterbox-tts==0.1.7" "faster-whisper==1.2.1" "imageio-ffmpeg==0.7.0" "setuptools==75.8.0" pillow scipy
  # Linux: the PyPI torch wheel already includes CUDA, so an NVIDIA GPU is used automatically. Everything comes from PyPI.
fi

echo "» three.js $THREE_VERSION"
if [ ! -f "$REEL_HOME/vendor/three/three.module.js" ]; then
  TMP="$(mktemp -d)"; ( cd "$TMP" && npm pack --silent "three@$THREE_VERSION" >/dev/null 2>&1 )
  GOT="sha512-$(openssl dgst -sha512 -binary "$TMP/three-$THREE_VERSION.tgz" | base64)"
  [ "$GOT" = "$THREE_SHA512" ] || { echo "three.js integrity mismatch"; exit 1; }
  tar -xzf "$TMP/three-$THREE_VERSION.tgz" -C "$TMP"; D="$REEL_HOME/vendor/three"; mkdir -p "$D/addons/environments"
  cp "$TMP/package/build/three.module.js" "$TMP/package/LICENSE" "$D/"
  cp "$TMP/package/examples/jsm/environments/RoomEnvironment.js" "$D/addons/environments/"
  rm -rf "$TMP"
fi

chmod +x "$ROOT/bin/reel"
if [ "$BACKEND" = "mlx" ]; then "$REEL_HOME/.venv/bin/python" -c "import mlx.core as mx; print('✓ ready — voice on MLX', mx.default_device())"
else "$REEL_HOME/.venv/bin/python" -c "import torch, imageio_ffmpeg; print('✓ ready — voice on PyTorch', 'cuda' if torch.cuda.is_available() else 'cpu', '| ffmpeg', imageio_ffmpeg.get_ffmpeg_version())"; fi
echo "  try:  $ROOT/bin/reel new my-film && $ROOT/bin/reel all my-film"
