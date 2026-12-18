#!/usr/bin/env bash
# Join split dotos ISO parts (*.iso.part000, ...) in the current folder
# and verify each result against its .sha256 file.
set -euo pipefail
shopt -s nullglob
found=0
for first in *.iso.part000; do
  found=1
  iso="${first%.part000}"
  echo "==> Joining ${iso}"
  cat "${iso}".part[0-9][0-9][0-9] > "${iso}"   # not .parts.sha256
  if [ -f "${iso}.sha256" ]; then
    if command -v sha256sum >/dev/null 2>&1; then sha256sum -c "${iso}.sha256"; else shasum -a 256 -c "${iso}.sha256"; fi
  fi
done
[ "${found}" -eq 1 ] || { echo "No *.iso.part000 files in $(pwd)" >&2; exit 1; }
