#!/usr/bin/env bash
# Glassy local installer: run from a clone of ath1t/Glassy.
# For the one-line install see get.sh.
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
SRC="$(cd "$(dirname "$0")" && pwd)/$UUID"
EXT_DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"
[ -d "$SRC" ] || { echo "Extension folder not found: $SRC" >&2; exit 1; }
if command -v gnome-shell >/dev/null 2>&1; then
  SHELL_MAJOR="$(gnome-shell --version 2>/dev/null | grep -oE '[0-9]+' | head -1 || true)"
  if [ -n "$SHELL_MAJOR" ] && { [ "$SHELL_MAJOR" -lt 46 ] || [ "$SHELL_MAJOR" -gt 51 ]; }; then
    echo "Glassy needs GNOME Shell 46-51; found $SHELL_MAJOR. Aborting." >&2; exit 1
  fi
fi
if [ "${GLASSY_RESET:-0}" = "1" ]; then
  bash "$(dirname "$0")/reset.sh" || { echo "Reset failed." >&2; exit 1; }
  exit 0
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
if [ -n "${GLASSY_EXT:-}" ]; then bash "$HERE/presets/extension-standalone.sh" $GLASSY_EXT; exit $?; fi
if [ "$GLASSY_ONLY" = "dock" ]; then bash "$HERE/presets/dock-standalone.sh"; exit $?; fi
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
FAILED=0
if [ -n "${GLASSY_ONLY:-}" ]; then
  bash "$(dirname "$0")/presets/components.sh" "$GLASSY_ONLY" || FAILED=1
elif [ "${GLASSY_PRESET:-macos}" = "macos" ]; then
  bash "$(dirname "$0")/presets/macos.sh" || FAILED=1
fi
if [ "$FAILED" -ne 0 ]; then echo "Glassy finished with errors: preset/components failed." >&2; exit 1; fi
echo "✨ Glassy installed. Log out/in on Wayland if it does not appear."
echo "Undo: bash uninstall.sh"
