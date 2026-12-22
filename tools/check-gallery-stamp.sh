#!/usr/bin/env bash
# check-gallery-stamp.sh: fails when the committed web bundle
# (sheet/flutter/) was built from other gallery source than this checkout
# has, so a stale bundle never ships silently. Rebuild on aka:
# gallery/build-web.sh <denial checkout>, then commit sheet/flutter/.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
stamp="$here/sheet/flutter/STAMP.json"
[ -f "$stamp" ] || { echo "check-gallery-stamp: FAIL, no $stamp"; exit 1; }
want=$(sed -n 's/.*"sourceHash": *"\([0-9a-f]*\)".*/\1/p' "$stamp")
have=$("$here/tools/gallery-source-hash.sh")
if [ "$want" != "$have" ]; then
  echo "check-gallery-stamp: FAIL, bundle built from source $want, checkout has $have"
  echo "Rebuild on aka: gallery/build-web.sh <denial checkout at the fork tag>, commit sheet/flutter/."
  exit 1
fi
echo "check-gallery-stamp: ok ($have)"
