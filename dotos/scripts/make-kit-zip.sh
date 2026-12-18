#!/usr/bin/env bash
# Package the build kit (sources only, no build output) as one .zip.
# Usage: make-kit-zip.sh [OUTPUT.zip]
set -euo pipefail
. "$(dirname "$0")/lib.sh"
load_config
require_cmd zip
out="${1:-${DOTOS_ROOT}/../${DOTOS_ID}-build-kit-${DOTOS_VERSION}.zip}"
out="$(cd "$(dirname "${out}")" && pwd)/$(basename "${out}")"
parent="$(dirname "${DOTOS_ROOT}")"; dir="$(basename "${DOTOS_ROOT}")"
rm -f "${out}"
( cd "${parent}" && zip -qr -X "${out}" "${dir}" -x "${dir}/build/*" "${dir}/out/*" "*/__pycache__/*" "${dir}/.git/*" )
ok "${out} ($(du -h "${out}" | cut -f1))"
