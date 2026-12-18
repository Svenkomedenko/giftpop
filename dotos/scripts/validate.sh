#!/usr/bin/env bash
# Static checks of the whole kit (no network needed):
#  ShellCheck for all shell scripts and hooks, Python syntax, YAML, JSON,
#  XML, INI-style files (.desktop, KDE rc, colour schemes, plymouth,
#  themerc), JavaScript syntax (node, if installed), QML (qmllint, if
#  installed), unknown @DOTOS_*@ placeholders.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
cd "${DOTOS_ROOT}"
fail=0
run() { if "$@"; then :; else fail=1; fi; }

step "shellcheck"
mapfile -t shfiles < <(
  { find . -path ./build -prune -o -path ./out -prune -o -type f \( -name '*.sh' -o -name '*.hook.*' \) -print
    grep -rlE '^#!.*(/sh|bash)' overlay --include='*' 2>/dev/null || true; } | sort -u)
for f in "${shfiles[@]}"; do run shellcheck -x -S warning "${f}"; done
info "${#shfiles[@]} files"

step "Python"
for f in scripts/generate-assets.py overlay/common/includes.chroot/usr/bin/dotos-widgets \
         overlay/common/includes.chroot/usr/local/sbin/dotos-app-names; do
  run python3 -m py_compile "${f}"
done
find . -name __pycache__ -type d -prune -exec rm -rf {} +

step "YAML (workflow, Calamares branding)"
run python3 - <<'PY'
import sys, yaml, glob
bad = 0
for f in [".github/workflows/build-iso.yml"] + glob.glob("overlay/**/branding.desc", recursive=True):
    try:
        yaml.safe_load(open(f))
    except Exception as e:
        print("  YAML error", f, e); bad = 1
sys.exit(bad)
PY
if command -v yamllint >/dev/null 2>&1; then
  run yamllint -d '{extends: relaxed, rules: {line-length: disable}}' .github/workflows/build-iso.yml
fi

step "JSON / XML / INI"
run python3 - <<'PY'
import configparser, fnmatch, json, os, sys, xml.dom.minidom as md
bad = 0
ALL = [os.path.join(d, f) for d, _s, fs in os.walk("overlay") for f in fs]   # includes hidden dirs


class glob:  # minimal stand-in that also walks hidden directories
    @staticmethod
    def glob(pattern, recursive=True):
        pat = pattern.split("/")[-1]
        return [f for f in ALL if fnmatch.fnmatch(os.path.basename(f), pat)]

for f in glob.glob("overlay/**/*.json", recursive=True):
    try:
        json.load(open(f))
    except Exception as e:
        print("  JSON error", f, e); bad = 1
for f in glob.glob("overlay/**/*.xml", recursive=True):
    try:
        md.parse(f)
    except Exception as e:
        print("  XML error", f, e); bad = 1
ini = []
for pat in ("*.desktop", "*.colors", "*.plymouth", "*rc", "defaults", "*.conf", "kcm-about-distrorc",
            "theme.conf.user", "mimeapps.list", "*.rc", "*.service"):
    ini += glob.glob("overlay/**/" + pat, recursive=True)
skip = ("/etc/default/", "zramswap", "/apt.conf.d/", "/modules.d/")
for f in sorted(x for x in set(ini) if __import__("os").path.isfile(x)):
    if any(s in f for s in skip) or f.endswith(".hook.chroot"):
        continue
    text = open(f, encoding="utf-8").read()
    if f.endswith(".rc") and not text.lstrip().startswith("["):
        text = "[panel-plugin]\n" + text   # xfce plugin rc files have no group header
    cp = configparser.ConfigParser(strict=True, interpolation=None, delimiters=("=",))
    cp.optionxform = str
    try:
        cp.read_string(text, source=f)
    except Exception as e:
        print("  INI error", f, str(e).splitlines()[0]); bad = 1
print("  checked %d JSON, %d XML, %d INI-style files" % (
    len(glob.glob("overlay/**/*.json", recursive=True)), len(glob.glob("overlay/**/*.xml", recursive=True)), len(set(ini))))
sys.exit(bad)
PY

step "JavaScript / QML"
if command -v node >/dev/null 2>&1; then
  while IFS= read -r f; do run node --check "${f}"; done < <(find overlay -name '*-layout.js' -o -name 'main.js')
  sed '1d' overlay/full/includes.chroot/usr/share/plasma/plasmoids/org.dotos.widgets/contents/code/net.js > /tmp/dotos-net-check.js
  run node --check /tmp/dotos-net-check.js; rm -f /tmp/dotos-net-check.js
else
  warn "node not installed: JavaScript not checked"
fi
QMLLINT="$(command -v qmllint || ls /usr/lib/qt6/bin/qmllint 2>/dev/null || true)"
if [ -n "${QMLLINT}" ]; then
  # Plasma/Kirigami modules are normally missing on a build host, so only
  # real syntax errors (not unresolved imports) fail the check.
  while IFS= read -r f; do
    if "${QMLLINT}" "${f}" 2>&1 | grep -qiE 'syntax error|expected token|unexpected token'; then
      "${QMLLINT}" "${f}" 2>&1 | grep -iE 'syntax error|expected token|unexpected token' >&2; fail=1
    fi
  done < <(find overlay -name '*.qml')
  info "QML syntax checked with ${QMLLINT}"
else
  warn "qmllint not installed: QML syntax checked only at runtime"
fi

step "Placeholders"
known='@DOTOS_(NAME|ID|VERSION|CODENAME|PUBLISHER|URL|DEBIAN_SUITE|DEBIAN_VERSION|LOCALE|EXTRA_LOCALES|KEYBOARD|TIMEZONE|LIVE_USER|EDITION|EDITION_NAME|VARIANT|PLYMOUTH_THEME|EXTRA_APPEND)@'
if grep -rhoE '@DOTOS_[A-Z_]+@' overlay | sort -u | grep -vE "^${known}\$"; then
  warn "unknown placeholders above"; fail=1
fi

[ "${fail}" -eq 0 ] && ok "all static checks passed" || die "some checks failed"
