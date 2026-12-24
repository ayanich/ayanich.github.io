#!/usr/bin/env bash
# The checks to pass before a change is done. The Stop hook runs this in cloud sessions.
#   bash scripts/check.sh        html, anchors and workflow policy
#   bash scripts/check.sh html   only the HTML checker (CI's "html validity" job)
# Needs java and npm. The workflow policy needs conftest and is skipped without it; CI always
# runs it. External links are left to CI, because a cloud session can't reach every site:
# run scripts/check-links.sh yourself after changing one.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

mode="${1:-all}"
case "$mode" in
  all | html) ;;
  *)
    echo "usage: $0 [html]" >&2
    exit 2
    ;;
esac

# The Nu Html Checker (vnu), the engine behind validator.w3.org. The version pins the checker
# itself, so bump it here to pick up new HTML and CSS rules.
VNU_VERSION=26.11.14

failed=()
step() {
  local name="$1"
  shift
  echo "==> $name"
  "$@" || failed+=("$name")
}

# Fails on errors only: info notices are printed but pass.
html() {
  local dir="${RUNNER_TEMP:-${XDG_CACHE_HOME:-$HOME/.cache}}/vnu-$VNU_VERSION"
  local jar="$dir/node_modules/vnu-jar/build/dist/vnu.jar"
  [ -f "$jar" ] || npm install --no-save --silent --prefix "$dir" "vnu-jar@$VNU_VERSION" || return 1
  git ls-files -z --cached --others --exclude-standard '*.html' | xargs -0 java -jar "$jar"
}

# :latest on purpose, like CI: a rule added centrally reaches this repo on its next run.
workflow_policy() {
  if ! command -v conftest > /dev/null; then
    echo "SKIPPED: conftest isn't installed. CI's \"OPA policy\" job runs this."
    return 0
  fi
  rm -rf .conftest
  conftest pull --policy .conftest oci://ghcr.io/ayanich/policy-bundle:latest &&
    conftest test --policy .conftest/policy/workflow --namespace workflow .github/workflows/*.yml
}

step "html" html
if [ "$mode" = all ]; then
  step "anchors" ./scripts/check-links.sh --offline
  step "workflow policy" workflow_policy
fi

if [ ${#failed[@]} -gt 0 ]; then
  printf 'FAILED: %s\n' "${failed[@]}" >&2
  exit 1
fi
echo "All checks passed."
