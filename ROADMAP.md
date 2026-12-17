# Glassy Roadmap

Glassy is Liquid Glass for GNOME Shell: a real refractive shader
extension with a one-line installer and a curated macOS-inspired preset.
This roadmap tracks what is released, what is merged but not yet
released, and what still needs device confirmation. It is a plan, not a
promise of dates.

Status key:

- **Released** — published as a GitHub release with tarball + checksum.
- **Merged, unreleased** — on `main`, not in a release yet.
- **Device-unconfirmed** — implemented, but not yet confirmed on a real
  Ubuntu/GNOME machine by the maintainer.
- **Planned** — not implemented yet.

## Current state

### v2.9.0 — latest release

- Liquid Glass shader extension (MIT core by
  [ryohsuke1231/liquid-glass](https://github.com/ryohsuke1231/liquid-glass),
  attribution preserved) with Thio's installer and macOS preset.
- One-line install (`get.sh`), clone install (`install.sh`), interactive
  numbered menu, professional installer UI.
- Modular install: `--only` / `--skip` / `--list` with components
  `dock`, `menubar`, `quick-settings`, `menus`, `notifications`,
  `traffic-lights`, `lockscreen`, `clock`, `material`, `system`.
- Standalone options that install no Liquid Glass and change no
  macOS-style settings: `--dock-only` (Dash to Dock), `--dash-to-panel`,
  `--simple-taskbar`.
- `--reset`: backs up `~/.config/dconf/user`, then
  `dconf reset -f /org/gnome/` — this clears all GNOME preferences, so
  log back in afterwards.
- macOS preset: menu bar, floating dock, Quick Settings capsule tiles
  with black text/icons, traffic-light window controls, clear (not
  milky/pillowy) glass, Inter + Papirus.
- GNOME Shell 46–51 supported by extension metadata; Ubuntu 24.04 /
  GNOME 46 and Ubuntu 26.04 / GNOME 50 device-verified for the earlier
  theme line.

### Merged on `main`, unreleased

- Installer honesty fixes: standalone dock/panel/taskbar scripts fetch
  fresh instead of silently running a stale local copy, `GLASSY_REF`
  pinning works on clone and tarball routes, and preset/reset failures
  now exit non-zero instead of printing success.

## Open issues

### Needs device confirmation

These are implemented but not yet confirmed on the maintainer's real
machine. Until then they are not claimed as fixed:

- Panel flicker and text truncation during menu/Quick Settings
  animations.
- Black Quick Settings text and icons on Golden Gate tiles.
- Traffic lights rendering as true circles at the correct size.
- Clear-glass material feel (see-through, not frosted/pillowy).
- `--reset`, modular `--only`/`--skip` installs, and the standalone
  `--dock-only` / `--dash-to-panel` / `--simple-taskbar` paths,
  including that dock-only installs only the dock.

### Known gaps

- **Quick Settings CSS scoping** — black-text rules need tighter
  scoping so they cannot leak into other Shell surfaces.
- **Clock fonts** — clock font files are not bundled, so the glass
  clock falls back to the system font and stays off until fonts are
  included with a clear licence.
- **Modular drift** — component definitions can drift between the
  preset, installer, and menu; disable paths are not fully symmetric
  with enable paths for every component.
- **Download integrity** — the moving-`main` `curl | bash` route has
  no checksum/signature verification yet. Pinning a release with
  `GLASSY_REF` is the safer route until this lands.
- **Screenshots** — README and any future listing still need real
  desktop / Quick Settings / titlebar screenshots from a device.

## Planned versions

### Next patch release (v2.9.x)

- Ship the merged installer honesty fixes as a release with tarball +
  checksum, verified to contain the extension `dist/` files.
- Device-confirm the checklist above and fix what the screenshots show.
- Scope the Quick Settings black-text CSS.

### v2.10 — visual polish

- Bundle clock fonts (or document the fallback honestly) and enable
  the glass clock.
- Traffic-light and clear-glass tuning from device screenshots.
- Real screenshots in the README.
- Reduce modular drift: one component definition shared by preset,
  installer, and menu, with symmetric enable/disable.

### v3.0 — distribution and settings

- A settings experience for tuning surfaces without editing scripts.
- Verified GNOME 51 behaviour.
- Download integrity for the installer (checksum or signed release
  route by default).
- Evaluate an extensions.gnome.org listing once device confirmation,
  screenshots, and settings are in place. Nothing is submitted until
  the maintainer approves it.

## Non-goals

- Literal 100% macOS: GNOME cannot reproduce every macOS behaviour,
  and Apple fonts, icons, and assets are not bundled. Inter and
  Papirus are the freely licensed matches.
- Removing upstream attribution: the MIT shader-core credit stays.
- Root installs or package-manager requirements: everything stays in
  the user profile.

## How to help

- Test on a real Ubuntu/GNOME machine and report the GNOME version,
  install route used (one-liner, clone, `--only`, standalone), and a
  screenshot if a visual issue appears.
- Report installer failures with the exact command and exit output —
  a silent success message on failure is a bug.
- Open issues and pull requests on
  [ath1t/Glassy](https://github.com/ath1t/Glassy). A star helps others
  find the project.
