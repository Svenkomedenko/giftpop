#!/usr/bin/env bash
# Prepare ISOs for a GitHub Release: every asset must be < 2 GiB, so
# larger ISOs are split into numbered parts. Writes everything to
# OUT/release/ with per-ISO .sha256 files and JOIN-INSTRUCTIONS.txt.
# Usage: split-iso.sh [OUT_DIR]
set -euo pipefail
. "$(dirname "$0")/lib.sh"
load_config

OUT="${1:-${DOTOS_ROOT}/out}"
REL="${OUT}/release"
rm -rf "${REL}"; mkdir -p "${REL}"
limit=$(( 2000 * 1024 * 1024 ))

shopt -s nullglob
isos=("${OUT}"/*.iso)
[ "${#isos[@]}" -gt 0 ] || die "no ISO files in ${OUT}"

for iso in "${isos[@]}"; do
  name="$(basename "${iso}")"
  size="$(stat -c %s "${iso}")"
  sha256sum "${iso}" | sed "s|  .*/|  |" > "${REL}/${name}.sha256"
  if [ "${size}" -gt "${limit}" ]; then
    step "Splitting ${name} ($(( size / 1048576 )) MiB) into ${DOTOS_SPLIT_SIZE} parts"
    split -b "${DOTOS_SPLIT_SIZE}" -d -a 3 "${iso}" "${REL}/${name}.part"
    ( cd "${REL}" && sha256sum "${name}".part[0-9][0-9][0-9] > "${name}.parts.sha256" )
  else
    step "Copying ${name} (fits in one release asset)"
    cp "${iso}" "${REL}/${name}"
  fi
done

cp "${DOTOS_ROOT}/scripts/join-iso.sh" "${DOTOS_ROOT}/scripts/join-iso.ps1" "${REL}/"
cat > "${REL}/JOIN-INSTRUCTIONS.txt" <<TXT
${DOTOS_NAME} ISO images larger than 2 GiB are published in parts
(<name>.iso.part000, .part001, ...). Download ALL parts of one ISO
into the same folder, then join them:

Linux / macOS:
    cat ${DOTOS_ID}-*-full-amd64.iso.part[0-9][0-9][0-9] > ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso
    sha256sum -c ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso.sha256     (macOS: shasum -a 256 -c)
  or simply:  ./join-iso.sh

Windows (PowerShell, in the download folder):
    powershell -ExecutionPolicy Bypass -File .\\join-iso.ps1
  or in Command Prompt:
    copy /b ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso.part000 + ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso.part001 + ... ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso
    certutil -hashfile ${DOTOS_ID}-${DOTOS_VERSION}-full-amd64.iso SHA256

Compare the printed hash with the .sha256 file before using the ISO.
TXT
ok "release files in ${REL}"
ls -lh "${REL}"
