#!/usr/bin/env bash
# check-chrome.sh [CSS...]: fails when page chrome sets a margin, padding or
# gap that is not a step of the chrome scale (--c-0 ... --c-7, --c-4h), 0
# or auto. Default: every style sheet the pages load except samples.css,
# whose drawings show the design's own values. Custom property definitions
# (the scale itself) are skipped.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
files=("$@")
if [ ${#files[@]} -eq 0 ]; then
  for f in "$here"/sheet/assets/*.css; do
    [ "$(basename "$f")" = samples.css ] || files+=("$f")
  done
fi
bad=0
for f in "${files[@]}"; do
  # One declaration per match: property: value (up to ; or }).
  while IFS= read -r hit; do
    line=${hit%%:*}; decl=${hit#*:}
    prop=${decl%%:*}; value=${decl#*:}
    rest=$(printf '%s' "$value" | sed -E \
      -e 's/var\(--c-([0-7]|4h)\)//g' -e 's/calc\(//g' -e 's/[()+*\/-]//g' \
      -e 's/\b0px\b//g' -e 's/\b0\b//g' -e 's/\bauto\b//g' -e 's/!important//g' -e 's/[[:space:];}]//g')
    if [ -n "$rest" ]; then
      echo "$f:$line: $prop:$value  (not on the chrome scale: $rest)"
      bad=1
    fi
  done < <(grep -noE '(^|[;{[:space:]])(margin|padding|gap|row-gap|column-gap)(-[a-z-]+)?:[^;}]*' "$f" \
             | sed -E 's/^([0-9]+):[;{[:space:]]*/\1:/')
done
if [ $bad -ne 0 ]; then echo "check-chrome: FAIL"; exit 1; fi
echo "check-chrome: ok (${files[*]##*/})"
