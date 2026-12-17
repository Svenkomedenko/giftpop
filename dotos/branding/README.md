# dotos branding (snapshot)

These files are a **reference snapshot** of the artwork produced by
`scripts/generate-assets.py`. The build regenerates everything from code
(using `DOTOS_NAME` from `dotos.conf`), so PNGs never need hand editing.

| Item | File(s) |
|---|---|
| Logo mark (dot motif: large accent dot + small teal dot) | `logo/dotos-mark.svg` |
| Wordmarks (for light / dark backgrounds) | `logo/dotos-wordmark-light.svg`, `logo/dotos-wordmark-dark.svg` |
| Icons: Start button, installer, widgets board | `logo/dotos-start.svg`, `logo/dotos-installer.svg`, `logo/dotos-widgets.svg` |
| Wallpapers Bloom, Orbit, Ripple, Constellation (light + dark) | `wallpapers/*.svg`, previews in `previews/` |
| Login screen | `wallpapers/dotos-login.svg` |
| Boot screens (GRUB 1920x1080, isolinux 640x480) | `boot/*.svg` |
| Startup sound | generated at build time (`startup.wav`, synthesised bell chime) |
| Lite widgets board (screenshot, offline state) | `previews/lite-widgets-board.png` |

## Colour palette

| Name | Hex | Use |
|---|---|---|
| Dot Blue (accent) | `#1E66F5` | selection, buttons, focus, Start icon |
| Dot Blue light | `#4C8DFF` | hover, dark-mode accent |
| Violet | `#7A5CFF` | gradients, visited links |
| Teal | `#12B5A6` | logo dot, positive accents |
| Coral | `#FF6B5B` | dark-mode warnings, wallpaper highlights |
| Light surfaces | `#F3F5F9` / `#FFFFFF` | window / view background |
| Dark surfaces | `#1B1E24` / `#15181E` | window / view background |
| Text | `#1A1D23` (light) / `#E8EAEE` (dark) | foreground |
| Close button hover | `#D93A2B` | xfwm4 close button |

Typography: **Inter** (SIL OFL 1.1) for UI and wordmark, **Noto Sans Mono**
for terminals. Icons: **Papirus** (GPL-3.0). Cursor: **Breeze** (GPL-2.0+).

All artwork in this folder: CC BY-SA 4.0 (see `../CREDITS.md`).
