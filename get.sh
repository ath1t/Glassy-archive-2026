#!/usr/bin/env bash
# Glassy one-line installer.
#
#   curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash
#
# Downloads Glassy (the Liquid Glass GNOME Shell extension) and installs
# it user-level: no sudo, no apt. Undo: bash uninstall.sh, or
#   gnome-extensions disable liquid-glass@thinkingcoding1231.gmail.com
#   rm -rf ~/.local/share/gnome-shell/extensions/liquid-glass@thinkingcoding1231.gmail.com
set -euo pipefail

UUID="liquid-glass@thinkingcoding1231.gmail.com"
DEST="${GLASSY_HOME:-$HOME/.local/share/glassy/repo}"
EXT_DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"

# --- CLI animation (real terminals only) ---------------------------------------
ANIMATED=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != "dumb" ] \
   && [ "${GLASSY_NO_ANIMATION:-0}" != "1" ]; then
  ANIMATED=1
fi
banner() {
  if [ "$ANIMATED" -eq 1 ]; then
    for f in G Gl Gla Glas Glass Glassy "Glassy ✨"; do
      printf '\r\033[1m\033[38;5;81m%s\033[0m\033[K' "$f"; sleep 0.05
    done
    printf '\n\033[2m Liquid Glass for GNOME Shell\033[0m\n\n'
  else
    echo "Glassy - Liquid Glass for GNOME Shell"
  fi
}
progress() { # percent label
  [ "$ANIMATED" -eq 1 ] || { echo "$2"; return 0; }
  local pct="$1" width=28 filled i bar=""
  filled=$(( pct * width / 100 ))
  for ((i = 0; i < width; i++)); do
    if [ "$i" -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
  done
  printf '\r\033[38;5;81m%s\033[0m %3d%% %s\033[K' "$bar" "$pct" "$2"
  [ "$pct" -ge 100 ] && printf '\n'
  return 0
}

if [ "${GLASSY_GET_DRY_RUN:-0}" = "1" ]; then
  echo "[dry-run] would fetch Glassy into $DEST"
  echo "[dry-run] would install $UUID to $EXT_DEST and enable it"
  exit 0
fi

banner
progress 10 "downloading Glassy"
mkdir -p "$(dirname "$DEST")"
if command -v git >/dev/null 2>&1; then
  if [ -d "$DEST/.git" ]; then
    git -C "$DEST" pull --ff-only -q || true
  else
    rm -rf "$DEST"
    git clone --depth 1 -q https://github.com/ath1t/Glassy.git "$DEST"
  fi
else
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  TARBALL="$TMP/glassy.tar.gz"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL https://codeload.github.com/ath1t/Glassy/tar.gz/refs/heads/main -o "$TARBALL"
  else
    wget -q https://codeload.github.com/ath1t/Glassy/tar.gz/refs/heads/main -O "$TARBALL"
  fi
  tar -xzf "$TARBALL" -C "$TMP"
  rm -rf "$DEST"; mv "$TMP/Glassy-main" "$DEST"
fi

progress 55 "installing extension"
mkdir -p "$(dirname "$EXT_DEST")"
rm -rf "$EXT_DEST"
cp -r "$DEST/$UUID" "$EXT_DEST"
if command -v glib-compile-schemas >/dev/null 2>&1 && [ -d "$EXT_DEST/schemas" ]; then
  glib-compile-schemas "$EXT_DEST/schemas" 2>/dev/null || true
fi
if [ ! -f "$EXT_DEST/resources.gresource" ] && command -v glib-compile-resources >/dev/null 2>&1; then
  (cd "$EXT_DEST" && glib-compile-resources resources.gresource.xml 2>/dev/null) || true
fi

progress 85 "enabling"
if command -v gnome-extensions >/dev/null 2>&1; then
  gnome-extensions enable "$UUID" 2>/dev/null \
    || echo "Could not enable yet - log out/in, then: gnome-extensions enable $UUID"
fi
progress 100 "done"
echo "✨ Glassy is on. Tune it in the extension preferences (Effects page)."
echo "If it does not appear, log out and back in (Wayland)."
echo "Undo: bash $DEST/uninstall.sh"
