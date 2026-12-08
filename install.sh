#!/usr/bin/env bash
# Installs ScriptReel as a Claude Code skill (user scope) and runs setup.
#   ./install.sh              -> ~/.claude/skills/scriptreel
#   ./install.sh /other/dir   -> /other/dir/scriptreel
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$HOME/.claude/skills}/scriptreel"
mkdir -p "$(dirname "$DEST")"
if [ "$ROOT" != "$DEST" ]; then
  rm -rf "$DEST"; mkdir -p "$DEST"
  ( cd "$ROOT" && tar --exclude .git --exclude 'docs/*.mp4' --exclude 'docs/*.gif' -cf - . ) | ( cd "$DEST" && tar -xf - )
fi
chmod +x "$DEST/bin/reel" "$DEST/setup.sh"
"$DEST/setup.sh"
echo "✓ installed skill -> $DEST   (CLI: $DEST/bin/reel)"
