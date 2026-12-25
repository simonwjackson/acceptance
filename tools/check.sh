#!/usr/bin/env bash
# check.sh DENIAL NUTUS: checks the theme against checkouts of the forks it
# is compiled into (recompithecus/denial and recompithecus/nutus, their
# integration branches or later).
#   dart/  analyze, format and test, with Denial's SDK packages from DENIAL
#          (pubspec_overrides.yaml, git-ignored)
#   rust/  copied into NUTUS's denial-look slot, then denial-look's tests,
#          which run the theme's own: run it on a scratch checkout
# Needs Denial's Flutter on PATH, cargo, and a denialwm/gpui checkout beside
# NUTUS (named gpui), as denial-apps' Settings workspace expects.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
denial=$(cd "${1:?usage: check.sh DENIAL NUTUS}" && pwd)
nutus=$(cd "${2:?usage: check.sh DENIAL NUTUS}" && pwd)

echo "== dart (denial $(git -C "$denial" rev-parse --short HEAD 2>/dev/null || echo tree))"
cd "$here/dart"
cat >pubspec_overrides.yaml <<EOF
dependency_overrides:
  denial_sdk:
    path: $denial/packages/denial_sdk
  denial_flutter_sdk:
    path: $denial/packages/denial_flutter_sdk
EOF
flutter pub get >/dev/null
flutter analyze
dart format --set-exit-if-changed --output=none lib test denial_test denial_top_bar_test
flutter test

echo "== rust (nutus $(git -C "$nutus" rev-parse --short HEAD 2>/dev/null || echo tree))"
slot=$nutus/libraries/denial-look/src/contributed.rs
test -f "$slot" || { echo "$nutus's denial-look has no contributed.rs slot" >&2; exit 1; }
cp "$here/rust/contributed.rs" "$slot"
rustfmt --edition 2024 --check "$slot"
# Settings' workspace, which holds denial-look; it finds gpui beside NUTUS.
cargo test --manifest-path "$nutus/apps/settings/Cargo.toml" -p denial-look --lib
