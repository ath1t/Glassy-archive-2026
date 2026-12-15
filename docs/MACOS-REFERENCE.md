# macOS reference mapping

Design references used for the Glassy macOS preset (`presets/macos.sh`):

- Apple Design Resources: https://developer.apple.com/design/resources/
  (macOS 27 UI Kit, SF Pro, SF Symbols, Icon Composer)
- macOS 27.3 feature tour (MacVince): https://youtu.be/SuFWTRvqwOs

## How the references map to Glassy

| macOS reference | Glassy implementation |
|---|---|
| Menu bar, translucent, Live Activities pill | Top bar one-pill, attached to edge, notifications/OSD/menus grow out of it |
| Dock, floating frosted slab | Dock glass, 26px radius, 8px margin, dots, minimize-on-click |
| Menus/popovers, 22-28px radius, specular edge | Menu/panel-menu glass 24px, blur 10, specular intensity 0.35 |
| Control Center grouped tiles, capsule toggles | Quick Settings 24px tiles, 999px toggle radius |
| Notification banners, dark glass cards | Notification/OSD dark tint `#1c1c1e`, 24px radius |
| Traffic lights, left | `button-layout 'close,minimize,maximize:'` |
| SF Pro | Inter if installed (closest free match; SF Pro licence does not permit bundling for Linux) |
| SF Symbols | Papirus icon theme if installed (SF Symbols licence is Apple-platform only) |
| System blue accent | GNOME `accent-color 'blue'` |
| Adaptive Dark Mode | Dark color scheme |
| Window corners standardized 20pt (macOS 27); Dock/CC/notifications 26pt | Application 20px; Dock/Quick Settings/notifications/OSD 26px |

## Limits

Apple's UI kits, fonts and symbols are licensed for designing software
for Apple platforms; Glassy does not bundle or redistribute them. Values
above are original approximations of the design language, tuned in the
extension preferences. GNOME cannot replicate macOS app-level features
(Siri actions, Safari tabs, permission sheets) — only the glass surfaces.
