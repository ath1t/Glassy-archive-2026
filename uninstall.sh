#!/usr/bin/env bash
# Remove the Glassy / Liquid Glass extension installed by get.sh.
set -euo pipefail
UUID="liquid-glass@thinkingcoding1231.gmail.com"
EXT_DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
if command -v gnome-extensions >/dev/null 2>&1; then
  gnome-extensions disable "$UUID" 2>/dev/null || true
fi
rm -rf "$EXT_DEST"
# Revert preset markers and theme (traffic lights, accent, button layout).
rm -f "$HOME/.local/share/glassy/"*preset* 2>/dev/null || true
HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$HERE/reset.sh" ] && bash "$HERE/reset.sh" || true
echo "Glassy removed. Log out/in if the Shell still shows glass."
