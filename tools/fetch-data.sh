#!/usr/bin/env bash
# fetch-data.sh OUT [BASE]: the exports the page is built from, fetched from
# the Denial fork's UI sheet CI output (default BASE below). Renders, stills
# and fonts stay there; the page loads them from BASE.
set -euo pipefail
out=${1:?usage: fetch-data.sh OUT [BASE]}
base=${2:-https://recompithecus.github.io/denial/}
mkdir -p "$out/renders" "$out/stills"
for f in shell-tokens.json app-tokens.json provenance.json renders/index.json stills/index.json; do
  curl -fsSL --retry 3 "$base$f" -o "$out/$f"
done
echo "fetched $(ls "$out" | tr '\n' ' ') from $base"
