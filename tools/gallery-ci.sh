#!/usr/bin/env bash
# gallery-ci.sh OUT: the site's live components (gallery/) for this checkout,
# into OUT. pages.yml runs it on every run, so a theme change or a new fork
# tag reaches the site by itself.
#
# It builds the bundle here: the fork framework (denialwm/flutter, public)
# at the revision the committed stamp names, with upstream's web engine for
# its engine revision, against the newest recompithecus/denial integration
# tag, then the tag the committed bundle was built from. When neither
# builds, OUT gets the committed bundle (sheet/flutter/) and the run says so
# in a warning and its summary. It never fails the run for the gallery:
# the rest of the site publishes either way.
set -uo pipefail
out=${1:?usage: gallery-ci.sh OUT}
mkdir -p "$(dirname "$out")"
out="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=${RUNNER_TEMP:-/tmp}/gallery
summary=${GITHUB_STEP_SUMMARY:-/dev/stderr}
stamp="$repo/sheet/flutter/STAMP.json"
field() { sed -n "s/.*\"$1\": *\"\([^\"]*\)\".*/\1/p" "$2"; }
mkdir -p "$tmp"

flutter_rev=$(field frameworkRevision "$stamp")
flutter_url=$(field frameworkRepository "$stamp")
flutter_version=$(sed -n 's/^  flutter: *\([0-9.]*\).*/\1/p' "$repo/gallery/pubspec.yaml")
known_tag=$(field forkTag "$stamp")

# The framework at its revision, tagged with the version the pubspecs ask
# for (the tool reads its version from git). Cached between runs.
fw="$tmp/flutter"
if [ "$(git -C "$fw" rev-parse HEAD 2>/dev/null)" != "$flutter_rev" ]; then
  rm -rf "$fw"
  git init -q "$fw"
  git -C "$fw" remote add origin "$flutter_url"
  git -C "$fw" fetch -q --depth 1 origin "$flutter_rev"
  git -C "$fw" checkout -q FETCH_HEAD
fi
git -C "$fw" tag -f "$flutter_version" >/dev/null

# The tag at the head of the fork's integration branch. A day can have
# several tags and their names end in a hash, so names alone do not say
# which is newest; they only decide when the branch has none.
newest=$(git ls-remote https://github.com/recompithecus/denial.git refs/heads/integration 'refs/tags/integration/*' \
  | awk '$2 == "refs/heads/integration" { head = $1; next }
         { sub(/\^\{\}$/, "", $2); sub(/^refs\/tags\//, "", $2); tag[$1] = $2; if ($2 > last) last = $2 }
         END { print (head in tag) ? tag[head] : last }')
built=''
log="$tmp/build.log"
: > "$log"
for tag in $(printf '%s\n' "$newest" "$known_tag" | awk 'NF && !seen[$0]++'); do
  echo "::group::Gallery against $tag"
  rm -rf "$out"
  rm -rf "$tmp/denial"
  if git clone -q --depth 1 --branch "$tag" https://github.com/recompithecus/denial.git "$tmp/denial" \
    && GALLERY_FLUTTER="$fw" GALLERY_WORK="$tmp/work" GALLERY_OUT="$out" GALLERY_CANVASKIT=1 \
      "$repo/gallery/build-web.sh" "$tmp/denial" 2>&1 | tee -a "$log"; then
    [ -f "$out/STAMP.json" ] && built=$tag
  fi
  echo "::endgroup::"
  [ -n "$built" ] && break
  echo "::warning title=Gallery::the gallery did not build against $tag"
done

if [ -n "$built" ]; then
  {
    echo "### Gallery"
    echo "Built in this run against \`$built\` (CanvasKit served by the site)."
    [ "$built" = "$newest" ] || echo "The newest fork tag, \`$newest\`, did not build; see the warnings."
  } >> "$summary"
  exit 0
fi

# Neither built: the committed bundle, said loudly.
rm -rf "$out"
cp -r "$repo/sheet/flutter" "$out"
fresh=yes
"$repo/tools/check-gallery-stamp.sh" >/dev/null 2>&1 || fresh=no
msg="the gallery did not build; the site carries the committed bundle (built $(field built "$stamp") against $known_tag)"
[ "$fresh" = no ] && msg="$msg, which is older than this checkout's theme and gallery source"
echo "::warning title=Gallery stale::$msg"
{
  echo "### Gallery: committed bundle"
  echo "> [!WARNING]"
  echo "> ${msg^}. Fix the build, or refresh the fallback on aka: \`gallery/build-web.sh <denial checkout>\`."
  echo
  echo '```'
  tail -30 "$log"
  echo '```'
} >> "$summary"
exit 0
