# Gallery: Denial's own widgets on the web

The docs site's live components are the shell's real Flutter widgets,
compiled for the web, in this repository's theme (`dart/`, `acceptanceTokens`)
with Simon's asama settings (accent #D0BCFF, roundness 1.2, transparency
off). First entry: Reference › Recents load strip (`recents-load-strip.html`).
Nothing here copies a widget: components import `package:denial_desktop/src/...`
from a Denial checkout and pass their states in directly.

## Layout

| Path | What |
|---|---|
| `lib/main.dart` | Standalone (`web/index.html`): the whole gallery on one page. Embedded (multi-view, no implicit view): `EmbedApp` |
| `lib/embed/embed_app.dart` | One Flutter view per host element the page adds; the host names its component in `initialData` |
| `lib/gallery/themes.dart` | `acceptanceTheme(brightness)` from `acceptanceTokens` |
| `lib/gallery/tool_controls.dart` | Tool chrome for stages: compact sliders and checks, deliberately not Acceptance components (keys: arrows, Home/End after a click; Space/Enter) |
| `lib/components/recents_load_strip_stage.dart` | `stage-b`: the strip under a stand-in Recents card, values behind "Adjust values" |
| `lib/components/recents_load_strip_page.dart` | `states`: calm, busy, no GPU share, narrow |
| `lib/components/recents_load_strip_playground.dart`, `lib/gallery/knobs.dart` | The first playground (standalone page only) |
| `fonts/AdwaitaSans-Regular.ttf` | The theme's face |
| `web-shim/framework.patch` | The web shim (below) |
| `build-web.sh` | Builds the bundle into `../sheet/flutter/` with `STAMP.json` |

## Build and publish

GitHub runners cannot get Denial's Flutter fork kit, so the bundle is built
on aka and committed:

```sh
git clone --depth 1 --branch integration/2026-12-21-890efe4587cb \
  https://github.com/recompithecus/denial.git ~/scratch/denial-gallery
gallery/build-web.sh ~/scratch/denial-gallery     # on aka; ~/hnfi/kit by default
git add gallery sheet/flutter && git commit
```

`sheet/flutter/STAMP.json` records the source hash, source commit, fork tag
and commit, framework and engine revisions and the shim's hash. CI
(`tools/check-gallery-stamp.sh` in pages.yml) fails when gallery/, dart/lib
or dart/pubspec.yaml changed after the stamp; pages.yml copies
`sheet/flutter` to the site's `flutter/`. Built against the fork tag
**integration/2026-12-21-890efe4587cb** (see the stamp for the current one).

The bundle leaves out CanvasKit (Flutter's CDN serves it for the engine
revision) and the SDK's wallpapers and cursors (the gallery draws neither).

Embedding (`sheet/assets/recents-load-strip.js`): `flutter.js` with
`multiViewEnabled`; `app.addView({hostElement, initialData: {component},
viewConstraints: {maxHeight: Infinity}})`, so each view is its content's
height. Appearance: Flutter reads `window.acceptanceAppearance` at start
and installs `window.acceptanceSetAppearance`, which the page calls when
sheet.js changes `<html data-appearance>`.

## Where web differs from the phone

Denial's kit runs the fork framework (denialwm/flutter 166b273c, Dart
3.14.3) on a host-only local engine with no web build. `build-web.sh` copies
the kit (the shared one is never changed), calls the tool without
`--local-engine`, so the web engine comes from upstream for the same engine
revision (95122026), and applies `web-shim/framework.patch`, because the fork
framework calls engine APIs the upstream web engine lacks:

| Shim (rendering/) | Phone | Web | Could affect |
|---|---|---|---|
| `image_filter_config.dart`, blur | `ImageFilter.blur` with downsampleScale and the backdrop alpha threshold | plain blur | every backdrop blur: panels, shade, notifications, sheets |
| `image_filter_config.dart`, glass | `ImageFilter.glass` (refraction, dispersion, tint, rim, light) | plain blur, same sigma | every glass surface |
| `layer.dart`, output-relative transform | `pushOutputRelativeTransform` | `pushOffset` at the fallback offset | widgets placed relative to the screen size |

A component that uses one of these looks different on this site than on the
phone; the Recents load strip uses none. Also: upstream's `impellerc` and
`font-subset` do not run on NixOS (the kit's `impellerc` is linked in; icons
are not tree-shaken, so the full icon font ships), and text is drawn by
CanvasKit in the browser.
