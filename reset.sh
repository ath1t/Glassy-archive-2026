#!/usr/bin/env bash
# Glassy theme reset: restore GNOME/Ubuntu Yaru defaults.
#   bash ~/.local/share/glassy/repo/reset.sh
# GTK overrides are backed up (not deleted) and Glassy's own backup
# of your original CSS is restored when present.
set -uo pipefail

echo "=== GNOME Theme Reset ==="

# Reset GNOME appearance settings
gsettings reset org.gnome.desktop.interface gtk-theme 2>/dev/null || true
gsettings reset org.gnome.desktop.interface icon-theme 2>/dev/null || true
gsettings reset org.gnome.desktop.interface cursor-theme 2>/dev/null || true
gsettings reset org.gnome.desktop.interface color-scheme 2>/dev/null || true
gsettings reset org.gnome.desktop.wm.preferences theme 2>/dev/null || true
gsettings reset org.gnome.desktop.interface accent-color 2>/dev/null || true
gsettings reset org.gnome.desktop.wm.preferences button-layout 2>/dev/null || true

# Reset GNOME Shell user theme (if available)
if gsettings list-schemas 2>/dev/null | grep -qx "org.gnome.shell.extensions.user-theme"; then
    gsettings reset org.gnome.shell.extensions.user-theme name 2>/dev/null || true
fi

# Remove custom GTK overrides (backed up first; restore original if saved)
for css in \
  "$HOME/.config/gtk-3.0/gtk.css" \
  "$HOME/.config/gtk-3.0/gtk-dark.css" \
  "$HOME/.config/gtk-4.0/gtk.css" \
  "$HOME/.config/gtk-4.0/gtk-dark.css" \
  "$HOME/.config/gtk-4.0/dank-colors.css"; do
  if [ -f "$css" ]; then
    cp "$css" "$css.reset-backup" 2>/dev/null || true
    rm -f "$css"
    echo "removed $css (backup: $css.reset-backup)"
  fi
  if [ -f "$css.glassy-backup" ]; then
    cp "$css.glassy-backup" "$css"
    echo "restored original $css from Glassy backup"
  fi
done

# Apply Ubuntu Yaru defaults
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru' 2>/dev/null || true
gsettings set org.gnome.desktop.interface icon-theme 'Yaru' 2>/dev/null || true
gsettings set org.gnome.desktop.interface color-scheme 'default' 2>/dev/null || true
gsettings set org.gnome.desktop.wm.preferences theme 'Yaru' 2>/dev/null || true

rm -f "$HOME/.local/share/glassy/"*preset* 2>/dev/null || true
echo ""
echo "GNOME theme reset completed!"
echo "Please log out and log back in."
