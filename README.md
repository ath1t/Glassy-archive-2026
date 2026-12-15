# Glassy ✨

**Liquid Glass for GNOME Shell — full macOS taste, one-line install.**

Real refractive shader glass behind the top bar, menus, Quick Settings,
notifications, OSD and dock, with a macOS preset applied automatically:
transparent pill menu bar with Live-Activities-style growing menus,
floating dock, Control Center panel, traffic-light window controls,
lock-screen blur, Inter typography and system-blue accent.

By **Thio** ([@ath1t](https://github.com/ath1t)).

## One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash
```

No sudo, no apt. The installer auto-fixes stale clones, incomplete
downloads and enable problems, then applies the macOS preset once
(everything stays tunable in the extension preferences).
Log out/in on Wayland if it does not appear.
Undo: `bash ~/.local/share/glassy/repo/uninstall.sh`

Manual: clone this repo and run `bash install.sh`.

## Features

- **Refractive Liquid Glass** — shader-based blur, tint, specular edge
  highlights and edge lighting, with adaptive text contrast
- **Menu bar** — transparent pill attached to the top edge; menus,
  notifications and OSD grow out of it like macOS Live Activities
- **Dock glass** — floating frosted slab behind Dash to Dock / Ubuntu Dock
- **Control Center** — dark glass Quick Settings panel, capsule toggles
- **Menus & popovers** — detached glass dropdowns, 16px radius, hairline outline
- **Notifications & OSD** — dark floating glass cards
- **Traffic lights** — 14px glossy red/yellow/green window controls,
  glyph on hover, grey on inactive windows (`presets/gtk-macos.css`)
- **Lock screen** — wallpaper lock shield with frosted blur
- **Glass clock, desktop widgets, launcher** — optional, on by preset
- **macOS preset** — `presets/macos.sh`, values copied from the Apple
  macOS 27 UI Kit; see [docs/MACOS-REFERENCE.md](docs/MACOS-REFERENCE.md)

Supports **GNOME Shell 46–51** (Ubuntu 24.04 LTS, 26.04 LTS, Debian 13,
current Fedora). Tune every surface in the extension preferences
(Effects page; Advanced view for per-element control).

## Preset

Applied once per preset version by the installer. Skip with
`GLASSY_PRESET=none`, re-apply anytime:

```bash
bash ~/.local/share/glassy/repo/presets/macos.sh --force
```

## Credits & license

Glassy is Thio's project. The Liquid Glass shader extension at its core
originates from [ryohsuke1231/liquid-glass](https://github.com/ryohsuke1231/liquid-glass)
by Ryosuke Watanabe, MIT licensed — attribution preserved in `LICENSE`
and the extension metadata. Installer, auto-fix, macOS preset, traffic
lights and documentation are original to Glassy.

Not affiliated with Apple. SF Pro / SF Symbols are not bundled
(Apple-platform licence); Inter + Papirus are used as closest matches.
The original Glassy theme lives at
[ath1t/Glassy-theme](https://github.com/ath1t/Glassy-theme).
