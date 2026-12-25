#!/usr/bin/env bash
# denial-goldens.sh DENIAL [--update]: draws Acceptance's surface goldens
# with the scenes of a recompithecus/denial checkout (DENIAL, its
# integration or a branch carrying local/design-language-surfaces and
# local/top-bar-line) and compares them with the goldens here; --update
# redraws them and copies them back. It runs the other tests beside them (the
# lock's glyph clearance, its notifications' drag) the same way.
#   dart/denial_test          in plugins/denial_desktop
#   dart/denial_top_bar_test  in plugins/denial_top_bar
#
# It adds this package to those plugins as a path dev dependency and copies
# the tests in: run it on a scratch checkout.
# Needs Denial's Flutter on PATH (as the fork's tests do).
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
denial=$(cd "${1:?usage: denial-goldens.sh DENIAL [--update]}" && pwd)
update=${2:-}

# goldens TESTS PLUGIN SCENES GOLDEN_TEST
goldens() {
  local tests=$here/dart/$1 plugin=$denial/plugins/$2 scenes=$3 golden=$4 others
  test -f "$plugin/test/support/$scenes" ||
    { echo "$denial has no plugins/$2/test/support/$scenes" >&2; exit 1; }
  cp "$tests"/acceptance_*_test.dart "$plugin/test/"
  mkdir -p "$plugin/test/goldens/acceptance"
  rm -f "$plugin/test/goldens/acceptance/"*.png
  cp "$tests/goldens/acceptance/"*.png "$plugin/test/goldens/acceptance/" 2>/dev/null || true
  # A path dev dependency on this package, beside the ones the pubspec has;
  # the package's SDK pair resolves to the checkout's own packages.
  if ! grep -q '^  acceptance:' "$plugin/pubspec.yaml"; then
    sed -i "s|^dev_dependencies:$|dev_dependencies:\n  acceptance:\n    path: $here/dart|" "$plugin/pubspec.yaml"
  fi
  cat >"$plugin/pubspec_overrides.yaml" <<EOF
dependency_overrides:
  denial_sdk:
    path: $denial/packages/denial_sdk
  denial_flutter_sdk:
    path: $denial/packages/denial_flutter_sdk
EOF
  cd "$plugin"
  flutter pub get >/dev/null
  if [ "$update" != --update ]; then
    flutter test test/acceptance_*_test.dart
    return
  fi
  flutter test --update-goldens "test/$golden"
  others=$(ls test/acceptance_*_test.dart | grep -v "$golden" || true)
  # shellcheck disable=SC2086
  [ -z "$others" ] || flutter test $others
  mkdir -p "$tests/goldens/acceptance"
  rm -f "$tests/goldens/acceptance/"*.png
  cp test/goldens/acceptance/*.png "$tests/goldens/acceptance/"
  echo "copied $(ls test/goldens/acceptance | wc -l) goldens to dart/$1/goldens/acceptance"
}

goldens denial_test denial_desktop surface_scenes.dart acceptance_surface_goldens_test.dart
goldens denial_top_bar_test denial_top_bar bar_scene.dart acceptance_bar_goldens_test.dart
