#!/usr/bin/env bash
# Verify that every package named in packages/*.list.* (and the extra
# packages installed by hooks) exists in the configured Debian release.
# Downloads the official Packages indices; needs network access to the
# Debian mirror. Exit status 1 if any package is missing.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
load_config
require_cmd curl xz

CACHE="${DOTOS_BUILD_DIR:-${DOTOS_ROOT}/build}/package-index"
mkdir -p "${CACHE}"
ALL="${CACHE}/all-${DOTOS_DEBIAN_SUITE}.txt"

step "Downloading package indices for ${DOTOS_DEBIAN_SUITE} (amd64 + i386)"
: > "${ALL}.tmp"
for suite in "${DOTOS_DEBIAN_SUITE}" "${DOTOS_DEBIAN_SUITE}-updates"; do
  for area in ${DOTOS_ARCHIVE_AREAS}; do
    for arch in amd64 i386 all; do
      url="${DOTOS_MIRROR}/dists/${suite}/${area}/binary-${arch}/Packages.xz"
      f="${CACHE}/${suite}_${area}_${arch}.xz"
      if [ ! -s "${f}" ] || [ -n "$(find "${f}" -mmin +1440)" ]; then
        curl -fsSL "${url}" -o "${f}" 2>/dev/null || { : > "${f}"; continue; }
      fi
      [ -s "${f}" ] || continue
      xz -dc "${f}" | awk -v a="${arch}" '/^Package: /{p=$2} /^Provides: /{v=$0} /^$/{if(p!="") print p" "a; p=""}' >> "${ALL}.tmp"
    done
  done
done
sort -u "${ALL}.tmp" > "${ALL}"; rm -f "${ALL}.tmp"
[ -s "${ALL}" ] || die "could not download any package index from ${DOTOS_MIRROR}"
info "$(cut -d' ' -f1 "${ALL}" | sort -u | wc -l) package names known"

missing=0
check() { # name arch(optional)
  local n="$1" a="${2:-}"
  if [ -n "${a}" ]; then
    grep -q "^${n} ${a}\$" "${ALL}" && return 0
  else
    grep -qE "^${n} (amd64|all)\$" "${ALL}" && return 0
  fi
  printf '  MISSING: %s%s\n' "${n}" "${a:+:${a}}"; missing=$((missing + 1))
}

for list in "${DOTOS_ROOT}"/packages/*.list.*; do
  step "Checking $(basename "${list}")"
  while read -r pkg; do
    [ -n "${pkg}" ] && check "${pkg}"
  done < <(sed -e 's/#.*//' -e 's/[[:space:]]//g' "${list}" | grep -v '^$')
done
step "Checking packages installed by hooks"
check wine32 i386

if [ "${missing}" -eq 0 ]; then ok "all packages exist in ${DOTOS_DEBIAN_SUITE}"; else die "${missing} package(s) missing"; fi
