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

## Apple macOS 27 UI Kit (Sketch) specs copied

Source: https://www.sketch.com/s/57153a31-3379-4737-8ac6-dbfd6525f052
(public viewer; dimensions/hex/type exact, radii visual estimates)

- Menu bar: transparent, white semibold text on wallpaper, 24pt menu hit areas
- Menus: detached glass dropdown, ~14-16pt radius, 24pt items, blue inset selection pill
- Dock: floating glass strip ~16-20pt radius, 36x47 icon cells, dot indicators, separator before Trash
- Windows: ~12-16pt corners, traffic lights 14pt circles, glass capsule toolbar controls 28-32pt
- Notifications: 344x80 banners, ~16-20pt radius
- Type: SF Pro, Body/Menu 13/16, Headline 13/16 Semibold (Inter used on Linux)
- Grays: #8E8E93 / #AEAEB2 / #C7C7CC / #D1D1D6 / #E5E5EA / #F2F2F7; accent ~#0A84FF
- Preset v6 values: menu bar tint 0.03, dock 18px, menus 16px, notifications/OSD 18px, windows 14px, dock icons 44px

## Lock screen

Preset v7: lock shield wallpaper = desktop wallpaper, lock enabled with
no delay, notifications shown, Blur My Shell lockscreen blur (sigma 30,
brightness 0.75) when that extension is installed. The GDM login screen
itself is system-level (gresource) and is not themed user-level; the
in-session lock shield clock follows the Inter interface font.
