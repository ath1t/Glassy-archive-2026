#!/usr/bin/env bash
# Standalone GNOME extension installer (no Liquid Glass, no settings).
# Usage: extension-standalone.sh <uuid> <ego-id>
set -uo pipefail
UUID="${1:?uuid required}"; EGO_ID="${2:?extensions.gnome.org id required}"
DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
shell_ver="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || echo 46)"
url="https://extensions.gnome.org/download-extension/${UUID}.shell-extension.zip?version_tag=$(curl -fsSL "https://extensions.gnome.org/extension-info/?pk=${EGO_ID}&shell_version=${shell_ver}" 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin).get("version_tag",""))' 2>/dev/null)"
echo "downloading $UUID from extensions.gnome.org..."
curl -fsSL "$url" -o "$tmp/ext.zip" || { echo "download failed: https://extensions.gnome.org/extension/${EGO_ID}/" >&2; exit 1; }
rm -rf "$DEST"; mkdir -p "$DEST"
if command -v unzip >/dev/null 2>&1; then unzip -qo "$tmp/ext.zip" -d "$DEST"
else python3 -c 'import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$tmp/ext.zip" "$DEST"; fi
[ -f "$DEST/metadata.json" ] || { echo "install failed: metadata.json missing" >&2; exit 1; }
[ -d "$DEST/schemas" ] && command -v glib-compile-schemas >/dev/null 2>&1 && glib-compile-schemas "$DEST/schemas" 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions enable "$UUID" 2>/dev/null || true
python3 - "$UUID" <<'PY' 2>/dev/null || true
import ast, subprocess, sys
cur = subprocess.check_output(['gsettings','get','org.gnome.shell','enabled-extensions'], text=True).strip()
try: lst = ast.literal_eval(cur.replace('@as ',''))
except Exception: lst = []
if sys.argv[1] not in lst: lst.append(sys.argv[1])
subprocess.run(['gsettings','set','org.gnome.shell','enabled-extensions',str(lst)])
PY
echo "✓ $UUID installed. Log out/in if not visible."
