#!/usr/bin/env bash
# Dash to Dock standalone from ubuntu/dash-to-dock (no Liquid Glass, no settings).
set -uo pipefail
UUID="dash-to-dock@micxgx.gmail.com"
DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
SRC="https://github.com/ubuntu/dash-to-dock.git"
if [ ! -d "$DEST" ]; then
  tmp="$(mktemp -d)"
  echo "downloading Dash to Dock from ubuntu/dash-to-dock..."
  if command -v git >/dev/null 2>&1; then
    git clone --depth 1 "$SRC" "$tmp/src" || { echo "clone failed: $SRC" >&2; exit 1; }
    (cd "$tmp/src" && make install INSTALLBASE="$HOME/.local/share/gnome-shell/extensions") \
      || { mkdir -p "$DEST"; cp -r "$tmp/src"/* "$DEST"/; }
  else
    echo "need git to install from $SRC" >&2; exit 1
  fi
  rm -rf "$tmp"
fi
# Avoid two docks: disable Ubuntu Dock if present.
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions disable ubuntu-dock@ubuntu.com 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions enable "$UUID" 2>/dev/null || true
echo "✓ Dash to Dock installed from ubuntu/dash-to-dock (standalone). Log out/in if not visible."
