#!/usr/bin/env bash
# Glassy modular components: install only the parts you want.
#
#   bash presets/components.sh dock
#   bash presets/components.sh dock,quick-settings,traffic-lights
#   GLASSY_ONLY=dock bash get.sh
#   curl -fsSL .../get.sh | bash -s -- --only dock
#
# Components: dock menubar quick-settings menus notifications
#             traffic-lights lockscreen clock material system
set -uo pipefail
SCHEMA="org.gnome.shell.extensions.liquid-glass@thinkingcoding1231.gmail.com"
EXT_DIR="$HOME/.local/share/gnome-shell/extensions/liquid-glass@thinkingcoding1231.gmail.com"
export GSETTINGS_SCHEMA_DIR="$EXT_DIR/schemas${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}"
set_key() { gsettings set "$SCHEMA" "$1" "$2" 2>/dev/null || true; }
HERE="$(cd "$(dirname "$0")" && pwd)"

comp_dock() {
  set_key enable-dock-glass true
  set_key dock-margin-bottom 8
  set_key dock-corner-radius 18.0
  set_key dock-tint-strength 0.12
  set_key dock-blur-radius 8
  set_key dock-saturation 1.4
  set_key dock-menus-grow true
  if gsettings list-schemas 2>/dev/null | grep -qx 'org.gnome.shell.extensions.dash-to-dock'; then
    D=org.gnome.shell.extensions.dash-to-dock
    gsettings set $D dock-position 'BOTTOM' 2>/dev/null || true
    gsettings set $D extend-height false 2>/dev/null || true
    gsettings set $D dock-fixed false 2>/dev/null || true
    gsettings set $D intellihide true 2>/dev/null || true
    gsettings set $D transparency-mode 'FIXED' 2>/dev/null || true
    gsettings set $D background-opacity 0.35 2>/dev/null || true
    gsettings set $D dash-max-icon-size 44 2>/dev/null || true
    gsettings set $D running-indicator-style 'DOTS' 2>/dev/null || true
    gsettings set $D click-action 'MINIMIZE' 2>/dev/null || true
    gsettings set $D show-trash true 2>/dev/null || true
  fi
}
comp_menubar() {
  set_key top-bar-style "'pill'"
  set_key top-bar-attach-to-edge true
  set_key top-bar-margin-top 0
  set_key top-bar-margin-left 8
  set_key top-bar-margin-right 8
  set_key top-bar-corner-radius 18.0
  set_key top-bar-tint-strength 0.02
  set_key top-bar-blur-radius 8
  set_key top-bar-saturation 1.4
  set_key top-bar-enable-adaptive-text-color true
  set_key top-bar-padding-top 2
  set_key top-bar-padding-bottom 2
  set_key top-bar-padding-left 10
  set_key top-bar-padding-right 10
}
comp_quick_settings() {
  set_key enable-quick-settings-glass true
  set_key quick-settings-apply-to 1
  set_key quick-settings-tint-color "'#ffffff'"
  set_key quick-settings-tint-strength 0.18
  set_key quick-settings-blur-radius 14
  set_key quick-settings-toggle-corner-radius 28.0
  set_key quick-settings-toggle-tint-strength 0.0
  set_key quick-settings-enable-adaptive-text-color false
  set_key quick-settings-outline-color "'#ffffff'"
  set_key quick-settings-outline-width 1.0
  set_key quick-settings-grow-from-button false
  set_key enable-quick-settings-animation false
}
comp_menus() {
  set_key enable-menu-glass true
  set_key menu-corner-radius 16.0
  set_key menu-tint-color "'#ffffff'"
  set_key menu-tint-strength 0.10
  set_key menu-blur-radius 10
  set_key panel-menu-corner-radius 16.0
  set_key panel-menu-tint-color "'#ffffff'"
  set_key panel-menu-tint-strength 0.10
  set_key panel-menu-blur-radius 10
  set_key enable-desktop-menu-glass true
  set_key enable-extra-menu-glass true
  set_key enable-keyboard-menu-glass true
  set_key enable-vitals-menu-glass true
  set_key desktop-menu-corner-radius 12.0
}
comp_notifications() {
  set_key enable-notification-glass true
  set_key notification-tint-color "'#1c1c1e'"
  set_key notification-tint-strength 0.45
  set_key notification-corner-radius 18.0
  set_key notification-blur-radius 10
  set_key enable-osd-glass true
  set_key osd-tint-color "'#1c1c1e'"
  set_key osd-tint-strength 0.40
  set_key osd-corner-radius 18.0
  set_key osd-blur-radius 10
}
comp_traffic_lights() {
  gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:' 2>/dev/null || true
  for d in gtk-4.0 gtk-3.0; do
    mkdir -p "$HOME/.config/$d"
    css="$HOME/.config/$d/gtk.css"
    if [ -f "$css" ] && ! grep -q 'Glassy macOS traffic lights' "$css" && [ ! -f "$css.glassy-backup" ]; then
      cp "$css" "$css.glassy-backup" 2>/dev/null || true
    fi
    cp "$HERE/gtk-macos.css" "$css"
  done
}
comp_lockscreen() {
  gsettings set org.gnome.desktop.screensaver lock-enabled true 2>/dev/null || true
  gsettings set org.gnome.desktop.screensaver lock-delay 0 2>/dev/null || true
  gsettings set org.gnome.desktop.screensaver idle-activation-enabled true 2>/dev/null || true
  gsettings set org.gnome.desktop.notifications show-in-lock-screen true 2>/dev/null || true
}
comp_clock() {
  set_key enable-glass-clock false
  set_key enable-launcher true
  set_key launcher-spring-response 0.45
  set_key launcher-spring-damping-fraction 0.8
}
comp_material() {
  set_key glass-specular-intensity 0.5
  set_key glass-rim-intensity 0.4
  set_key glass-sheen-intensity 0.25
  set_key glass-displacement-scale 2.0
  set_key glass-profile-shape-n 2.0
  set_key glass-lens-inward true
  set_key glass-chroma-strength 0.1
  set_key glass-corner-smoothing 0.6
  set_key glass-backdrop-highlights false
  set_key glass-blur-downscale 1
}
comp_system() {
  gsettings set org.gnome.desktop.interface accent-color 'blue' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface show-battery-percentage true 2>/dev/null || true
  gsettings set org.gnome.desktop.interface clock-format '12h' 2>/dev/null || true
  if [ -d /usr/share/themes/Yaru-blue-dark ]; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-blue-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Yaru-blue-dark' 2>/dev/null || true
  fi
  if fc-list 2>/dev/null | grep -qi '^Inter'; then
    gsettings set org.gnome.desktop.interface font-name 'Inter 11' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface document-font-name 'Inter 11' 2>/dev/null || true
  fi
}

disable_comp() {
  case "$1" in
    dock) set_key enable-dock-glass false ;;
    menubar) set_key top-bar-style "'off'" ;;
    quick-settings) set_key enable-quick-settings-glass false ;;
    menus) set_key enable-menu-glass false; set_key enable-desktop-menu-glass false; set_key enable-extra-menu-glass false; set_key enable-keyboard-menu-glass false; set_key enable-vitals-menu-glass false ;;
    notifications) set_key enable-notification-glass false; set_key enable-osd-glass false ;;
    clock) set_key enable-glass-clock false; set_key enable-launcher false ;;
    traffic-lights|lockscreen|material|system) : ;;
  esac
}
ALL="dock menubar quick-settings menus notifications traffic-lights lockscreen clock material system"
LIST="${1:-${GLASSY_ONLY:-}}"
[ -n "$LIST" ] || { echo "usage: components.sh dock|menubar|quick-settings|menus|notifications|traffic-lights|lockscreen|clock|material|system[,more]" >&2; exit 1; }
# Validate all names first; typo must not half-apply.
IFS=',' read -ra PARTS <<< "$LIST"
for part in "${PARTS[@]}"; do
  case " $ALL qs topbar buttons osd launcher glass accent fonts " in
    *" $part "*) ;;
    *) echo "unknown component: $part" >&2; exit 1 ;;
  esac
done
# True modular: turn unselected surfaces off.
for comp in $ALL; do
  case ",$LIST," in *",$comp,"*) ;; *) disable_comp "$comp" ;; esac
done
for part in "${PARTS[@]}"; do
  case "$part" in
    dock) comp_dock ;;
    menubar|top-bar|topbar) comp_menubar ;;
    quick-settings|quicksettings|qs) comp_quick_settings ;;
    menus) comp_menus ;;
    notifications|osd) comp_notifications ;;
    traffic-lights|trafficlights|buttons) comp_traffic_lights ;;
    lockscreen|lock-screen) comp_lockscreen ;;
    clock|launcher) comp_clock ;;
    material|glass) comp_material ;;
    system|accent|fonts) comp_system ;;
    all) comp_dock; comp_menubar; comp_quick_settings; comp_menus; comp_notifications; comp_traffic_lights; comp_lockscreen; comp_clock; comp_material; comp_system ;;
    *) echo "unknown component: $part" >&2; exit 1 ;;
  esac
  echo "✓ component: $part"
done
