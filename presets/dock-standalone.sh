#!/usr/bin/env bash
# Dash to Dock standalone (no Liquid Glass): install + macOS-style settings.
set -uo pipefail
UUID="dash-to-dock@micxgx.gmail.com"
DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
if [ ! -d "$DEST" ]; then
  tmp="$(mktemp -d)"
  url="https://extensions.gnome.org/extension-data/dash-to-dockmicxgx.gmail.com.v100.shell-extension.zip"
  echo "downloading Dash to Dock..."
  if command -v curl >/dev/null 2>&1; then curl -fsSL "$url" -o "$tmp/dock.zip" || { echo "download failed; install manually: https://extensions.gnome.org/extension/307/dash-to-dock/" >&2; exit 1; }
  elif command -v wget >/dev/null 2>&1; then wget -q "$url" -O "$tmp/dock.zip" || { echo "download failed" >&2; exit 1; }
  else echo "need curl or wget" >&2; exit 1; fi
  mkdir -p "$DEST"
  if command -v unzip >/dev/null 2>&1; then unzip -qo "$tmp/dock.zip" -d "$DEST"
  else python3 -c 'import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$tmp/dock.zip" "$DEST"; fi
  rm -rf "$tmp"
fi
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions enable "$UUID" 2>/dev/null || true
export GSETTINGS_SCHEMA_DIR="$DEST/schemas${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}"
D=org.gnome.shell.extensions.dash-to-dock
gsettings set $D dock-position BOTTOM 2>/dev/null || true
gsettings set $D extend-height false 2>/dev/null || true
gsettings set $D dash-max-icon-size 44 2>/dev/null || true
gsettings set $D custom-theme-shrink true 2>/dev/null || true
gsettings set $D running-indicator-style DOTS 2>/dev/null || true
echo "✓ Dash to Dock installed (standalone, no Liquid Glass). Log out/in if not visible."
