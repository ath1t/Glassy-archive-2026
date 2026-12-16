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

# Remove custom GTK overrides
rm -f ~/.config/gtk-3.0/gtk.css
rm -f ~/.config/gtk-3.0/gtk-dark.css
rm -f ~/.config/gtk-4.0/gtk.css
rm -f ~/.config/gtk-4.0/gtk-dark.css
rm -f ~/.config/gtk-4.0/dank-colors.css

# Apply Ubuntu Yaru defaults
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru'
gsettings set org.gnome.desktop.interface icon-theme 'Yaru'
gsettings set org.gnome.desktop.interface color-scheme 'default'
gsettings set org.gnome.desktop.wm.preferences theme 'Yaru'

echo ""
echo "GNOME theme reset completed!"
echo "Please log out and log back in."
