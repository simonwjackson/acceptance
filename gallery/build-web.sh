#!/usr/bin/env bash
# build-web.sh DENIAL [KIT]: builds the gallery for the web with Denial's
# Flutter fork and writes the docs site's bundle into ../sheet/flutter/,
# with STAMP.json. Run it on aka (GitHub runners cannot get the fork kit);
# commit sheet/flutter/ with the source it was built from.
#
# DENIAL: a checkout of recompithecus/denial at an integration tag.
# KIT: Denial's Flutter kit (default ~/hnfi/kit). It is copied, never
# changed: the copy drops the kit's host-only local engine, takes upstream's
# web engine for the same engine revision and carries web-shims/*.patch.
# The checkout is copied too (packages/, plugins/, protocol/), with web-shims/sdk/
# over the SDK files that need dart:ffi; it fails when one of those
# originals changed (README.md, "Where web differs from the phone").
set -euo pipefail
denial=$(cd "${1:?usage: build-web.sh DENIAL [KIT]}" && pwd)
kit=${2:-$HOME/hnfi/kit}
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$here/.." && pwd)
work=${GALLERY_WORK:-$HOME/scratch/acceptance-gallery}
out="$repo/sheet/flutter"
mkdir -p "$work/tmp"
export TMPDIR="$work/tmp" FLUTTER_SUPPRESS_ANALYTICS=true CI=true
export PUB_CACHE=${PUB_CACHE:-$HOME/work/denial-075/pub-cache}

tag=$(git -C "$denial" describe --tags --exact-match HEAD 2>/dev/null || echo none)
fork_commit=$(git -C "$denial" rev-parse HEAD)

# 1. The kit copy, with the web shim, rebuilt when the kit or shim changes.
shim_hash=$(cd "$here/web-shims" && find . -type f | LC_ALL=C sort | xargs cat | sha256sum | cut -d' ' -f1)
kit_shim=$(cat "$here"/web-shims/*.patch | sha256sum | cut -d' ' -f1)
kit_id="$(cat "$kit/flutter/bin/cache/flutter.version.json" | sha256sum | cut -d' ' -f1)-$kit_shim"
if [ "$(cat "$work/kit.id" 2>/dev/null)" != "$kit_id" ]; then
  rm -rf "$work/kit"
  cp -a "$kit/." "$work/kit/"
  for p in "$here"/web-shims/*.patch; do
    patch -d "$work/kit/flutter" -p1 --no-backup-if-mismatch < "$p"
  done
  echo "$kit_id" > "$work/kit.id"
fi
root="$work/kit/flutter"
fl() {
  "$root/bin/cache/dart-sdk/bin/dart" \
    --packages="$root/packages/flutter_tools/.dart_tool/package_config.json" \
    "$root/bin/cache/flutter_tools.snapshot" "$@"
}
unzip_bin=$(nix build --no-link --print-out-paths nixpkgs#unzip)/bin
export PATH="$unzip_bin:$PATH" FLUTTER_ROOT="$root"
fl precache --web >/dev/null
# Upstream's impellerc does not run on NixOS: the kit's own.
art="$root/bin/cache/artifacts/engine/linux-x64"
ln -sf "$work/kit/engine/out/denial_host_release/impellerc" "$art/impellerc"

# 2. The checkout's packages, copied, with the SDK's web shims over the
# files that need dart:ffi. Each shim stands for one original whose hash
# is in web-shims/sdk/ORIGINALS.sha256: a changed original stops the build.
sdk_src="$denial/packages/denial_flutter_sdk/lib/src"
if ! (cd "$sdk_src" && sha256sum --quiet -c "$here/web-shims/sdk/ORIGINALS.sha256"); then
  echo "build-web: FAIL, a file web-shims/sdk/ stands in for changed in $denial." >&2
  echo "Compare its public API with the shim, update the shim, then" >&2
  echo "  (cd $sdk_src && sha256sum <files>) > gallery/web-shims/sdk/ORIGINALS.sha256" >&2
  exit 1
fi
mkdir -p "$work/denial"
rsync -a --checksum --delete --exclude .dart_tool --exclude build \
  "$denial/packages" "$denial/plugins" "$denial/protocol" "$work/denial/"
(cd "$here/web-shims/sdk" && find . -name '*.dart' -exec cp {} "$work/denial/packages/denial_flutter_sdk/lib/src/{}" \;)
# And sdk.patch over the SDK files that call the fork engine's own APIs;
# no fuzz, so a changed original stops the build.
if ! patch -d "$work/denial" -p1 --batch --fuzz=0 --no-backup-if-mismatch -s \
  < "$here/web-shims/sdk/sdk.patch"; then
  echo "build-web: FAIL, web-shims/sdk/sdk.patch no longer applies to $denial." >&2
  exit 1
fi
# 64-bit integer literals JavaScript cannot hold exactly, in any SDK or
# plugin file: the largest exact ints instead (2^53 - 1, 2^53 - 2).
grep -rlE "0x7ffffffffffffff[ef]" --include='*.dart' \
  "$work/denial/packages/denial_flutter_sdk/lib" "$work/denial/plugins/denial_desktop/lib" \
  | xargs -r sed -i -e 's/0x7fffffffffffffff/0x1fffffffffffff/g' -e 's/0x7ffffffffffffffe/0x1ffffffffffffe/g'
copy="$work/denial"

# 3. The build, against the copy's packages.
cat > "$here/pubspec_overrides.yaml" <<EOF
dependency_overrides:
  denial_desktop:
    path: $copy/plugins/denial_desktop
  denial_flutter_sdk:
    path: $copy/packages/denial_flutter_sdk
  denial_sdk:
    path: $copy/packages/denial_sdk
EOF
cd "$here"
fl pub get >/dev/null
# font-subset does not run either: the full icon font ships.
fl build web --release --no-wasm-dry-run --no-tree-shake-icons

# 4. The bundle: no CanvasKit (Flutter's CDN serves it for this engine
# revision), and none of the SDK's assets the gallery never draws.
rm -rf "$out"
mkdir -p "$out"
cp -a build/web/. "$out/"
rm -rf "$out/canvaskit" "$out/index.html" "$out/flutter_bootstrap.js" \
  "$out/flutter_service_worker.js" "$out/manifest.json" "$out/icons" \
  "$out/favicon.png" "$out/flutter.js.map" \
  "$out/assets/packages/denial_flutter_sdk/assets/wallpapers" \
  "$out/assets/packages/denial_flutter_sdk/assets/cursors"
{
  echo 'if (!window._flutter) { window._flutter = {}; }'
  grep -o '_flutter.buildConfig = [^;]*;' build/web/flutter_bootstrap.js
} > "$out/build-config.js"
versions="$root/bin/cache/flutter.version.json"
v() { sed -n "s/.*\"$1\": *\"\([^\"]*\)\".*/\1/p" "$versions"; }
cat > "$out/STAMP.json" <<EOF
{
  "sourceHash": "$("$repo/tools/gallery-source-hash.sh")",
  "sourceCommit": "$(git -C "$repo" rev-parse HEAD)$([ -z "$(git -C "$repo" status --porcelain -- gallery dart)" ] || echo '+changes')",
  "forkTag": "$tag",
  "forkCommit": "$fork_commit",
  "frameworkRevision": "$(v frameworkRevision)",
  "frameworkRepository": "$(v repositoryUrl)",
  "engineRevision": "$(v engineRevision)",
  "dartSdkVersion": "$(v dartSdkVersion)",
  "webShim": "$shim_hash",
  "built": "$(date -u +%Y-%m-%dT%H:%M:%SZ) on $(hostname)"
}
EOF
echo "wrote $out ($(du -sh "$out" | cut -f1)), stamp:"
cat "$out/STAMP.json"
