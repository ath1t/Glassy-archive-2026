# Glassy Rust Rewrite Plan

## Constraint
GNOME Shell extensions must be GJS. The Liquid Glass extension
(`liquid-glass@thinkingcoding1231.gmail.com`, upstream MIT) stays.
Everything else becomes one Rust binary: `glassy`.

## Replaces
- `get.sh`, `install.sh`, `uninstall.sh`, `reset.sh`
- `presets/macos.sh`, `presets/components.sh`
- `presets/dock-standalone.sh`, `presets/extension-standalone.sh`

## Architecture
```
glassy (single binary, no runtime deps)
├── cli        clap: install / only / skip / dock / panel / taskbar / reset / uninstall / list
├── menu       interactive numbered menu (same options as today)
├── download   reqwest + sha256 verify before install (fixes integrity gap)
├── gsettings  typed wrapper, errors propagated (fixes failure masking)
├── preset     macOS preset as data (TOML), versioned marker
├── components modular enable/disable, symmetric
├── standalone dash-to-dock (ubuntu fork), dash-to-panel, simple-taskbar
└── reset      dconf backup (timestamped) + reset, confirmation prompt
```

## Phases
1. **v3.0-alpha** — Cargo workspace, CLI parity for flags/menu/dry-run,
   unit tests for flag matrix (empty/typo/skip-all/glob cases).
2. **v3.0-beta** — download+checksum, extension install/enable,
   preset/components ported from bash with identical values.
3. **v3.0** — standalone dock/panel/taskbar, reset/uninstall,
   release binaries (x86_64 + aarch64) + checksum, one-line installer
   becomes a tiny bootstrap that fetches the binary.
4. **v3.1** — remove bash scripts, README rewrite, profile sync.

## Parity checklist (must not regress)
- `--only dock` / `--dock-only` / menu 1 = Dash to Dock only, no Liquid Glass
- Menu D/P/T standalone, R reset, 0 everything
- Flag validation loud, dry-run honest, exit codes truthful
- GLASSY_HOME guard, backup guards, timestamped reset backup
- Professional clean UI, no confetti

## Risks
- Binary distribution trust: publish sha256 + GitHub release assets.
- gsettings/dconf via CLI subprocess (no unstable bindings).
- Device confirmation still required per phase (pushed ≠ confirmed).

Clock: bundled fonts missing in repo; preset keeps glass clock off,
system clock is fallback until fonts are bundled with license.
