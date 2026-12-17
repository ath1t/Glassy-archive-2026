#!/usr/bin/env bash
# Glassy one-line installer with auto-fix.
#
#   curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash
#
# Downloads Glassy (the Liquid Glass GNOME Shell extension) and installs
# it user-level: no sudo, no apt. Broken/stale installs are detected and
# repaired automatically (diverged clone, incomplete download, missing
# compiled schemas/resources, extension not enabled).
# Undo: bash ~/.local/share/glassy/repo/uninstall.sh
set -efuo pipefail
# Modular install: --only dock,quick-settings / --skip system / --list
while [ $# -gt 0 ]; do
  case "$1" in
    --only) [ $# -ge 2 ] && [ -n "$2" ] || { echo "--only needs a component list" >&2; exit 1; }; GLASSY_ONLY="$2"; GLASSY_ONLY_SET=1; shift 2 ;;
    --skip) [ $# -ge 2 ] && [ -n "$2" ] || { echo "--skip needs a component list" >&2; exit 1; }; GLASSY_SKIP="$2"; GLASSY_SKIP_SET=1; shift 2 ;;
    --list) echo "dock menubar quick-settings menus notifications traffic-lights lockscreen clock material system"; exit 0 ;;
    --reset) GLASSY_RESET=1; shift ;;
    --dock-only|--dock-standalone) GLASSY_ONLY=dock; GLASSY_ONLY_SET=1; shift ;;
    --dash-to-panel) GLASSY_EXT="dash-to-panel@jderose9.github.com 1160"; shift ;;
    --simple-taskbar) GLASSY_EXT="simple-taskbar@thiagoabeling 10448"; shift ;;
    *) echo "unknown option: $1" >&2; exit 1 ;;
  esac
done
GLASSY_ONLY="${GLASSY_ONLY:-}"; GLASSY_SKIP="${GLASSY_SKIP:-}"
GLASSY_ONLY="${GLASSY_ONLY//[[:space:]]/}"; GLASSY_SKIP="${GLASSY_SKIP//[[:space:]]/}"
export GLASSY_ONLY="${GLASSY_ONLY:-}" GLASSY_SKIP="${GLASSY_SKIP:-}"
if [ "${GLASSY_ONLY_SET:-0}" = "1" ] && [ -z "$GLASSY_ONLY" ]; then echo "--only needs a component list" >&2; exit 1; fi
if [ "${GLASSY_SKIP_SET:-0}" = "1" ] && [ -z "$GLASSY_SKIP" ]; then echo "--skip needs a component list" >&2; exit 1; fi
if [ -n "$GLASSY_ONLY" ] && [ -n "$GLASSY_SKIP" ]; then echo "use --only or --skip, not both" >&2; exit 1; fi
# Validate --skip names too (aliases normalized).
if [ -n "$GLASSY_SKIP" ]; then
  NORM=""
  OLDIFS="$IFS"; IFS=','
  for c in $GLASSY_SKIP; do
    case "$c" in
      qs) c=quick-settings ;; topbar) c=menubar ;; buttons) c=traffic-lights ;;
      osd) c=notifications ;; launcher) c=clock ;; glass) c=material ;;
      accent|fonts) c=system ;;
    esac
    case " dock menubar quick-settings menus notifications traffic-lights lockscreen clock material system " in
      *" $c "*) NORM="${NORM:+$NORM,}$c" ;;
      *) echo "unknown component: $c" >&2; exit 1 ;;
    esac
  done
  IFS="$OLDIFS"; GLASSY_SKIP="$NORM"; export GLASSY_SKIP
fi
# --skip = all components except the named ones.
if [ -z "$GLASSY_ONLY" ] && [ -n "$GLASSY_SKIP" ]; then
  GLASSY_ONLY=""
  for c in dock menubar quick-settings menus notifications traffic-lights lockscreen clock material system; do
    case ",$GLASSY_SKIP," in *",$c,"*) ;; *) GLASSY_ONLY="${GLASSY_ONLY:+$GLASSY_ONLY,}$c" ;; esac
  done
  if [ -z "$GLASSY_ONLY" ]; then echo "nothing to install: --skip named every component" >&2; exit 1; fi
  export GLASSY_ONLY
fi
# Interactive menu: no flags + a real terminal -> choose by number.
if [ -z "$GLASSY_ONLY" ] && [ -z "$GLASSY_SKIP" ] && [ "${GLASSY_RESET:-0}" != "1" ] && [ "$GLASSY_ONLY" != "dock" ] && [ -r /dev/tty ] && [ "${GLASSY_NO_MENU:-0}" != "1" ] && [ "${GLASSY_GET_DRY_RUN:-0}" = "0" ]; then
  {
    B='\033[38;2;100;180;255m'; P='\033[38;2;180;120;255m'; D='\033[2m'; N='\033[0m'; W='\033[1m'
    printf "\n${P}╭──────────────────────────────────────────────╮${N}\n"
    printf "${P}│${N}  ${W}Glassy installer${N}  ${D}choose components${N}      ${P}│${N}\n"
    printf "${P}├──────────────────────────────────────────────┤${N}\n"
    printf "${P}│${N}  ${B}[1]${N} Dock            ${B}[2]${N} Menu bar          ${P}│${N}\n"
    printf "${P}│${N}  ${B}[3]${N} Quick Settings  ${B}[4]${N} Menus             ${P}│${N}\n"
    printf "${P}│${N}  ${B}[5]${N} Notifications   ${B}[6]${N} Traffic lights    ${P}│${N}\n"
    printf "${P}│${N}  ${B}[7]${N} Lock screen     ${B}[8]${N} Clock/launcher    ${P}│${N}\n"
    printf "${P}│${N}  ${B}[9]${N} Material        ${B}[10]${N} System           ${P}│${N}\n"
    printf "${P}├──────────────────────────────────────────────┤${N}\n"
    printf "${P}│${N}  ${W}[0]${N} Everything ${D}(full macOS preset)${N}          ${P}│${N}\n"
    printf "${P}│${N}  ${B}[D]${N} Dash to Dock only  ${B}[P]${N} Dash to Panel   ${P}│\n"
    printf "${P}│${N}  ${B}[T]${N} Simple Taskbar     ${D}(standalone)${N}      ${P}│\n"
    printf "${P}│${N}  ${W}[R]${N} Reset theme ${D}(Ubuntu Yaru defaults)${N}     ${P}│${N}\n"
    printf "${P}╰──────────────────────────────────────────────╯${N}\n"
    printf "${D}comma-separated, e.g. 1,3,6${N}\n${W}Choice [0]:${N} "
  } > /dev/tty
  read -r CHOICE < /dev/tty || { echo "aborted" >&2; exit 1; }
  CHOICE="${CHOICE//[[:space:]]/}"
  case "$CHOICE" in
    ""|0) ;;
    [Rr]) GLASSY_RESET=1 ;;
    [Dd]) GLASSY_ONLY=dock ;;
    [Pp]) GLASSY_EXT="dash-to-panel@jderose9.github.com 1160" ;;
    [Tt]) GLASSY_EXT="simple-taskbar@thiagoabeling 10448" ;;
    *)
      GLASSY_ONLY=""
      OLDIFS="$IFS"; IFS=','
      for n in $CHOICE; do
        case "$n" in
          1) c=dock ;; 2) c=menubar ;; 3) c=quick-settings ;; 4) c=menus ;;
          5) c=notifications ;; 6) c=traffic-lights ;; 7) c=lockscreen ;;
          8) c=clock ;; 9) c=material ;; 10) c=system ;;
          *) echo "unknown choice: $n" >&2; exit 1 ;;
        esac
        GLASSY_ONLY="${GLASSY_ONLY:+$GLASSY_ONLY,}$c"
      done
      IFS="$OLDIFS"; export GLASSY_ONLY
      ;;
  esac
fi
# Validate component names before doing anything.
if [ -n "$GLASSY_ONLY" ]; then
  OLDIFS="$IFS"; IFS=','
  for c in $GLASSY_ONLY; do
    case " dock menubar quick-settings menus notifications traffic-lights lockscreen clock material system qs topbar buttons osd launcher glass accent fonts " in
      *" $c "*) ;;
      *) echo "unknown component: $c" >&2; exit 1 ;;
    esac
  done
  IFS="$OLDIFS"
fi

UUID="liquid-glass@thinkingcoding1231.gmail.com"
DEST="${GLASSY_HOME:-$HOME/.local/share/glassy/repo}"
DEST="$(python3 -c 'import os,sys; print(os.path.realpath(sys.argv[1]))' "$DEST" 2>/dev/null || echo "$DEST")"
case "$DEST" in "$HOME"|"/"|"$HOME/.config"|"$HOME/.local"|"$HOME/.local/share"|"$HOME/Documents"|"$HOME/Downloads"|"$HOME/Desktop") echo "refusing unsafe GLASSY_HOME: $DEST" >&2; exit 1 ;; esac
if [ -d "$DEST/.git" ] && command -v git >/dev/null 2>&1; then
  origin="$(git -C "$DEST" remote get-url origin 2>/dev/null || echo '')"
  case "$origin" in *ath1t/Glassy*) ;; *) echo "refusing: $DEST is not an ath1t/Glassy checkout ($origin)" >&2; exit 1 ;; esac
fi
EXT_DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
REPO_URL="https://github.com/ath1t/Glassy.git"
REF="${GLASSY_REF:-main}"  # pin a release: GLASSY_REF=v2.9.0
if [ -n "${GLASSY_EXT:-}" ]; then
  if [ "${GLASSY_GET_DRY_RUN:-0}" != "0" ]; then echo "[dry-run] would install $GLASSY_EXT only"; exit 0; fi
  # shellcheck disable=SC2086
  if command -v curl >/dev/null 2>&1 && curl -fsSL "https://raw.githubusercontent.com/ath1t/Glassy/$REF/presets/extension-standalone.sh" | bash -s -- $GLASSY_EXT; then exit 0
  elif [ -f "$DEST/presets/extension-standalone.sh" ]; then echo "fresh fetch failed, using local copy" >&2; bash "$DEST/presets/extension-standalone.sh" $GLASSY_EXT; exit $?
  else echo "could not fetch extension-standalone.sh" >&2; exit 1; fi
fi
# Single dock-only path: --only dock / --dock-only / menu 1.
if [ "$GLASSY_ONLY" = "dock" ] && [ "${GLASSY_GET_DRY_RUN:-0}" != "0" ]; then echo "[dry-run] would install Dash to Dock only"; exit 0; fi
if [ "$GLASSY_ONLY" = "dock" ]; then
  if command -v curl >/dev/null 2>&1 && curl -fsSL "https://raw.githubusercontent.com/ath1t/Glassy/$REF/presets/dock-standalone.sh" | bash; then exit 0
  elif [ -f "$DEST/presets/dock-standalone.sh" ]; then echo "fresh fetch failed, using local copy" >&2; bash "$DEST/presets/dock-standalone.sh"; exit $?
  else echo "could not fetch dock-standalone.sh" >&2; exit 1; fi
fi
# Reset-only: use local copy if present, no download/install first.
if [ "${GLASSY_RESET:-0}" = "1" ] && [ "${GLASSY_GET_DRY_RUN:-0}" = "0" ]; then
  # Fresh reset first; local copy only as offline fallback.
  if command -v curl >/dev/null 2>&1 && curl -fsSL "https://raw.githubusercontent.com/ath1t/Glassy/$REF/reset.sh" | bash; then
    :
  elif command -v wget >/dev/null 2>&1 && wget -qO- "https://raw.githubusercontent.com/ath1t/Glassy/$REF/reset.sh" | bash; then
    :
  elif [ -f "$DEST/reset.sh" ]; then
    bash "$DEST/reset.sh" || { echo "Reset failed." >&2; exit 1; }
  else
    echo "Need curl or wget for --reset." >&2; exit 1
  fi
  exit 0
fi

# --- CLI animation (real terminals only) ---------------------------------------
ANIMATED=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != "dumb" ] \
   && [ "${GLASSY_NO_ANIMATION:-0}" != "1" ]; then
  ANIMATED=1
fi
banner() {
  if [ "$ANIMATED" -eq 1 ]; then
    printf '\033[1mGlassy\033[0m \033[2m— Liquid Glass for GNOME Shell\033[0m\n'
    printf '\033[2m────────────────────────────────────────\033[0m\n\n'
  else
    echo "Glassy - Liquid Glass for GNOME Shell"
  fi
}
celebrate() { return 0; }
spinner() { # label command...
  local label="$1"; shift
  if [ "$ANIMATED" -eq 1 ]; then
    "$@" & local pid=$! frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏' i=0
    while kill -0 "$pid" 2>/dev/null; do
      printf '\r\033[38;5;81m%s\033[0m %s\033[K' "${frames:i%10:1}" "$label"
      i=$((i+1)); sleep 0.08
    done
    wait "$pid"; local rc=$?
    printf '\r\033[38;5;42m✓\033[0m %s\033[K\n' "$label"
    return $rc
  else
    echo "$label"; "$@"
  fi
}
progress() { # percent label
  [ "$ANIMATED" -eq 1 ] || { echo "$2"; return 0; }
  local pct="$1" width=28 filled i bar=""
  filled=$(( pct * width / 100 ))
  for ((i = 0; i < width; i++)); do
    if [ "$i" -lt "$filled" ]; then bar="${bar}█"; else bar="${bar}░"; fi
  done
  printf '\r\033[38;5;81m%s\033[38;5;141m%s\033[0m %3d%% %s\033[K' "${bar:0:filled}" "${bar:filled}" "$pct" "$2"
  [ "$pct" -ge 100 ] && printf '\n'
  return 0
}
fix() { # auto-fix notice, on its own line
  [ "$ANIMATED" -eq 1 ] && printf '\n'
  echo "🔧 auto-fix: $1"
}

if case "${GLASSY_GET_DRY_RUN:-0}" in 1|true|yes|TRUE|YES|on) true;; *) false;; esac; then
  echo "[dry-run] would fetch Glassy into $DEST (auto-fixing stale/broken copies)"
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

# --- download with auto-fix -----------------------------------------------------
clone_fresh() {
  # Never delete a directory that is not ours.
  if [ -e "$DEST" ] && [ ! -f "$DEST/get.sh" ] && [ ! -d "$DEST/.git" ]; then
    echo "$DEST exists and is not a Glassy checkout. Move it aside or set GLASSY_HOME." >&2
    exit 1
  fi
  rm -rf "$DEST"
  git clone --depth 1 --branch "$REF" -q "$REPO_URL" "$DEST"
}
download() {
  mkdir -p "$(dirname "$DEST")"
  if command -v git >/dev/null 2>&1; then
    if [ -d "$DEST/.git" ]; then
      # Hard-sync to upstream main: survives history rewrites / repo
      # replacement, where pull --ff-only fails on diverging branches.
      if ! { git -C "$DEST" fetch -q --depth 1 origin "$REF" \
             && git -C "$DEST" reset -q --hard FETCH_HEAD \
             && git -C "$DEST" clean -qfd; }; then
        fix "stale or diverged local copy, re-cloning"
        clone_fresh
      fi
    else
      clone_fresh
    fi
  else
    local tmp tarball
    tmp="$(mktemp -d)"; tarball="$tmp/glassy.tar.gz"
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL https://codeload.github.com/ath1t/Glassy/tar.gz/$REF -o "$tarball"
    elif command -v wget >/dev/null 2>&1; then
      wget -q https://codeload.github.com/ath1t/Glassy/tar.gz/$REF -O "$tarball"
    else
      echo "Need git, curl or wget to download Glassy." >&2; exit 1
    fi
    tar -xzf "$tarball" -C "$tmp"
    if [ -e "$DEST" ] && [ ! -f "$DEST/get.sh" ]; then
      echo "$DEST exists and is not a Glassy checkout. Move it aside or set GLASSY_HOME." >&2
      exit 1
    fi
    top="$(tar -tzf "$tarball" | head -1 | cut -d/ -f1)"
    [ -n "$top" ] && [ -d "$tmp/$top" ] || { echo "unexpected tarball layout" >&2; exit 1; }
    rm -rf "$DEST"; mv "$tmp/$top" "$DEST"; rm -rf "$tmp"
  fi
}
healthy() { # downloaded tree actually contains the extension
  [ -f "$DEST/$UUID/metadata.json" ] && [ -f "$DEST/$UUID/extension.js" ]
}

banner
progress 10 "downloading Glassy"
download || { fix "download failed, retrying once"; sleep 2; download; }
if ! healthy; then
  fix "incomplete download, wiping and re-downloading"
  rm -rf "$DEST"
  download
fi
if ! healthy; then
  echo "Download still incomplete after auto-fix. Check your connection and retry." >&2
  exit 1
fi

# --- install with auto-fix ------------------------------------------------------
progress 55 "installing extension"
install_ext() {
  mkdir -p "$(dirname "$EXT_DEST")"
  rm -rf "$EXT_DEST"
  cp -r "$DEST/$UUID" "$EXT_DEST"
  if command -v glib-compile-schemas >/dev/null 2>&1 && [ -d "$EXT_DEST/schemas" ]; then
    glib-compile-schemas "$EXT_DEST/schemas" 2>/dev/null || true
  fi
  if [ ! -f "$EXT_DEST/resources.gresource" ] && command -v glib-compile-resources >/dev/null 2>&1; then
    (cd "$EXT_DEST" && glib-compile-resources resources.gresource.xml 2>/dev/null) || true
  fi
}
install_ext
# Verify the installed copy; repair once if anything essential is missing.
if [ ! -f "$EXT_DEST/metadata.json" ] || [ ! -f "$EXT_DEST/extension.js" ] \
   || { [ -d "$EXT_DEST/schemas" ] && [ ! -f "$EXT_DEST/schemas/gschemas.compiled" ] \
        && command -v glib-compile-schemas >/dev/null 2>&1; }; then
  fix "installed copy incomplete, reinstalling"
  install_ext
fi

# --- enable with auto-fix -------------------------------------------------------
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
  [ "$ENABLED" -eq 1 ] && fix "queued extension to enable at next login"
fi
# Auto-fix: leftover mint-green theme (full install or system/traffic-lights only).
if { [ -z "${GLASSY_ONLY:-}" ] || case ",$GLASSY_ONLY," in *,system,*|*,traffic-lights,*) true;; *) false;; esac; } && command -v gsettings >/dev/null 2>&1; then
  SHELL_THEME="$(gsettings get org.gnome.shell.extensions.user-theme name 2>/dev/null || echo "''")"
  GTK_THEME="$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || echo "''")"
  ACCENT="$(gsettings get org.gnome.desktop.interface accent-color 2>/dev/null || echo "''")"
  case "$SHELL_THEME" in *Glassy*|*glassy*)
    fix "old Glassy mint Shell theme still selected, resetting (log out/in to apply)"
    gsettings set org.gnome.shell.extensions.user-theme name '' 2>/dev/null || true ;;
  esac
  case "$GTK_THEME" in *sage*|*viridian*|*Glassy*|*glassy*|*green*)
    fix "green GTK theme ($GTK_THEME), resetting to Yaru-dark"
    gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-dark' 2>/dev/null || true ;;
  esac
  if [ "$ACCENT" != "'blue'" ]; then
    fix "accent color $ACCENT, resetting to system blue"
    gsettings set org.gnome.desktop.interface accent-color 'blue' 2>/dev/null || true
  fi
  # Stale libadwaita mint override in gtk.css (pre-traffic-lights era).
  for css in "$HOME/.config/gtk-4.0/gtk.css" "$HOME/.config/gtk-3.0/gtk.css"; do
    if [ -f "$css" ] && grep -q 'glassy-theme-v1' "$css"; then
      fix "stale mint libadwaita override in $css, replacing with traffic lights"
      [ -f "$css.glassy-backup" ] || cp "$css" "$css.glassy-backup" 2>/dev/null || true
      cp "$DEST/presets/gtk-macos.css" "$css" 2>/dev/null || true
    fi
  done
fi

if [ "${GLASSY_RESET:-0}" = "1" ]; then
  if bash "$DEST/reset.sh"; then echo "Reset done. Re-run without --reset to install Glassy."; exit 0
  else echo "Reset failed." >&2; exit 1; fi
fi
# macOS preset defaults (once; GLASSY_PRESET=none skips).
FAILED=0
if [ -n "${GLASSY_ONLY:-}" ]; then
  bash "$DEST/presets/components.sh" "$GLASSY_ONLY" || FAILED=1
elif [ "${GLASSY_PRESET:-macos}" = "macos" ] && [ -f "$DEST/presets/macos.sh" ]; then
  bash "$DEST/presets/macos.sh" || FAILED=1
fi
progress 100 "done"
# Auto-fix check: verify the fixes actually stuck.
echo "--- Glassy check ---"
check() { # label actual expected-substring
  case "$2" in *"$3"*) echo "✓ $1: $2" ;; *) echo "✗ $1: $2 (expected $3) - log out/in, then re-run" ;; esac
}
if command -v gsettings >/dev/null 2>&1; then
  if [ -z "${GLASSY_ONLY:-}" ]; then
    check "shell theme" "$(gsettings get org.gnome.shell.extensions.user-theme name 2>/dev/null || echo '?')" "''"
    check "gtk theme" "$(gsettings get org.gnome.desktop.interface gtk-theme 2>/dev/null || echo '?')" "Yaru"
  fi
  if [ -z "${GLASSY_ONLY:-}" ]; then
    check "icon theme" "$(gsettings get org.gnome.desktop.interface icon-theme 2>/dev/null || echo '?')" "blue"
    check "accent" "$(gsettings get org.gnome.desktop.interface accent-color 2>/dev/null || echo '?')" "blue"
  fi
  check "extension enabled" "$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo '?')" "$UUID"
fi
[ -f "$EXT_DEST/metadata.json" ] && echo "✓ extension installed: $EXT_DEST" || echo "✗ extension missing"
[ -n "${GLASSY_ONLY:-}" ] && echo "✓ components applied: $GLASSY_ONLY" || { ls "$HOME/.local/share/glassy/"*preset* >/dev/null 2>&1 && echo "✓ macOS preset applied" || echo "✗ preset not applied"; }
if [ "${FAILED:-0}" -ne 0 ]; then echo "Glassy finished with errors: preset/components failed. Re-run to retry." >&2; exit 1; fi
celebrate; echo "Glassy installed. Tune it in the extension preferences (Effects page)."
echo "First install on Wayland needs a log out/in before the Shell loads it."
echo "Undo: bash $DEST/uninstall.sh"
