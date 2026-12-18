# Glassy Roadmap

Current: **v2.9.0** (GNOME Liquid Glass, bash installer, modular menu,
standalone dock/panel/taskbar, dconf reset).

## v3.0 — Rust CLI
- [x] Plan (`docs/RUST-REWRITE.md`), alpha scaffold (`glassy-cli/`)
- [ ] Compile + CI (cargo test, release binaries x86_64/aarch64)
- [ ] Download with sha256 verify, extension install/enable
- [ ] Preset/components ported, symmetric disable, truthful exit codes
- [ ] Standalone dock/panel/taskbar, reset/uninstall parity
- [ ] One-line bootstrap fetches binary; bash scripts removed in v3.1

## Hyprland edition
- [x] `hyprland/hyprland.conf` glass config
- [x] `quickshell/shell.qml` glass bar
- [ ] Quickshell dock, launcher, notifications, lock screen
- [ ] Installer option `--hyprland` in Rust CLI
- [ ] Device confirmation on Hyprland session

## GNOME edition (maintained)
- [ ] QS CSS scoping + checked states
- [ ] Clock fonts bundled or fallback
- [ ] Component drift sync (47 keys)
- [ ] Device confirmation: flicker, truncation, black QS text

## Wayland requirement
- GNOME edition: Wayland session required (log out/in after install).
- Hyprland edition: Wayland-native by design.
- X11 is not supported.

## Non-goals
- Literal 100% macOS (different WM, no Apple assets)
- Quickshell on GNOME (Mutter has no layer-shell)
- Rust inside GNOME Shell (extensions must be GJS)
