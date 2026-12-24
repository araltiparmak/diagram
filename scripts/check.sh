#!/usr/bin/env bash
# Lint the scripts and draw every example of the skill. Fails when one does not draw, or when check.mjs finds a
# mistake in it. images/private-bucket.d2 stays out: D2 0.11 and newer draw it wider than 3:1.
# CI runs this. Needs d2, a browser and, for the AWS icons, network once.
set -euo pipefail
cd "$(dirname "$0")/.."

shellcheck scripts/*.sh skills/diagram/scripts/*.sh

out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
fail=0
while IFS= read -r src; do
  if report="$(skills/diagram/scripts/render.sh "$src" "$out" 2>&1)" && [[ "$(tail -1 <<<"$report")" == OK ]]; then
    echo "ok    $src"
  else
    echo "FAIL  $src"; printf '%s\n' "$report"; fail=1
  fi
done < <(git ls-files 'skills/diagram/examples/*.d2')
exit "$fail"
