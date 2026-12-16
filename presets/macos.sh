#!/usr/bin/env bash
# Glassy macOS preset: Liquid Glass defaults matched to macOS Tahoe.
# Applied once by the installer (marker file); re-apply manually with:
#   bash presets/macos.sh --force
# Everything stays tunable in the extension preferences.
set -euo pipefail
UUID="liquid-glass@thinkingcoding1231.gmail.com"
SCHEMA="org.gnome.shell.extensions.$UUID"
EXT_DIR="$HOME/.local/share/gnome-shell/extensions/$UUID"
MARKER="$HOME/.local/share/glassy/macos-preset-v37-applied"
[ "${1:-}" = "--force" ] || [ ! -f "$MARKER" ] || exit 0
command -v gsettings >/dev/null 2>&1 || exit 0
export GSETTINGS_SCHEMA_DIR="$EXT_DIR/schemas${GSETTINGS_SCHEMA_DIR:+:$GSETTINGS_SCHEMA_DIR}"
set_key() { gsettings set "$SCHEMA" "$1" "$2" 2>/dev/null || true; }

# Menu bar: one full-width translucent pill attached to the top edge,
# subtle tint, strong blur, adaptive text (macOS menu bar).
set_key top-bar-style "'pill'"
set_key top-bar-attach-to-edge true
set_key top-bar-margin-top 0
set_key top-bar-margin-left 8
set_key top-bar-margin-right 8
set_key top-bar-corner-radius 18.0
set_key top-bar-tint-strength 0.03
set_key top-bar-blur-radius 8
set_key top-bar-saturation 1.4
set_key top-bar-enable-adaptive-text-color true
set_key top-bar-menus-grow true

# Dock: floating frosted slab, large radius, light tint (macOS Dock).
set_key enable-dock-glass true
set_key dock-margin-bottom 8
set_key dock-corner-radius 18.0
set_key dock-tint-strength 0.12
set_key dock-blur-radius 8
set_key dock-saturation 1.4

# Menus/popovers: 16px radius, brighter tint, grow from button.
set_key enable-menu-glass true
set_key menu-corner-radius 16.0
set_key menu-tint-strength 0.28
set_key menu-blur-radius 10
set_key menu-saturation 1.4
set_key menu-grow-from-button true
set_key panel-menu-corner-radius 16.0
set_key panel-menu-tint-strength 0.32
set_key panel-menu-blur-radius 10
set_key enable-desktop-menu-glass true
set_key desktop-menu-corner-radius 12.0
set_key desktop-menu-blur-radius 10

# Control Center (Quick Settings): grouped tiles, capsule toggles.
set_key enable-quick-settings-glass true
set_key quick-settings-corner-radius 26.0
set_key quick-settings-tint-strength 0.30
set_key quick-settings-blur-radius 10
set_key quick-settings-toggle-corner-radius 999.0
set_key quick-settings-grow-from-button true

# Notifications + OSD: macOS banners / volume HUD.
set_key enable-notification-glass true
set_key notification-corner-radius 20.0
set_key notification-tint-strength 0.30
set_key notification-blur-radius 10
set_key enable-osd-glass true
set_key osd-corner-radius 20.0
set_key osd-tint-strength 0.18
set_key osd-blur-radius 10

# Glass material: visible specular edge + soft deep shadow.
set_key glass-specular-intensity 0.35
set_key shadow-intensity 0.12
set_key shadow-radius 40.0

# --- system chrome to match macOS ---------------------------------------------
# Traffic-light side: close/minimize/maximize on the left.
gsettings set org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:' 2>/dev/null || true
# SF Pro closest free match if Inter is installed.
if fc-list 2>/dev/null | grep -qi '^Inter'; then
  gsettings set org.gnome.desktop.interface font-name 'Inter 11' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface document-font-name 'Inter 11' 2>/dev/null || true
fi
# Dock behaviour: floating, autohide off, minimize-on-click, dots.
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
# Tighter menu-bar padding like macOS.
set_key top-bar-padding-top 2
set_key top-bar-padding-bottom 2
set_key top-bar-padding-left 10
set_key top-bar-padding-right 10

# --- full macOS taste ----------------------------------------------------------
# System blue accent, battery %, 12-hour menu-bar clock.
gsettings set org.gnome.desktop.interface accent-color 'blue' 2>/dev/null || true
gsettings set org.gnome.desktop.interface show-battery-percentage true 2>/dev/null || true
gsettings set org.gnome.desktop.interface clock-format '12h' 2>/dev/null || true
gsettings set org.gnome.desktop.interface clock-show-weekday true 2>/dev/null || true
gsettings set org.gnome.desktop.interface clock-show-date true 2>/dev/null || true
# Natural scrolling + tap-to-click, macOS trackpad defaults.
gsettings set org.gnome.desktop.peripherals.touchpad natural-scroll true 2>/dev/null || true
gsettings set org.gnome.desktop.peripherals.touchpad tap-to-click true 2>/dev/null || true
# Papirus icons if installed (closest clean mac-like set), matched to scheme.
SCHEME="$(gsettings get org.gnome.desktop.interface color-scheme 2>/dev/null || echo '')"
for dir in "$HOME/.local/share/icons" "$HOME/.icons" /usr/share/icons; do
  if [ -d "$dir/Papirus-Dark" ] || [ -d "$dir/Papirus" ]; then
    if [ "$SCHEME" = "'prefer-dark'" ] && [ -d "$dir/Papirus-Dark" ]; then
      gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
    elif [ -d "$dir/Papirus-Light" ]; then
      gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Light' 2>/dev/null || true
    fi
    break
  fi
done
# Glass clock + launcher on, like macOS desktop widgets/Spotlight.
set_key enable-glass-clock false
set_key enable-launcher true

# --- macOS 27.3 reference (MacVince video) ------------------------------------
# Live Activities in the menu bar: notifications/OSD morph out of the top bar.
set_key top-bar-notifications-grow true
set_key top-bar-osd-grow true
set_key top-bar-menus-grow true
# Dark floating glass cards (Live Activity / notification style).
set_key notification-tint-color "'#1c1c1e'"
set_key notification-tint-strength 0.45
set_key notification-corner-radius 18.0
set_key osd-tint-color "'#1c1c1e'"
set_key osd-tint-strength 0.40
set_key osd-corner-radius 18.0
# Heavily rounded windows/sidebars, pill controls.
set_key application-corner-radius 14.0
set_key quick-settings-toggle-corner-radius 999.0
# Adaptive Dark Mode taste.
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true

# --- macOS lock screen taste ---------------------------------------------------
# Lock shield uses the desktop wallpaper, blurred (Blur My Shell if present),
# Inter clock font via interface font, notifications on lock screen.
WALL="$(gsettings get org.gnome.desktop.background picture-uri-dark 2>/dev/null || echo '')"
if [ -n "$WALL" ] && [ "$WALL" != "''" ]; then
  gsettings set org.gnome.desktop.screensaver picture-uri "$WALL" 2>/dev/null || true
fi
gsettings set org.gnome.desktop.screensaver lock-enabled true 2>/dev/null || true
gsettings set org.gnome.desktop.screensaver lock-delay 0 2>/dev/null || true
gsettings set org.gnome.desktop.screensaver idle-activation-enabled true 2>/dev/null || true
gsettings set org.gnome.desktop.notifications show-in-lock-screen true 2>/dev/null || true
if gsettings list-schemas 2>/dev/null | grep -qx 'org.gnome.shell.extensions.blur-my-shell.lockscreen'; then
  gsettings set org.gnome.shell.extensions.blur-my-shell.lockscreen blur true 2>/dev/null || true
  gsettings set org.gnome.shell.extensions.blur-my-shell.lockscreen sigma 30 2>/dev/null || true
  gsettings set org.gnome.shell.extensions.blur-my-shell.lockscreen brightness 0.75 2>/dev/null || true
fi

# --- traffic-light window controls ---------------------------------------------
# Install GTK override CSS (14px glossy red/yellow/green, glyph on hover,
# grey on inactive). Existing user CSS is backed up once, never overwritten
# silently: our file carries a marker comment.
CSS_SRC="$(cd "$(dirname "$0")" && pwd)/gtk-macos.css"
if [ -f "$CSS_SRC" ]; then
  for gtk in gtk-4.0 gtk-3.0; do
    CSS_DEST="$HOME/.config/$gtk/gtk.css"
    mkdir -p "$(dirname "$CSS_DEST")"
    if [ -f "$CSS_DEST" ] && ! grep -q 'Glassy macOS traffic lights' "$CSS_DEST"; then
      [ -f "$CSS_DEST.glassy-backup" ] || cp "$CSS_DEST" "$CSS_DEST.glassy-backup"
    fi
    cp "$CSS_SRC" "$CSS_DEST"
  done
fi

# --- system menu bars (Quick Settings / panel menus) macOS style ----------------
# Control Center = individual glass tiles, not one slab.
set_key quick-settings-apply-to 1
set_key quick-settings-toggle-tint-strength 0.45
set_key quick-settings-toggle-corner-radius 999.0
set_key quick-settings-y-offset 6
set_key quick-settings-x-offset 0
set_key quick-settings-enable-adaptive-text-color true
# Panel menus detached below bar with small gap, hairline outline.
set_key menu-y-offset 6
set_key panel-menu-y-offset 6
set_key panel-menu-x-offset 0
set_key menu-outline-enabled true
set_key menu-outline-width 1.0
set_key panel-menu-outline-enabled true
set_key panel-menu-outline-width 1.0
set_key quick-settings-outline-enabled true
set_key quick-settings-outline-width 1.0
set_key enable-panel-menu-animation true
set_key panel-menu-grow-from-button true

# --- Quick Settings fix from screenshot: no overlapping transparent tiles -------
# Whole-menu dark glass slab (macOS Control Center panel), readable text,
# system blue accent (kills leftover mint/green), sane toggle radius.
set_key quick-settings-apply-to 0
set_key quick-settings-tint-color "'#1c1c1e'"
set_key quick-settings-tint-strength 0.55
set_key quick-settings-blur-radius 12
set_key quick-settings-corner-radius 26.0
set_key quick-settings-toggle-corner-radius 18.0
set_key quick-settings-toggle-tint-strength 0.35
set_key quick-settings-brightness 0.92
set_key panel-menu-tint-color "'#1c1c1e'"
set_key panel-menu-tint-strength 0.50
set_key menu-tint-color "'#1c1c1e'"
set_key menu-tint-strength 0.50
gsettings set org.gnome.desktop.interface accent-color 'blue' 2>/dev/null || true
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true

# --- Quick Settings like macOS Golden Gate reference ----------------------------
# Individual warm translucent capsule tiles, white icon circles, no dark slab.
set_key quick-settings-apply-to 1
set_key quick-settings-tint-color "'#ffffff'"
set_key quick-settings-tint-strength 0.18
set_key quick-settings-toggle-tint-strength 0.22
set_key quick-settings-toggle-corner-radius 28.0
set_key quick-settings-blur-radius 14
set_key quick-settings-brightness 1.05
set_key quick-settings-saturation 1.3
set_key quick-settings-glass-expand 0
set_key panel-menu-tint-color "'#ffffff'"
set_key panel-menu-tint-strength 0.28
set_key menu-tint-color "'#ffffff'"
set_key menu-tint-strength 0.28

# --- kill leftover mint-green theme + double slab (screenshot fix) -------------
# Old Glassy mint Shell/GTK theme was still selected, tinting toggles green.
if gsettings list-schemas 2>/dev/null | grep -qx 'org.gnome.shell.extensions.user-theme'; then
  gsettings set org.gnome.shell.extensions.user-theme name '' 2>/dev/null || true
fi
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-dark' 2>/dev/null || true
gsettings set org.gnome.desktop.interface accent-color 'blue' 2>/dev/null || true
# Blur My Shell popup slab behind tiles = square double background. Off.
set_key enable-blur-my-shell false
set_key blur-my-shell-popup-blur false
set_key quick-settings-outline-enabled false
set_key menu-outline-enabled false
set_key panel-menu-outline-enabled false

# Toggle base-color strength 0: kills inherited green accent in QS tiles.
set_key quick-settings-toggle-tint-strength 0.0
set_key quick-settings-saturation 1.1

# Green outline/slider = Yaru accent variant; use blue variant when present.
if [ -d /usr/share/themes/Yaru-blue-dark ]; then
  gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-blue-dark' 2>/dev/null || true
  gsettings set org.gnome.desktop.interface icon-theme 'Yaru-blue-dark' 2>/dev/null || true
fi
set_key quick-settings-outline-enabled true
set_key quick-settings-outline-color "'#ffffff'"
set_key quick-settings-outline-width 1.0
set_key menu-outline-color "'#ffffff'"
set_key panel-menu-outline-color "'#ffffff'"

# Expand tile glass over original toggle border (green inner ring) + contrast.
set_key quick-settings-glass-expand 6
set_key quick-settings-tint-strength 0.30
set_key quick-settings-toggle-tint-strength 0.0

# Contrast polish: deeper glass, readable text over bright wallpaper.
set_key quick-settings-tint-strength 0.38
set_key quick-settings-brightness 0.95
set_key quick-settings-enable-adaptive-text-color true
set_key panel-menu-tint-strength 0.38

# Liquid Glass feel: clearer, refractive, specular rim, chromatic edge.
set_key quick-settings-tint-strength 0.15
set_key quick-settings-blur-radius 18
set_key glass-specular-intensity 0.8
set_key glass-rim-intensity 0.9
set_key glass-sheen-intensity 0.6
set_key glass-chroma-strength 0.35
set_key glass-displacement-scale 1.4
set_key glass-ior 1.5
set_key glass-shininess 0.8
set_key glass-backdrop-highlights true

# Dial material back: subtle liquid, not pillowy white.
set_key quick-settings-tint-strength 0.22
set_key quick-settings-blur-radius 12
set_key glass-specular-intensity 0.35
set_key glass-rim-intensity 0.4
set_key glass-sheen-intensity 0.25
set_key glass-chroma-strength 0.15
set_key glass-displacement-scale 1.0

# Clear glass: minimal tint/blur, edge refraction carries the effect.
set_key quick-settings-tint-strength 0.06
set_key quick-settings-blur-radius 6
set_key glass-specular-intensity 0.5
set_key glass-rim-intensity 0.6
set_key glass-sheen-intensity 0.15
set_key glass-displacement-scale 1.6
set_key glass-chroma-strength 0.25
set_key menu-tint-strength 0.10
set_key panel-menu-tint-strength 0.10
set_key top-bar-tint-strength 0.02

# Golden Gate warm taupe glass.
set_key quick-settings-tint-color "'#c9b299'"
set_key quick-settings-tint-strength 0.20
set_key quick-settings-blur-radius 10
set_key quick-settings-toggle-corner-radius 28.0
set_key quick-settings-outline-color "'#ffffff'"
set_key quick-settings-outline-width 1.0

# Apple HIG (apple_design skill): glass has no inherent color; regular
# variant for text-heavy QS, neutral tint, monochrome labels.
set_key quick-settings-tint-color "'#ffffff'"
set_key quick-settings-tint-strength 0.12
set_key quick-settings-blur-radius 14
set_key menu-tint-color "'#ffffff'"
set_key panel-menu-tint-color "'#ffffff'"

# Kyant SDF refraction tuning (docs/KYANT-REFRACTION.md).
set_key glass-displacement-scale 2.0
set_key glass-profile-shape-n 2.0
set_key glass-lens-inward true
set_key glass-chroma-strength 0.3
set_key glass-edge-smoothing 1.0

# Liquid Glass Studio model (MIT): superellipse corners, Fresnel rim,
# glare angle, dark-edge AO.
set_key glass-corner-smoothing 0.6
set_key glass-rim-directional-power 2.0
set_key glass-rim-power 2.0
set_key glass-light-angle-deg 135
set_key glass-ao-intensity 0.25
set_key glass-max-z 1.2

# Quick Settings spring animations (macOS Control Center feel).
set_key enable-quick-settings-animation true
set_key quick-settings-grow-from-button true
set_key quick-settings-toggle-animation true
set_key quick-settings-spring-stiffness 180
set_key quick-settings-spring-damping 22
set_key quick-settings-spring-mass 1.0
set_key quick-settings-animation-interval-ms 16
set_key enable-panel-menu-animation true
set_key panel-menu-grow-from-button true
set_key enable-menu-animation true
set_key menu-grow-from-button true

# macOS spring feel everywhere.
for k in menu panel-menu; do
  set_key $k-spring-stiffness 200
  set_key $k-spring-damping 24
  set_key $k-spring-mass 1.0
  set_key $k-animation-interval-ms 16
done
set_key launcher-spring-response 0.45
set_key launcher-spring-damping-fraction 0.8
set_key top-bar-menus-grow true
set_key top-bar-notifications-grow true
set_key top-bar-osd-grow true
set_key dock-menus-grow true
gsettings set org.gnome.desktop.interface enable-animations true 2>/dev/null || true

set_key quick-settings-enable-adaptive-text-color false

# Calmer spring: no truncation/flicker during QS grow animation.
set_key quick-settings-spring-stiffness 140
set_key quick-settings-spring-damping 28
set_key quick-settings-tint-strength 0.18
set_key menu-spring-stiffness 160
set_key menu-spring-damping 28
set_key panel-menu-spring-stiffness 160
set_key panel-menu-spring-damping 28

# Grow animation causes flicker/truncation on this hardware: off.
# Toggle press animation stays.
set_key quick-settings-grow-from-button false
set_key enable-quick-settings-animation false
set_key panel-menu-grow-from-button false
set_key menu-grow-from-button false

# Anti-flicker: stable capture settings.
set_key glass-backdrop-highlights false
set_key glass-blur-downscale 1
set_key glass-chroma-strength 0.1
set_key quick-settings-toggle-animation false

mkdir -p "$(dirname "$MARKER")"
touch "$MARKER"
echo "🍎 macOS preset applied (tune anytime in extension preferences)"
