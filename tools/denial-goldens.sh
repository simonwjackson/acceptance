#!/usr/bin/env bash
# denial-goldens.sh DENIAL [--update]: draws Acceptance's surface goldens
# with the scenes of a recompithecus/denial checkout (DENIAL, its
# integration or a branch carrying local/design-language-surfaces) and
# compares them with dart/denial_test/goldens/acceptance; --update redraws
# them and copies them back here. It runs the other tests in
# dart/denial_test (the lock's glyph clearance) the same way.
#
# It adds this package to DENIAL's plugins/denial_desktop as a path
# dev dependency and copies the test in: run it on a scratch checkout.
# Needs Denial's Flutter on PATH (as the fork's tests do).
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
denial=$(cd "${1:?usage: denial-goldens.sh DENIAL [--update]}" && pwd)
update=${2:-}
desktop=$denial/plugins/denial_desktop
test -f "$desktop/test/support/surface_scenes.dart" ||
  { echo "$denial has no surface scenes (local/design-language-surfaces)" >&2; exit 1; }

cp "$here"/dart/denial_test/acceptance_*_test.dart "$desktop/test/"
mkdir -p "$desktop/test/goldens/acceptance"
rm -f "$desktop/test/goldens/acceptance/"*.png
if [ -d "$here/dart/denial_test/goldens/acceptance" ]; then
  cp "$here/dart/denial_test/goldens/acceptance/"*.png "$desktop/test/goldens/acceptance/" 2>/dev/null || true
fi
# A path dev dependency on this package, beside the ones the pubspec has;
# the package's SDK pair resolves to the checkout's own packages.
if ! grep -q '^  acceptance:' "$desktop/pubspec.yaml"; then
  sed -i "s|^dev_dependencies:$|dev_dependencies:\n  acceptance:\n    path: $here/dart|" "$desktop/pubspec.yaml"
fi
cat >"$desktop/pubspec_overrides.yaml" <<EOF
dependency_overrides:
  denial_sdk:
    path: $denial/packages/denial_sdk
  denial_flutter_sdk:
    path: $denial/packages/denial_flutter_sdk
EOF

cd "$desktop"
flutter pub get >/dev/null
if [ "$update" = --update ]; then
  flutter test --update-goldens test/acceptance_surface_goldens_test.dart
  flutter test test/acceptance_lock_clearance_test.dart
  mkdir -p "$here/dart/denial_test/goldens/acceptance"
  rm -f "$here/dart/denial_test/goldens/acceptance/"*.png
  cp test/goldens/acceptance/*.png "$here/dart/denial_test/goldens/acceptance/"
  echo "copied $(ls test/goldens/acceptance | wc -l) goldens to dart/denial_test/goldens/acceptance"
else
  flutter test test/acceptance_surface_goldens_test.dart \
    test/acceptance_lock_clearance_test.dart
fi
