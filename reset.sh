#!/usr/bin/env bash
# Glassy reset: back up dconf, then reset GNOME state.
# WARNING: clears user GNOME preferences across the desktop.
# Log out and back in afterward. Restore: cp backup over ~/.config/dconf/user
set -e

echo "=== GNOME Theme Reset (dconf) ==="

# Back up dconf database first.
if [ -f ~/.config/dconf/user ]; then
  cp ~/.config/dconf/user ~/.config/dconf/user.glassy-backup.$(date +%Y%m%d%H%M%S)
  echo "Backed up ~/.config/dconf/user (timestamped)"
fi

# Reset all org/gnome/ keys.
dconf reset -f /org/gnome/

# Remove custom GTK overrides.
for css in ~/.config/gtk-3.0/gtk.css ~/.config/gtk-4.0/gtk.css; do [ -f "$css" ] && cp "$css" "$css.reset-backup.$(date +%Y%m%d%H%M%S)"; done
rm -f ~/.config/gtk-3.0/gtk.css
rm -f ~/.config/gtk-3.0/gtk-dark.css
rm -f ~/.config/gtk-4.0/gtk.css
rm -f ~/.config/gtk-4.0/gtk-dark.css
rm -f ~/.config/gtk-4.0/dank-colors.css

rm -f ~/.local/share/glassy/*preset* 2>/dev/null || true

echo ""
echo "GNOME state reset completed!"
echo "Please log out and log back in."
