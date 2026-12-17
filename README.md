# Glassy

**Liquid Glass for GNOME Shell (v2.9.0), with a complete macOS-inspired preset and one-line installation.**

[![Release](https://img.shields.io/github/v/release/ath1t/Glassy)](https://github.com/ath1t/Glassy/releases)
[![GNOME Shell](https://img.shields.io/badge/GNOME%20Shell-46--51-blue)](https://www.gnome.org/)
[![License](https://img.shields.io/github/license/ath1t/Glassy)](LICENSE)

Glassy brings real refractive shader glass to GNOME Shell: the top bar,
menus, Quick Settings, notifications, on-screen displays and dock render
with lens-like edge refraction, chromatic dispersion, specular rims and
adaptive contrast. Installation applies a curated macOS preset
automatically, so the desktop looks finished on first login, while every
surface remains tunable in the extension preferences.

Created and maintained by **Thio** ([@ath1t](https://github.com/ath1t)).

## Installation

```bash
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash
```

- No root access and no package manager required; everything installs
  into your user profile.
- The installer checks the download is complete, repairs stale or incomplete
  clones automatically, enables the extension, applies the macOS preset
  once, and prints a verification report.
- On Wayland, log out and back in if the effect does not appear
  immediately.
- To skip the preset: `GLASSY_PRESET=none` before the command above.
Dash to Dock only (no Liquid Glass, no settings changes):

```bash
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --dock-only
```

### Uninstall

```bash
bash ~/.local/share/glassy/repo/uninstall.sh
```

This disables and removes the extension, clears preset markers, and
resets GNOME state via dconf (backed up first). Log out and back in
if the Shell still shows glass. To reset only the theme (keep the
extension installed), use `--reset` below.
- To reset the desktop theme to Ubuntu Yaru defaults:
  `bash ~/.local/share/glassy/repo/reset.sh` (GTK overrides are backed
  up first, and your original CSS is restored when Glassy saved one)

Manual installation from a clone is also supported:

```bash
git clone https://github.com/ath1t/Glassy.git
cd Glassy && bash install.sh
```

## Modular installation

Install only the parts you want:

```bash
# Dock only
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --only dock

# Quick Settings + traffic lights
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --only quick-settings,traffic-lights

# List components
curl -fsSL https://raw.githubusercontent.com/ath1t/Glassy/main/get.sh | bash -s -- --list
```

Components: `dock`, `menubar`, `quick-settings`, `menus`,
`notifications`, `traffic-lights`, `lockscreen`, `clock`, `material`,
`system`. Without `--only`, the full macOS preset applies.
`GLASSY_ONLY=dock` works as an environment variable too.

## Features

| Area | What you get |
| --- | --- |
| Material | Refractive Liquid Glass shader: SDF edge lensing, dispersion, Fresnel rim light, sheen, superellipse corners |
| Menu bar | Transparent pill attached to the top edge, detached glass dropdowns with hairline outlines |
| Quick Settings | Golden Gate style capsule tiles, white icon circles, black labels, spring toggle animation |
| Dock | Floating frosted glass slab behind Dash to Dock or Ubuntu Dock |
| Notifications & OSD | Dark floating glass cards with grow-from-bar presentation |
| Window controls | 14px macOS traffic lights (close/minimize/maximize), glyph on hover, grey when inactive |
| Lock screen | Wallpaper lock shield with frosted blur |
| Extras | Glass clock, desktop widgets and launcher, Inter typography, system-blue accent |

## Compatibility

| Platform | Status |
| --- | --- |
| Ubuntu 24.04 LTS (GNOME 46) | Device-verified |
| Ubuntu 26.04 LTS (GNOME 50) | Device-verified |
| GNOME Shell 47–49, 51 | Supported by extension metadata |

## Configuration

The macOS preset (`presets/macos.sh`) is applied once per preset
version; your own tuning in the extension preferences is preserved
between updates. Re-apply the preset at any time:

```bash
bash ~/.local/share/glassy/repo/presets/macos.sh --force
```

Design references and parameter rationale are documented in
[docs/MACOS-REFERENCE.md](docs/MACOS-REFERENCE.md) and
[docs/KYANT-REFRACTION.md](docs/KYANT-REFRACTION.md).

## Roadmap

Current state, open issues, and planned versions are tracked in
[ROADMAP.md](ROADMAP.md).

## Credits and license

Glassy is Thio's project. The Liquid Glass shader extension at its core
originates from
[ryohsuke1231/liquid-glass](https://github.com/ryohsuke1231/liquid-glass)
by Ryosuke Watanabe, MIT licensed; attribution is preserved in
`LICENSE` and the extension metadata. The installer, auto-fix system,
macOS preset, traffic-light controls and documentation are original to
Glassy. Refraction tuning follows the model in
[Kyant0/AndroidLiquidGlass](https://github.com/Kyant0/AndroidLiquidGlass)
(Apache 2.0).

Glassy is not affiliated with Apple Inc. Apple fonts and symbols are not
bundled; Inter and Papirus are used as the closest freely licensed
matches. The original Glassy theme is preserved at
[ath1t/Glassy-theme](https://github.com/ath1t/Glassy-theme).
