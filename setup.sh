#!/usr/bin/env bash
# ScriptReel setup (macOS, Apple Silicon). User scope only: no sudo, nothing global.
#   - Python 3.12 env with mlx-audio (pinned) for the local voice      -> $REEL_HOME/.venv
#   - encoder / probe / pace tools compiled from Swift (AVFoundation)  -> $REEL_HOME/bin
#   - three.js (pinned, integrity-checked from the npm registry)       -> $REEL_HOME/vendor/three
# Voice models download on first use into ~/.cache/huggingface (~9.5 GB).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REEL_HOME="${REEL_HOME:-$HOME/.local/share/scriptreel}"
THREE_VERSION=0.160.0
THREE_SHA512="sha512-DLU8lc0zNIPkM7rH5/e1Ks1Z8tWCGRq6g8mPowdDJpw1CFBJMU7UoJjC6PefXW7z//SSl0b2+GCw14LB+uDhng=="
mkdir -p "$REEL_HOME/bin" "$REEL_HOME/vendor"

command -v node >/dev/null || { echo "need Node 22+ (https://nodejs.org)"; exit 1; }
command -v swiftc >/dev/null || { echo "need Xcode command line tools: xcode-select --install"; exit 1; }
UV="$(command -v uv || echo "$HOME/.local/bin/uv")"
[ -x "$UV" ] || { echo "need uv (https://docs.astral.sh/uv/)"; exit 1; }

echo "» voice env"
[ -x "$REEL_HOME/.venv/bin/python" ] || "$UV" venv --python 3.12 "$REEL_HOME/.venv"
"$UV" pip install --python "$REEL_HOME/.venv/bin/python" "mlx-audio[tts]==0.6.6" pillow

echo "» swift tools"
for t in encode probe stretch; do swiftc -O "$ROOT/engine/$t.swift" -o "$REEL_HOME/bin/$t" 2>/dev/null || swiftc -O "$ROOT/engine/$t.swift" -o "$REEL_HOME/bin/$t"; done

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
"$REEL_HOME/.venv/bin/python" -c "import mlx.core as mx; print('✓ ready — MLX on', mx.default_device())"
echo "  try:  $ROOT/bin/reel new my-film && $ROOT/bin/reel all my-film"
