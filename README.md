# Glassy

Liquid Glass for GNOME Shell — one-line install, macOS taste.

[![Release](https://img.shields.io/github/v/release/ath1t/Glassy)](https://github.com/ath1t/Glassy/releases/latest)
![GNOME](https://img.shields.io/badge/GNOME-46--51-blue)
![Wayland](https://img.shields.io/badge/Wayland-required-green)

## Install (GNOME, Wayland)

```bash
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash
```

Interactive menu, or flags:

```bash
# Dash to Dock only — no Liquid Glass
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --dock-only

# Dash to Panel / Simple Taskbar only
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --dash-to-panel
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --simple-taskbar

# Selected components
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --only quick-settings,traffic-lights

# Reset GNOME preferences (dconf backup first)
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --reset
```

Log out and back in after installing (Wayland).

## Editions

- **GNOME** — Liquid Glass extension + macOS preset (current, v2.12.0)
- **Hyprland** — `hyprland/hyprland.conf` + `quickshell/shell.qml` glass bar
- **Rust CLI** — `glassy-cli/` v3 alpha, replacing bash installer

See [ROADMAP.md](ROADMAP.md).

## Uninstall

```bash
bash ~/.local/share/glassy/repo/uninstall.sh
```

## Credits

Liquid Glass extension by Ryosuke Watanabe
([ryohsuke1231/liquid-glass](https://github.com/ryohsuke1231/liquid-glass), MIT).
Dash to Dock from [ubuntu/dash-to-dock](https://github.com/ubuntu/dash-to-dock).
Installer, preset, and packaging by Thio.

## License

GPLv3. Upstream extension MIT (see NOTICE). No Apple assets, fonts, or icons are bundled.
