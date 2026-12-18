#!/usr/bin/env bash
# =====================================================================
#  dotos build in a privileged Docker container (Windows, macOS, Linux)
#    ./docker-build.sh [full|lite|all]
#  Windows: run from WSL 2 or Git Bash with Docker Desktop running.
#  The chroot lives in a Docker volume (or DOTOS_BUILD_DIR on Linux),
#  because live-build cannot work on Windows/macOS shared folders.
# =====================================================================
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-all}"
case "${TARGET}" in full|lite|all) ;; *) echo "usage: $0 [full|lite|all]" >&2; exit 2 ;; esac
IMAGE="${DOTOS_BUILDER_IMAGE:-dotos-builder:trixie}"
export MSYS_NO_PATHCONV=1   # Git Bash on Windows: do not rewrite /paths
VOLUME="${DOTOS_BUILD_VOLUME:-dotos-build}"

echo "==> Checking Docker"
command -v docker >/dev/null 2>&1 || { echo "ERROR: docker not found (install Docker Desktop)" >&2; exit 1; }
docker info >/dev/null 2>&1 || { echo "ERROR: Docker is not running" >&2; exit 1; }

echo "==> Building the builder image ${IMAGE} (cached after the first run)"
docker build --platform linux/amd64 -t "${IMAGE}" "${ROOT}"

mkdir -p "${ROOT}/out"
if [ -n "${DOTOS_BUILD_DIR:-}" ]; then
  mkdir -p "${DOTOS_BUILD_DIR}"
  BUILD_MOUNT="${DOTOS_BUILD_DIR}:/dotos-work"
  echo "==> Using host build directory ${DOTOS_BUILD_DIR}"
else
  docker volume create "${VOLUME}" >/dev/null
  BUILD_MOUNT="${VOLUME}:/dotos-work"
  echo "==> Using Docker volume ${VOLUME} for the chroot and package cache"
fi

echo "==> Building ${TARGET} (privileged container; this can take hours)"
docker run --rm --privileged --platform linux/amd64 \
  -v "${ROOT}:/dotos" \
  -v "${BUILD_MOUNT}" \
  -e DOTOS_BUILD_DIR=/dotos-work \
  -e DOTOS_OUT_DIR=/dotos/out \
  -e SUDO_UID="$(id -u)" -e SUDO_GID="$(id -g)" \
  "${IMAGE}" "${TARGET}"

echo "==> ISOs and checksums:"
ls -lh "${ROOT}/out"
