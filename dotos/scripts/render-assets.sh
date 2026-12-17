#!/usr/bin/env bash
# Render the generated SVG artwork to PNG (needs rsvg-convert from
# librsvg2-bin and the Inter font for the wordmarks).
# Usage: render-assets.sh ASSET_DIR
set -euo pipefail
. "$(dirname "$0")/lib.sh"

A="${1:?usage: render-assets.sh ASSET_DIR}"
require_cmd rsvg-convert
R="${A}/png"
mkdir -p "${R}/wallpapers" "${R}/boot" "${R}/plymouth" "${R}/calamares" "${R}/branding" "${R}/icons"

render() { # in out width height
  if [ ! -s "$2" ] || [ "$1" -nt "$2" ]; then
    rsvg-convert -w "$3" -h "$4" -o "$2" "$1"
  fi
}

step "Rendering wallpapers"
for f in "${A}"/svg/wallpapers/*.svg; do
  b="$(basename "${f}" .svg)"
  for size in 1920x1080 2560x1440 3840x2160; do
    render "${f}" "${R}/wallpapers/${b}-${size}.png" "${size%x*}" "${size#*x}"
  done
  render "${f}" "${R}/wallpapers/${b}-preview.png" 640 360
done
render "${A}/svg/dotos-login.svg" "${R}/wallpapers/dotos-login-1920x1080.png" 1920 1080

step "Rendering boot screens, splash and installer images"
render "${A}/svg/boot/grub-background.svg" "${R}/boot/grub-background.png" 1920 1080
render "${A}/svg/boot/isolinux-splash.svg" "${R}/boot/isolinux-splash.png" 640 480
render "${A}/svg/plymouth/logo.svg" "${R}/plymouth/logo.png" 160 160
render "${A}/svg/plymouth/dot.svg" "${R}/plymouth/dot.png" 14 14
render "${A}/svg/plymouth/dots.svg" "${R}/plymouth/dots.png" 102 14
render "${A}/svg/dotos-mark.svg" "${R}/calamares/logo.png" 128 128
rsvg-convert -h 160 -o "${R}/calamares/welcome.png" "${A}/svg/calamares/welcome.svg"
render "${A}/svg/dotos-mark.svg" "${R}/branding/dotos-logo-256.png" 256 256
for i in "${A}"/svg/icons/*.svg; do
  for s in 48 128 256; do
    mkdir -p "${R}/icons/${s}"
    render "${i}" "${R}/icons/${s}/$(basename "${i}" .svg).png" "${s}" "${s}"
  done
done
ok "artwork rendered to ${R}"
