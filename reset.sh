#!/usr/bin/env bash

set -e

echo "=== GNOME Theme Reset ==="

# Reset GNOME appearance settings
gsettings reset org.gnome.desktop.interface gtk-theme
gsettings reset org.gnome.desktop.interface icon-theme
gsettings reset org.gnome.desktop.interface cursor-theme
gsettings reset org.gnome.desktop.interface color-scheme
gsettings reset org.gnome.desktop.wm.preferences theme

# Reset GNOME Shell user theme (if available)
if gsettings list-schemas | grep -q "org.gnome.shell.extensions.user-theme"; then
    gsettings reset org.gnome.shell.extensions.user-theme name
fi

# Remove custom GTK overrides (backed up; original restored if saved)
for css in ~/.config/gtk-3.0/gtk.css ~/.config/gtk-3.0/gtk-dark.css \
  ~/.config/gtk-4.0/gtk.css ~/.config/gtk-4.0/gtk-dark.css \
  ~/.config/gtk-4.0/dank-colors.css; do
  [ -f "$css" ] && cp "$css" "$css.reset-backup"
  rm -f "$css"
  if [ -f "$css.glassy-backup" ] && ! grep -q "Glassy macOS traffic lights" "$css.glassy-backup"; then
    cp "$css.glassy-backup" "$css"
  fi
done
rm -f ~/.local/share/glassy/*preset* 2>/dev/null || true
command -v gnome-extensions >/dev/null 2>&1 && gnome-extensions disable liquid-glass@thinkingcoding1231.gmail.com 2>/dev/null || true

# Apply Ubuntu Yaru defaults
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru'
gsettings set org.gnome.desktop.interface icon-theme 'Yaru'
gsettings set org.gnome.desktop.interface color-scheme 'default'
gsettings set org.gnome.desktop.wm.preferences theme 'Yaru'

echo ""
echo "GNOME theme reset completed!"
echo "Please log out and log back in."
