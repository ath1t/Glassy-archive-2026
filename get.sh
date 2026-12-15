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

# GNOME Shell 46-51 only (metadata.json shell-version).
if command -v gnome-shell >/dev/null 2>&1; then
  SHELL_MAJOR="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
  if [ -n "$SHELL_MAJOR" ] && { [ "$SHELL_MAJOR" -lt 46 ] || [ "$SHELL_MAJOR" -gt 51 ]; }; then
    echo "Glassy needs GNOME Shell 46-51; found $SHELL_MAJOR. Aborting." >&2
    exit 1
  fi
fi

banner
progress 10 "downloading Glassy"
mkdir -p "$(dirname "$DEST")"
if command -v git >/dev/null 2>&1; then
  if [ -d "$DEST/.git" ]; then
    # Hard-sync to upstream main: survives history rewrites / repo
    # replacement, where pull --ff-only fails on diverging branches.
    if ! { git -C "$DEST" fetch -q --depth 1 origin main \
           && git -C "$DEST" reset -q --hard FETCH_HEAD; }; then
      rm -rf "$DEST"
      git clone --depth 1 -q https://github.com/ath1t/Glassy.git "$DEST"
    fi
  else
    # Never delete a directory that is not ours.
    if [ -e "$DEST" ] && [ ! -f "$DEST/get.sh" ]; then
      echo "$DEST exists and is not a Glassy checkout. Move it aside or set GLASSY_HOME." >&2
      exit 1
    fi
    rm -rf "$DEST"
    git clone --depth 1 -q https://github.com/ath1t/Glassy.git "$DEST"
  fi
else
  TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
  TARBALL="$TMP/glassy.tar.gz"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL https://codeload.github.com/ath1t/Glassy/tar.gz/refs/heads/main -o "$TARBALL"
  elif command -v wget >/dev/null 2>&1; then
    wget -q https://codeload.github.com/ath1t/Glassy/tar.gz/refs/heads/main -O "$TARBALL"
  else
    echo "Need git, curl or wget to download Glassy." >&2; exit 1
  fi
  tar -xzf "$TARBALL" -C "$TMP"
  if [ -e "$DEST" ] && [ ! -f "$DEST/get.sh" ]; then
    echo "$DEST exists and is not a Glassy checkout. Move it aside or set GLASSY_HOME." >&2
    exit 1
  fi
  rm -rf "$DEST"; mv "$TMP/Glassy-main" "$DEST"
fi

if [ ! -d "$DEST/$UUID" ]; then
  echo "Download incomplete: $DEST/$UUID missing. Delete $DEST and retry." >&2
  exit 1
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
ENABLED=0
if command -v gnome-extensions >/dev/null 2>&1; then
  gnome-extensions enable "$UUID" 2>/dev/null && ENABLED=1 || true
fi
if [ "$ENABLED" -eq 0 ] && command -v gsettings >/dev/null 2>&1; then
  # Queue it in enabled-extensions so it turns on at next login.
  CURRENT="$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo '[]')"
  case "$CURRENT" in
    *"$UUID"*) ENABLED=1 ;;
    "@as []"|"[]")
      gsettings set org.gnome.shell enabled-extensions "['$UUID']" && ENABLED=1 || true ;;
    *)
      gsettings set org.gnome.shell enabled-extensions "${CURRENT%]}, '$UUID']" && ENABLED=1 || true ;;
  esac
fi
progress 100 "done"
echo "✨ Glassy installed. Tune it in the extension preferences (Effects page)."
echo "First install on Wayland needs a log out/in before the Shell loads it."
echo "Undo: bash $DEST/uninstall.sh"
