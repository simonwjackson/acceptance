#!/usr/bin/env bash
# check-chrome.sh [CSS...]: fails when page chrome sets a margin, padding or
# gap that is not a step of the chrome scale (--c-1 ... --c-7), 0 or auto.
# Default: sheet/assets/docs.css, the documentation pages' chrome. Custom
# property definitions (the scale itself) are skipped.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
files=("$@")
[ ${#files[@]} -gt 0 ] || files=("$here/sheet/assets/docs.css")
bad=0
for f in "${files[@]}"; do
  # One declaration per match: property: value (up to ; or }).
  while IFS= read -r hit; do
    line=${hit%%:*}; decl=${hit#*:}
    prop=${decl%%:*}; value=${decl#*:}
    rest=$(printf '%s' "$value" | sed -E \
      -e 's/var\(--c-[1-7]\)//g' -e 's/calc\(//g' -e 's/[()+*\/-]//g' \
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
