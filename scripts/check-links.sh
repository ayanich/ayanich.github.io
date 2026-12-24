#!/usr/bin/env bash
# Link and anchor integrity for the site. Run from the repository root.
#
#   ./scripts/check-links.sh             both checks
#   ./scripts/check-links.sh --offline   only the first, with no network
#
# Checks two things, both deterministic and both cheap:
#
#   1. every href="#foo" resolves to an id="foo" in the same file. On a
#      single-page CV the nav IS the site, so a renamed section silently
#      breaks navigation with no error anywhere.
#   2. every external link in an <a> tag still answers.
#
set -euo pipefail
fail=0

offline=false
case "${1:-}" in
  "") ;;
  --offline) offline=true ;;
  *) echo "usage: $0 [--offline]" >&2; exit 2 ;;
esac

# Untracked pages count too, so a new page is checked before it's committed.
files=$(git ls-files --cached --others --exclude-standard '*.html')

# NOTE the `|| true` on every grep. grep exits 1 when it matches nothing, and
# under `set -o pipefail` + `set -e` that kills the script silently -- which is
# exactly what 404.html does, having no id= attributes at all.

echo "--- internal anchors ---"
broken=0
for f in $files; do
  ids=$(grep -oE 'id="[^"]+"' "$f" | sed 's/.*id="//;s/"//' | sort -u || true)
  anchors=$(grep -oE 'href="#[^"]+"' "$f" | sed 's/.*href="#//;s/"//' | sort -u || true)
  [ -z "$anchors" ] && continue
  for a in $anchors; do
    if ! printf '%s\n' "$ids" | grep -qx "$a"; then
      echo "  BROKEN  $f -> #$a"; broken=1; fail=1
    fi
  done
done
[ "$broken" = "0" ] && echo "  all anchors resolve"

if $offline; then
  echo "--- external links: skipped (--offline) ---"
  exit "$fail"
fi

echo "--- external links (<a> tags only) ---"
urls=$(grep -ohE '<a[^>]+href="https?://[^"]+"' $files \
       | grep -oE 'https?://[^"]+' | sort -u || true)
for u in $urls; do
  case "$u" in
    *linkedin.com*)
      echo "  SKIP  (LinkedIn answers datacenter IPs with 999 regardless)  $u"
      continue ;;
  esac
  code=$(curl -sSL -o /dev/null -w '%{http_code}' -m 20 --retry 2 "$u" || echo 000)
  case "$code" in
    2*|3*) echo "  OK    $code  $u" ;;
    *)     echo "  DEAD  $code  $u"; fail=1 ;;
  esac
done
exit "$fail"
