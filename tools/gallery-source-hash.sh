#!/usr/bin/env bash
# gallery-source-hash.sh: one sha256 over the gallery's source, the theme it
# draws (dart/lib, dart/pubspec.yaml) and its web shim, its README aside:
# every file git would keep (tracked, or new and not ignored), by path and
# content. build-web.sh writes it into sheet/flutter/STAMP.json;
# check-gallery-stamp.sh compares.
set -euo pipefail
cd "$(dirname "$0")/.."
git ls-files --cached --others --exclude-standard -- gallery dart/lib dart/pubspec.yaml \
    ":(exclude)gallery/README.md" \
  | LC_ALL=C sort \
  | while IFS= read -r f; do [ -f "$f" ] && sha256sum -- "$f"; done \
  | sha256sum | cut -d' ' -f1
