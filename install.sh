#!/usr/bin/env bash
# Glassy local installer: run from a clone of ath1t/Glassy.
# For the one-line install see get.sh.
set -euo pipefail
UUID="liquid-glass@thinkingcoding1231.gmail.com"
SRC="$(cd "$(dirname "$0")" && pwd)/$UUID"
EXT_DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
[ -d "$SRC" ] || { echo "Extension folder not found: $SRC" >&2; exit 1; }
if command -v gnome-shell >/dev/null 2>&1; then
  SHELL_MAJOR="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
  if [ -n "$SHELL_MAJOR" ] && { [ "$SHELL_MAJOR" -lt 46 ] || [ "$SHELL_MAJOR" -gt 51 ]; }; then
    echo "Glassy needs GNOME Shell 46-51; found $SHELL_MAJOR. Aborting." >&2; exit 1
  fi
fi
mkdir -p "$(dirname "$EXT_DEST")"
rm -rf "$EXT_DEST"
cp -r "$SRC" "$EXT_DEST"
if command -v glib-compile-schemas >/dev/null 2>&1 && [ -d "$EXT_DEST/schemas" ]; then
  glib-compile-schemas "$EXT_DEST/schemas" 2>/dev/null || true
fi
if [ ! -f "$EXT_DEST/resources.gresource" ] && command -v glib-compile-resources >/dev/null 2>&1; then
  (cd "$EXT_DEST" && glib-compile-resources resources.gresource.xml 2>/dev/null) || true
fi
if command -v gnome-extensions >/dev/null 2>&1; then
  gnome-extensions enable "$UUID" 2>/dev/null || true
fi
if [ "${GLASSY_PRESET:-macos}" = "macos" ]; then
  bash "$(dirname "$0")/presets/macos.sh" || true
fi
echo "✨ Glassy installed. Log out/in on Wayland if it does not appear."
echo "Undo: bash uninstall.sh"
