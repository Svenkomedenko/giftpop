#!/usr/bin/env bash
# =====================================================================
#  dotos build — native build on a Debian (or Debian-based) machine.
#    sudo ./build.sh [full|lite|all]
#  Output: ./out/<id>-<version>-<edition>-amd64.iso + .sha256
#  Re-running is safe: work dirs are cleaned, the apt cache is reused.
# =====================================================================
set -euo pipefail
DOTOS_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export DOTOS_ROOT
. "${DOTOS_ROOT}/scripts/lib.sh"

usage() { echo "usage: $0 [full|lite|all]"; exit 2; }
TARGET="${1:-all}"
case "${TARGET}" in full) EDITIONS=(full) ;; lite) EDITIONS=(lite) ;; all) EDITIONS=(full lite) ;; -h|--help) usage ;; *) usage ;; esac

if [ "$(id -u)" -ne 0 ]; then
  step "Root rights are needed (debootstrap, chroot, mount) — re-running with sudo"
  exec sudo -E "$0" "$@"
fi

load_config
BUILD_DIR="${DOTOS_BUILD_DIR:-${DOTOS_ROOT}/build}"
OUT_DIR="${DOTOS_OUT_DIR:-${DOTOS_ROOT}/out}"
ASSETS="${BUILD_DIR}/assets"
mkdir -p "${BUILD_DIR}" "${OUT_DIR}"

step "Checking the build host"
require_cmd lb debootstrap apt-ftparchive xorriso mksquashfs rsvg-convert python3 sha256sum mkfs.fat mcopy
lbver="$(lb --version 2>/dev/null | head -n1 | grep -oE '[0-9]{8}' | head -n1 || true)"
if [ -z "${lbver}" ] || [ "${lbver}" -lt 20230502 ]; then
  die "Debian live-build >= 20230502 is required (found: $(lb --version 2>/dev/null | head -n1)).
       Ubuntu's live-build is a different fork. Use ./docker-build.sh instead."
fi
[ -e "/usr/share/debootstrap/scripts/${DOTOS_DEBIAN_SUITE}" ] || die "debootstrap does not know '${DOTOS_DEBIAN_SUITE}'; update debootstrap or use ./docker-build.sh"
avail_gb="$(df -Pk "${BUILD_DIR}" | awk 'NR==2 {print int($4/1048576)}')"
need=$(( ${#EDITIONS[@]} * 30 ))
[ "${avail_gb}" -ge "${need}" ] || warn "only ${avail_gb} GB free in ${BUILD_DIR}; about ${need} GB recommended"
ok "live-build ${lbver}, ${avail_gb} GB free"

step "Generating ${DOTOS_NAME} artwork"
DOTOS_NAME="${DOTOS_NAME}" python3 "${DOTOS_ROOT}/scripts/generate-assets.py" "${ASSETS}"
"${DOTOS_ROOT}/scripts/render-assets.sh" "${ASSETS}"

for ed in "${EDITIONS[@]}"; do
  WORK="${BUILD_DIR}/${ed}"
  base="$(iso_basename "${ed}")"
  "${DOTOS_ROOT}/scripts/configure-edition.sh" "${ed}" "${WORK}" "${ASSETS}"

  step "Building $(edition_name "${ed}") — this takes a long time (download + compression)"
  started=$(date +%s)
  ( cd "${WORK}" && lb build ) 2>&1 | tee "${WORK}/build.log"
  iso="$(find "${WORK}" -maxdepth 1 -name '*.iso' -newer "${WORK}/config/package-lists" | head -n1)"
  [ -n "${iso}" ] && [ -s "${iso}" ] || die "no ISO produced for ${ed}; see ${WORK}/build.log"

  mv -f "${iso}" "${OUT_DIR}/${base}.iso"
  ( cd "${OUT_DIR}" && sha256sum "${base}.iso" > "${base}.iso.sha256" )
  if [ -n "${SUDO_UID:-}" ]; then chown "${SUDO_UID}:${SUDO_GID:-${SUDO_UID}}" "${OUT_DIR}/${base}.iso"*; fi
  ok "${OUT_DIR}/${base}.iso ($(du -h "${OUT_DIR}/${base}.iso" | cut -f1), $(( ($(date +%s) - started) / 60 )) min)"
done

step "Done"
ls -lh "${OUT_DIR}"/*.iso
