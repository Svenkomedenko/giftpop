#!/usr/bin/env bash
# Check the desktop-file IDs used for Start-menu names, pins and
# favourites against the Contents index of the Debian release.
# Needs network access to the Debian mirror (Contents files are large).
set -euo pipefail
. "$(dirname "$0")/lib.sh"
load_config
require_cmd curl gzip

CACHE="${DOTOS_BUILD_DIR:-${DOTOS_ROOT}/build}/package-index"
mkdir -p "${CACHE}"
IDS="${CACHE}/desktop-ids.txt"
step "Downloading Contents indices (this is ~100 MB once)"
: > "${IDS}.tmp"
for area in main contrib non-free; do
 for arch in amd64 all; do
  f="${CACHE}/Contents-${area}-${arch}.gz"
  [ -s "${f}" ] || curl -fsSL "${DOTOS_MIRROR}/dists/${DOTOS_DEBIAN_SUITE}/${area}/Contents-${arch}.gz" -o "${f}"
  gzip -dc "${f}" | awk '$1 ~ /^usr\/share\/applications\/.*\.desktop$/ {n=$1; sub(/.*\//,"",n); print n" "$2}' >> "${IDS}.tmp"
 done
done
sort -u "${IDS}.tmp" > "${IDS}"; rm -f "${IDS}.tmp"

for ed in full lite; do
  step "apps.tsv (${ed}): first available candidate per row"
  tsv="${DOTOS_ROOT}/overlay/${ed}/includes.chroot/usr/share/dotos/apps.tsv"
  while IFS=$'\t' read -r key ids name _rest; do
    case "${key}" in ''|'#'*) continue ;; esac
    hit=""
    IFS=',' read -r -a cands <<< "${ids}"
    for c in "${cands[@]}"; do
      if grep -q "^${c} " "${IDS}"; then hit="${c}"; break; fi
      [ -e "${DOTOS_ROOT}/overlay/${ed}/includes.chroot/usr/share/applications/${c}" ] && { hit="${c} (dotos)"; break; }
    done
    if [ -n "${hit}" ]; then printf '  ok       %-12s %-16s %s\n' "${key}" "${name}" "${hit}"
    else printf '  MISSING  %-12s %-16s %s\n' "${key}" "${name}" "${ids}"; fi
  done < "${tsv}"
done
