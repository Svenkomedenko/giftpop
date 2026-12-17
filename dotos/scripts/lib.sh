#!/usr/bin/env bash
# Shared helpers for the dotos build scripts. Source, do not execute.
# shellcheck disable=SC2034

DOTOS_ROOT="${DOTOS_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

if [ -t 1 ]; then
  C_BLUE=$'\033[1;34m'; C_GREEN=$'\033[1;32m'; C_YELLOW=$'\033[1;33m'
  C_RED=$'\033[1;31m'; C_RESET=$'\033[0m'
else
  C_BLUE=""; C_GREEN=""; C_YELLOW=""; C_RED=""; C_RESET=""
fi

step() { printf '%s==>%s %s\n' "${C_BLUE}" "${C_RESET}" "$*"; }
info() { printf '    %s\n' "$*"; }
ok()   { printf '%s ok%s %s\n' "${C_GREEN}" "${C_RESET}" "$*"; }
warn() { printf '%s!!%s %s\n' "${C_YELLOW}" "${C_RESET}" "$*" >&2; }
die()  { printf '%sERROR:%s %s\n' "${C_RED}" "${C_RESET}" "$*" >&2; exit 1; }

load_config() {
  # shellcheck source=../dotos.conf
  . "${DOTOS_ROOT}/dotos.conf"
  [ -n "${DOTOS_ID}" ] || die "DOTOS_NAME must contain at least one letter or digit"
}

# Escape a value for use as the replacement part of sed s|||
sed_escape() { printf '%s' "$1" | sed -e 's/[\\|&]/\\&/g'; }

edition_name() {
  case "$1" in
    full) printf '%s' "${DOTOS_FULL_NAME}" ;;
    lite) printf '%s' "${DOTOS_LITE_NAME}" ;;
    *) die "unknown edition: $1" ;;
  esac
}

iso_basename() { printf '%s-%s-%s-amd64' "${DOTOS_ID}" "${DOTOS_VERSION}" "$1"; }

require_cmd() {
  local missing=""
  for c in "$@"; do command -v "$c" >/dev/null 2>&1 || missing="${missing} ${c}"; done
  [ -z "${missing}" ] || die "missing commands:${missing}"
}
