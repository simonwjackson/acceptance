#!/usr/bin/env nix
#! nix shell --quiet github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#bash github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#coreutils github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#gawk github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#curl github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#imagemagick github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#oxipng github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#chromium github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#dart github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#python3 github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6#jq --command bash
# readme-images.sh OUT [BASE]: the README's pictures, made from the newest stills and renders
# the Denial fork's UI sheet publishes (BASE), and from this repository's guide (sheet/).
# docs/readme/manifest.tsv names every source, mode and crop; the layout is below.
# Every tool comes from one pinned nixpkgs, so the same inputs give the same bytes.
set -euo pipefail
out=${1:?usage: readme-images.sh OUT [BASE]}
base=${2:-https://recompithecus.github.io/denial/}
repo=$(cd "$(dirname "$0")/.." && pwd)
manifest=$repo/docs/readme/manifest.tsv
work=$(mktemp -d); trap 'kill "${server:-0}" 2>/dev/null || true; rm -rf "$work"' EXIT
mkdir -p "$out" "$work/src" "$work/l"
export MAGICK_THREAD_LIMIT=1   # one thread: no scheduling in the pixels

# Colours of the stage behind the pictures: the guide's page and hairline tokens.
stage_dark='#0f1115'; hair_dark='#938f993d'; stage_light='#ebebf2'; hair_light='#68687352'
ground_dark='#14171d'; ground_light='#f5f5f9'
stage() { [ "$1" = dark ] && echo "$stage_dark" || echo "$stage_light"; }
hair() { [ "$1" = dark ] && echo "$hair_dark" || echo "$hair_light"; }
ground() { [ "$1" = dark ] && echo "$ground_dark" || echo "$ground_light"; }
png() { local o=${*: -1}; magick "${@:1:$#-1}" -define png:exclude-chunks=date,time,tEXt,zTXt,iTXt "$o"; }

# Manifest field: field IMAGE PIECE COLUMN (columns: 3 source, 4 modes, 5 size, 6 crop).
field() {
  awk -F'\t' -v i="$1" -v p="$2" -v c="$3" '!/^#/ && $1==i && $2==p { print $c; found=1 } END { exit !found }' "$manifest" \
    || { echo "manifest has no $1 $2" >&2; exit 1; }
}

# The guide, built here as Pages builds it, and served to a headless Chromium.
guide_shots() {
  "$repo/tools/fetch-data.sh" "$work/in" "$base" </dev/null >&2
  (cd "$repo" && dart sheet/generate.dart "$work/in" "$work/site" "$base" </dev/null >&2)
  local port=8765
  python3 -m http.server "$port" --bind 127.0.0.1 --directory "$work/site" >/dev/null 2>&1 & server=$!
  for _ in $(seq 50); do curl -fs "http://127.0.0.1:$port/" >/dev/null && break; sleep 0.2; done
  local page=${1#page:} m
  for m in light dark; do
    chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars --no-first-run \
      --user-data-dir="$work/chrome-$m" --lang=en-US --force-device-scale-factor=2 --window-size=1280,800 \
      --virtual-time-budget=15000 --screenshot="$work/src/page-$m.png" \
      "http://127.0.0.1:$port/$page#appearance=$m" </dev/null >/dev/null 2>&1
  done
}

# Fetch every source in the manifest and check its size.
fetch_sources() {
  local img piece src modes size crop m f got
  while IFS=$'\t' read -r -u 3 img piece src modes size crop; do
    case $img in '#'*|'') continue ;; esac
    for m in $modes; do
      f="$work/src/$(source_file "$src" "$m")"
      if [[ $src == page:* ]]; then [ -f "$f" ] || guide_shots "$src"
      elif [ ! -f "$f" ]; then curl -fsSL --retry 3 "$base$src--$m.png" -o "$f"; fi
      got=$(magick identify -format '%wx%h' "$f")
      [ "$got" = "$size" ] || { echo "$src ($m) is $got, the manifest expects $size: update its crop" >&2; exit 1; }
    done
  done 3<"$manifest"
}
source_file() { if [[ $1 == page:* ]]; then echo "page-$2.png"; else echo "${1//\//_}--$2.png"; fi; }

# piece IMAGE PIECE MODE OUT [RESIZE]: the cropped source, optionally resized.
piece() {
  local src crop; src=$(field "$1" "$2" 3); crop=$(field "$1" "$2" 6)
  local args=("$work/src/$(source_file "$src" "$3")")
  [ "$crop" = - ] || args+=(-crop "$crop" +repage)
  [ -z "${5:-}" ] || args+=(-resize "$5")
  png "${args[@]}" "$4"
}

# round IN OUT RADIUS [top]: rounded corners (top only: the bottom edge stays square).
round() {
  local w h; read -r w h < <(magick identify -format '%w %h\n' "$1")
  local hh=$h; [ -z "${4:-}" ] || hh=$((h + $3))
  png "$1" \( -size "${w}x${h}" xc:none -fill white -draw "roundrectangle 0,0,$((w-1)),$((hh-1)),$3,$3" \) \
    -alpha set -compose DstIn -composite "$2"
}
# outline IN OUT RADIUS COLOUR [top]: a hairline along the rounded edge.
outline() {
  local w h; read -r w h < <(magick identify -format '%w %h\n' "$1")
  local hh=$h; [ -z "${5:-}" ] || hh=$((h + $3))
  png "$1" \( -size "${w}x${h}" xc:none -fill none -stroke "$4" -strokewidth 3 \
    -draw "roundrectangle 1,1,$((w-2)),$((hh-2)),$3,$3" \) -compose Over -composite "$2"
}
# split LEFT RIGHT OUT XTOP XBOTTOM: LEFT left of a slanted seam, RIGHT on the other side.
split() {
  local w h; read -r w h < <(magick identify -format '%w %h\n' "$1")
  png "$2" \( "$1" \( -size "${w}x${h}" xc:black -fill white -draw "polygon 0,0 $4,0 $5,$h 0,$h" \) \
    -alpha off -compose CopyOpacity -composite \) -compose Over -composite "$3"
}

# Hero: three phone screens rising from the bottom edge, light left of the seam, dark right.
hero() {
  local W=1800 H=966 sw=520 gap=60 r=56 m i p
  local tops=(88 48 78) pieces=(left middle right)
  local x0=$(( (W - 3*sw - 2*gap) / 2 ))
  for m in light dark; do
    local args=()
    for i in 0 1 2; do
      p=$work/l/hero-$m-$i.png
      piece hero-split.png "${pieces[$i]}" "$m" "$p" "${sw}x"
      png "$p" -crop "${sw}x$(( H - tops[i] ))+0+0" +repage "$p"
      round "$p" "$p" $r top; outline "$p" "$p" $r "$(hair $m)" top
      args+=("$p" -geometry "+$(( x0 + i*(sw+gap) ))+${tops[$i]}" -composite)
    done
    png -size "${W}x${H}" "xc:$(stage $m)" "${args[@]}" "$work/l/hero-$m.png"
  done
  split "$work/l/hero-light.png" "$work/l/hero-dark.png" "$work/l/hero.png" 1010 790
  round "$work/l/hero.png" "$out/hero-split.png" 40
}

# Accent: two Settings groups in dark, side by side.
accent() {
  local W=1800 pad=64 gap=48 tw=812 r=52 i
  piece accent.png left dark "$work/l/a0.png" "${tw}x"
  piece accent.png right dark "$work/l/a1.png" "${tw}x"
  local h0 h1; h0=$(magick identify -format '%h' "$work/l/a0.png"); h1=$(magick identify -format '%h' "$work/l/a1.png")
  for i in 0 1; do round "$work/l/a$i.png" "$work/l/a$i.png" $r; outline "$work/l/a$i.png" "$work/l/a$i.png" $r "$hair_dark"; done
  png -size "${W}x$(( (h0 > h1 ? h0 : h1) + 2*pad ))" "xc:$stage_dark" \
    "$work/l/a0.png" -geometry "+$pad+$pad" -composite \
    "$work/l/a1.png" -geometry "+$(( pad + tw + gap ))+$pad" -composite "$work/l/accent.png"
  round "$work/l/accent.png" "$out/accent.png" 40
}

# Desk: the Settings window in light behind the same window in dark; clear around them.
desk() {
  local w=1060 r=28 p m
  for p in back front; do
    m=$(field desk-pair.png $p 4)
    piece desk-pair.png $p "$m" "$work/l/desk-$p.png" "${w}x"
    round "$work/l/desk-$p.png" "$work/l/desk-$p.png" $r
    outline "$work/l/desk-$p.png" "$work/l/desk-$p.png" $r "$(hair "$m")"
  done
  local h; h=$(magick identify -format '%h' "$work/l/desk-front.png")
  png -size "1800x$(( h + 170 ))" xc:none \
    "$work/l/desk-back.png" -geometry +0+0 -composite \
    "$work/l/desk-front.png" -geometry "+$(( 1800 - w ))+170" -composite "$out/desk-pair.png"
}

# Shell pieces at their own size, on their own ground: a dark band above a light one.
shell() {
  local m
  for m in dark light; do
    for p in notification tiles undo menu; do piece shell-pair.png $p $m "$work/l/s-$p-$m.png"; done
    png -size 880x600 "xc:$(ground $m)" \
      "$work/l/s-notification-$m.png" -geometry +40+20 -composite \
      "$work/l/s-tiles-$m.png" -geometry +40+220 -composite \
      "$work/l/s-undo-$m.png" -geometry +160+440 -composite \
      "$work/l/s-menu-$m.png" -geometry +440+20 -composite "$work/l/band-$m.png"
  done
  png "$work/l/band-dark.png" "$work/l/band-light.png" -append "$work/l/shell.png"
  round "$work/l/shell.png" "$out/shell-pair.png" 28
}

# Guide: the Colour page, light left of the seam and dark right, like the hero.
guide() {
  local m
  for m in light dark; do piece guide-split.png page $m "$work/l/g-$m.png" 1800x; done
  split "$work/l/g-light.png" "$work/l/g-dark.png" "$work/l/g.png" 1010 790
  round "$work/l/g.png" "$work/l/g.png" 28
  outline "$work/l/g.png" "$out/guide-split.png" 28 '#8888904d'
}

fetch_sources
hero; accent; desk; shell; guide
oxipng -q -o 4 --strip safe "$out"/hero-split.png "$out"/accent.png "$out"/desk-pair.png \
  "$out"/shell-pair.png "$out"/guide-split.png
# The last line names the source: the fork commits the stills and renders came from.
curl -fsSL --retry 3 "${base}provenance.json" </dev/null \
  | jq -r '[.denial, .nutus] | map("\(.repo) \(.tag // .branch) \(.short)") | "source: " + join(", ")'
