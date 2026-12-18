#!/usr/bin/env bash
# Prepare a live-build working directory for one dotos edition.
# Usage: configure-edition.sh full|lite WORKDIR ASSET_DIR
# Idempotent: an existing WORKDIR is cleaned (package cache is kept).
set -euo pipefail
. "$(dirname "$0")/lib.sh"
load_config

EDITION="${1:?edition}"; WORK="${2:?workdir}"; ASSETS="${3:?asset dir}"
case "${EDITION}" in full|lite) ;; *) die "edition must be full or lite" ;; esac
EDNAME="$(edition_name "${EDITION}")"
BASENAME="$(iso_basename "${EDITION}")"
VOLID="$(printf '%s_%s_%s' "${DOTOS_ID}" "${DOTOS_VERSION}" "${EDITION}" | tr '[:lower:].-' '[:upper:]__' | cut -c1-32)"

if [ "${EDITION}" = full ]; then
  VARIANT="Full"; PLYMOUTH="dotos"; EXTRA_APPEND=""
else
  VARIANT="Lite"; PLYMOUTH="dotos-static"; EXTRA_APPEND="loglevel=3 systemd.show_status=auto"
fi

step "Configuring ${EDNAME} in ${WORK}"
mkdir -p "${WORK}"
cd "${WORK}"
if [ -d config ]; then
  info "cleaning previous build (package cache is kept)"
  lb clean --binary >/dev/null 2>&1 || true
  lb clean >/dev/null 2>&1 || true
  rm -rf config auto
fi

lb config \
  --mode debian \
  --distribution "${DOTOS_DEBIAN_SUITE}" \
  --architecture amd64 \
  --archive-areas "${DOTOS_ARCHIVE_AREAS}" \
  --mirror-bootstrap "${DOTOS_MIRROR}" \
  --mirror-chroot "${DOTOS_MIRROR}" \
  --mirror-binary "${DOTOS_MIRROR}" \
  --mirror-chroot-security "${DOTOS_SECURITY_MIRROR}" \
  --mirror-binary-security "${DOTOS_SECURITY_MIRROR}" \
  --security true \
  --updates true \
  --binary-images iso-hybrid \
  --bootloaders "syslinux,grub-efi" \
  --uefi-secure-boot auto \
  --debian-installer none \
  --linux-flavours amd64 \
  --firmware-binary false \
  --firmware-chroot false \
  --apt-recommends true \
  --memtest none \
  --checksums sha256 \
  --zsync false \
  --chroot-squashfs-compression-type zstd \
  --iso-application "${EDNAME}" \
  --iso-publisher "${DOTOS_PUBLISHER}" \
  --iso-volume "${VOLID}" \
  --image-name "${BASENAME}" \
  --bootappend-live "boot=live components quiet splash" \
  --cache true \
  --cache-packages true >/dev/null
ok "lb config"

step "Package lists"
cp "${DOTOS_ROOT}/packages/common.list.chroot" config/package-lists/dotos-common.list.chroot
cp "${DOTOS_ROOT}/packages/${EDITION}.list.chroot" "config/package-lists/dotos-${EDITION}.list.chroot"
for list in "${DOTOS_ROOT}"/packages/installer-*.list.binary; do
  cp "${list}" "config/package-lists/dotos-$(basename "${list}")"
done

step "Overlays (common + ${EDITION})"
for layer in common "${EDITION}"; do
  src="${DOTOS_ROOT}/overlay/${layer}"
  mkdir -p config/includes.chroot config/includes.binary config/hooks/normal
  [ -d "${src}/includes.chroot" ] && cp -a "${src}/includes.chroot/." config/includes.chroot/
  [ -d "${src}/includes.binary" ] && cp -a "${src}/includes.binary/." config/includes.binary/
  [ -d "${src}/hooks/normal" ] && cp -a "${src}/hooks/normal/." config/hooks/normal/
done

step "Artwork"
C=config/includes.chroot
P="${ASSETS}/png"
install -d "${C}/usr/share/icons/hicolor/scalable/apps" "${C}/usr/share/dotos/branding" \
  "${C}/usr/share/backgrounds/dotos" "${C}/usr/share/dotos/boot" "${C}/usr/share/sounds/dotos" \
  config/includes.binary/boot/dotos
cp "${ASSETS}"/svg/icons/*.svg "${C}/usr/share/icons/hicolor/scalable/apps/"
for s in 48 128 256; do
  install -d "${C}/usr/share/icons/hicolor/${s}x${s}/apps"
  cp "${P}/icons/${s}/"*.png "${C}/usr/share/icons/hicolor/${s}x${s}/apps/"
done
cp "${ASSETS}"/svg/dotos-mark.svg "${ASSETS}"/svg/dotos-wordmark-*.svg "${P}/branding/dotos-logo-256.png" "${C}/usr/share/dotos/branding/"
# default account picture (Start menu header, login screen) instead of the
# distributor logo the icon theme falls back to
install -d "${C}/etc/skel"
cp "${P}/branding/dotos-logo-256.png" "${C}/etc/skel/.face"
ln -sf .face "${C}/etc/skel/.face.icon"
cp "${P}/wallpapers/dotos-login-1920x1080.png" "${C}/usr/share/backgrounds/dotos/dotos-login.png"
for f in "${P}"/wallpapers/dotos-*-1920x1080.png; do
  b="$(basename "${f}" -1920x1080.png)"
  [ "${b}" = dotos-login ] || cp "${f}" "${C}/usr/share/backgrounds/dotos/${b}.png"
done
cp "${P}/boot/grub-background.png" "${C}/usr/share/dotos/boot/"
cp "${P}/boot/grub-background.png" "${P}/boot/isolinux-splash.png" config/includes.binary/boot/dotos/
cp "${P}/plymouth/logo.png" "${P}/plymouth/dot.png" "${C}/usr/share/plymouth/themes/dotos/"
cp "${P}/plymouth/logo.png" "${P}/plymouth/dots.png" "${C}/usr/share/plymouth/themes/dotos-static/"
cp "${P}/calamares/logo.png" "${P}/calamares/welcome.png" "${C}/etc/calamares/branding/dotos/"
cp "${ASSETS}/sounds/startup.wav" "${C}/usr/share/sounds/dotos/"

if [ "${EDITION}" = full ]; then
  for key in bloom orbit ripple constellation; do
    title="$(printf '%s' "${key}" | sed 's/^./\U&/')"
    d="${C}/usr/share/wallpapers/dotos-${key}"
    install -d "${d}/contents/images" "${d}/contents/images_dark"
    for size in 1920x1080 2560x1440 3840x2160; do
      cp "${P}/wallpapers/dotos-${key}-light-${size}.png" "${d}/contents/images/${size}.png"
      cp "${P}/wallpapers/dotos-${key}-dark-${size}.png" "${d}/contents/images_dark/${size}.png"
    done
    cp "${P}/wallpapers/dotos-${key}-light-preview.png" "${d}/contents/screenshot.png"
    cat > "${d}/metadata.json" <<JSON
{
    "KPlugin": {
        "Authors": [ { "Name": "${DOTOS_PUBLISHER}" } ],
        "Id": "dotos-${key}",
        "License": "CC-BY-SA-4.0",
        "Name": "${DOTOS_NAME} ${title}"
    }
}
JSON
  done
  for lnf in org.dotos.desktop org.dotos.desktop.dark; do
    L="${C}/usr/share/plasma/look-and-feel/${lnf}/contents"
    install -d "${L}/splash/images" "${L}/previews"
    cp "${P}/plymouth/logo.png" "${L}/splash/images/logo.png"
    mode=light; [ "${lnf}" = org.dotos.desktop.dark ] && mode=dark
    cp "${P}/wallpapers/dotos-bloom-${mode}-preview.png" "${L}/previews/preview.png"
  done
else
  install -d "${C}/usr/share/themes"
  cp -a "${ASSETS}/xfwm4/dotos" "${ASSETS}/xfwm4/dotos-dark" "${C}/usr/share/themes/"
fi

step "Rendering @DOTOS_*@ placeholders"
declare -a pairs=(
  "DOTOS_NAME=${DOTOS_NAME}" "DOTOS_ID=${DOTOS_ID}" "DOTOS_VERSION=${DOTOS_VERSION}"
  "DOTOS_CODENAME=${DOTOS_CODENAME}" "DOTOS_PUBLISHER=${DOTOS_PUBLISHER}" "DOTOS_URL=${DOTOS_URL}"
  "DOTOS_DEBIAN_SUITE=${DOTOS_DEBIAN_SUITE}" "DOTOS_DEBIAN_VERSION=${DOTOS_DEBIAN_VERSION}"
  "DOTOS_LOCALE=${DOTOS_LOCALE}" "DOTOS_EXTRA_LOCALES=${DOTOS_EXTRA_LOCALES}" "DOTOS_KEYBOARD=${DOTOS_KEYBOARD}"
  "DOTOS_TIMEZONE=${DOTOS_TIMEZONE}" "DOTOS_LIVE_USER=${DOTOS_LIVE_USER}" "DOTOS_EDITION=${EDITION}"
  "DOTOS_EDITION_NAME=${EDNAME}" "DOTOS_VARIANT=${VARIANT}" "DOTOS_PLYMOUTH_THEME=${PLYMOUTH}"
  "DOTOS_EXTRA_APPEND=${EXTRA_APPEND}"
)
sed_args=()
for p in "${pairs[@]}"; do
  sed_args+=(-e "s|@${p%%=*}@|$(sed_escape "${p#*=}")|g")
done
grep -rlI '@DOTOS_' config/includes.chroot config/includes.binary config/hooks 2>/dev/null | while IFS= read -r f; do
  sed -i "${sed_args[@]}" "${f}"
done
if leftover="$(grep -rIl '@DOTOS_[A-Z_]*@' config/includes.chroot config/hooks 2>/dev/null)"; then
  die "unrendered placeholders in: ${leftover}"
fi
chmod +x config/hooks/normal/*
ok "${EDNAME} configured (ISO: ${BASENAME}.iso, volume ${VOLID})"
