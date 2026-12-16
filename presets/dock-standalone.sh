#!/usr/bin/env bash
# Dash to Dock only, from ubuntu/dash-to-dock. No Liquid Glass, no settings.
set -uo pipefail
UUID="dash-to-dock@micxgx.gmail.com"
DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
SRC="https://github.com/ubuntu/dash-to-dock.git"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
echo "downloading Dash to Dock from ubuntu/dash-to-dock..."
git clone --depth 1 "$SRC" "$tmp/src" || { echo "clone failed: $SRC" >&2; exit 1; }
rm -rf "$DEST"; mkdir -p "$DEST"
# Copy extension files (skip repo-only dirs).
(cd "$tmp/src" && tar --exclude=.git --exclude=.github -cf - .) | (cd "$DEST" && tar -xf -)
[ -f "$DEST/metadata.json" ] || { echo "install failed: metadata.json missing in $DEST" >&2; exit 1; }
[ -d "$DEST/schemas" ] && command -v glib-compile-schemas >/dev/null 2>&1 && glib-compile-schemas "$DEST/schemas" 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions disable ubuntu-dock@ubuntu.com 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions disable liquid-glass@thinkingcoding1231.gmail.com 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions enable "$UUID" 2>/dev/null || true
# Queue in enabled-extensions for Wayland first load.
python3 - "$UUID" <<'PY' 2>/dev/null || true
import ast, subprocess, sys
cur = subprocess.check_output(['gsettings','get','org.gnome.shell','enabled-extensions'], text=True).strip()
try: lst = ast.literal_eval(cur.replace('@as ',''))
except Exception: lst = []
lst = [x for x in lst if x not in ('ubuntu-dock@ubuntu.com','liquid-glass@thinkingcoding1231.gmail.com')]
if sys.argv[1] not in lst: lst.append(sys.argv[1])
subprocess.run(['gsettings','set','org.gnome.shell','enabled-extensions',str(lst)])
PY
echo "✓ Dash to Dock installed to $DEST"
echo "Log out and back in (Wayland) for GNOME Shell to load it."
