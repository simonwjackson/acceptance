# Gallery: Denial's own widgets on the web

The docs site's live components are the shell's real Flutter widgets,
compiled for the web, in this repository's theme (`dart/`, `acceptanceTokens`)
with Simon's asama settings (accent #D0BCFF, roundness 1.2, transparency
off). Pages: Reference › App menu (`app-menu.html`), Notification card
(`notification-card.html`) and Recents load strip
(`recents-load-strip.html`).
Nothing here copies a widget: components import `package:denial_desktop/src/...`
from a Denial checkout and pass their states in directly.

## Layout

| Path | What |
|---|---|
| `lib/main.dart` | Standalone (`web/index.html`): the whole gallery on one page. Embedded (multi-view, no implicit view): `EmbedApp` |
| `lib/embed/embed_app.dart` | One Flutter view per host element the page adds; the host names its component in `initialData` |
| `lib/gallery/themes.dart` | `acceptanceTheme(brightness)` from `acceptanceTokens` |
| `lib/gallery/stage.dart` | `GalleryStage`: every Playground (pattern B): the widget on a framed stage, values behind one folded "Adjust values" |
| `lib/gallery/tool_controls.dart` | Tool chrome for stages: compact sliders and checks, deliberately not Acceptance components (keys: arrows, Home/End after a click; Space/Enter; a focus ring only while keys are in use) |
| `lib/components/app_menu/` | `app-menu-stage`, `app-menu-states`: Denial's `HomeAppMenuLayer` on a stand-in home, driven like the fork's own test scene (`surface_scenes.dart`, `_hold`); `app_menu_fakes.dart` stands in for home's interactions and the services the rows reach |
| `lib/components/notification_card/` | `notification-stage`, `notification-banner-stage`, `notification-states`: Denial's `MobileNotificationHistory`, `MobileNotificationBannerView`, `MobileNotificationCard` and `MobileNotificationAppGroup`. The first two run on the shell's own notification controller; `notification_fakes.dart` stands in for deniald (it closes what is cleared, and what an action ran on), the shade and the icon lookup; `notification_notes.dart` holds the made-up messages; `phone_screen.dart` draws the phone's edges |
| `lib/components/recents_load_strip_stage.dart` | `stage-b`: the strip under a stand-in Recents card, values behind "Adjust values" |
| `lib/components/recents_load_strip_page.dart` | `states`: calm, busy, no GPU share, narrow |
| `lib/components/recents_load_strip_playground.dart`, `lib/gallery/knobs.dart` | The first playground (standalone page only) |
| `fonts/AdwaitaSans-Regular.ttf` | The theme's face |
| `web-shims/` | The web shims (below) |
| `build-web.sh` | Builds the bundle into `../sheet/flutter/` with `STAMP.json` |

## Build and publish

Every Sheet run (pages.yml: a push to main, the Denial fork's
`denial-sheet-published` dispatch, the daily schedule) builds the bundle
itself with `tools/gallery-ci.sh`, so a theme change or a new fork tag
reaches the site by itself. It needs no kit: the fork framework
(denialwm/flutter, public) at the revision `sheet/flutter/STAMP.json` names,
with upstream's web engine for that engine revision. It tries the newest
`integration/*` tag of recompithecus/denial, then the tag in the stamp. The
CI bundle carries CanvasKit, so the site serves it. About 80 s on a runner.

When neither tag builds, the site still publishes, with the committed bundle
(`sheet/flutter/`), and the run carries a warning for each failed tag and a
summary that says the site's gallery is stale. Nothing about the gallery
fails the run. `tools/check-gallery-stamp.sh` says whether the committed
bundle matches the checkout; it no longer gates anything.

The committed bundle is only that fallback. Refresh it on aka when the
warnings show (it takes CanvasKit from Flutter's CDN, to keep git small):

```sh
git clone --depth 1 --branch <newest integration tag> \
  https://github.com/recompithecus/denial.git ~/build/acceptance-gallery/denial
~/build/slot.sh gallery/build-web.sh ~/build/acceptance-gallery/denial   # ~/hnfi/kit by default
git add sheet/flutter && git commit
```

The stamp records the source hash, source commit, fork tag and commit,
framework and engine revisions and the shims' hash.

The bundle leaves out the SDK's wallpapers and cursors (the gallery draws
neither).

Embedding (`sheet/assets/gallery.js`, hosts from `sheet/lib/rules_gallery.dart`): `flutter.js` with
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
revision (95122026), and applies `web-shims/framework.patch`, because the fork
framework calls engine APIs the upstream web engine lacks:

| Shim (rendering/) | Phone | Web | Could affect |
|---|---|---|---|
| `image_filter_config.dart`, blur | `ImageFilter.blur` with downsampleScale and the backdrop alpha threshold | plain blur | every backdrop blur: panels, shade, notifications, sheets |
| `image_filter_config.dart`, glass | `ImageFilter.glass` (refraction, dispersion, tint, rim, light) | plain blur, same sigma | every glass surface |
| `layer.dart`, output-relative transform | `pushOutputRelativeTransform` | `pushOffset` at the fallback offset | widgets placed relative to the screen size |

The checkout is copied too (`packages/`, `plugins/`, `protocol/` into
`$GALLERY_WORK/denial`; the checkout itself is never changed), and the SDK
files dart2js cannot compile are replaced in the copy:

| Shim (`web-shims/sdk/`) | Replaces in `denial_flutter_sdk/lib/src/` | On the web | Could affect |
|---|---|---|---|
| `services/shell_worker.dart` (stub) | the worker isolate that reads NVML and devfreq through dart:ffi | no GPU readings | GPU load, telemetry |
| `services/non_blocking_fifo.dart` (stub) | the libc FIFO writer (dart:ffi) | a write throws, as for a missing FIFO | commands sent to daemons |
| `theme/shell_font_catalog.dart` (stub) | the Fontconfig font list (dart:ffi); `normalizeShellFontFamilies` kept verbatim | no system fonts listed | font pickers |
| `sdk.patch`, `widgets/window_backdrop_cache.dart` | `ImageFilter.glass`, `pushFrozenGlass` (fork engine) | no filter; children alone | frosted wallpaper under islands and panels |
| `sdk.patch`, `widgets/window_plane.dart` | `pushWindowSurface` (fork engine) | children alone | window planes, app windows |
| a sed rule in `build-web.sh`, every SDK and plugin file | 64-bit integer literals (0x7fff…ff, 0x7fff…fe) | 2^53 - 1, JavaScript's largest exact int | window texture ids, wire sequence numbers |

The guard: each stub's original has its sha256 in
`web-shims/sdk/ORIGINALS.sha256`, and `sdk.patch` applies with no fuzz.
`build-web.sh` fails when an original changed at all (stricter than its
public API: compare the API with the stub, update the stub, then the hash),
or when the patch no longer applies.

These stubs exist only because the SDK imports dart:ffi and the fork
engine's APIs unconditionally. Conditional imports in those files (a `_web`
or `_stub` variant chosen by `dart.library.ffi` / `dart.library.js_interop`)
would let any theme or tool render the shell's widgets on the web with no
shim at all: the theming-friendly change the fork could propose upstream
later, which would retire `web-shims/sdk/`.

A component that uses one of these looks different on this site than on the
phone. The Recents load strip uses none. The App menu's island is frosted
wallpaper on the phone; here, with no backdrop, `HomeFrost` draws its flat
panel colour (its own fallback). Also: upstream's `impellerc` and
`font-subset` do not run on NixOS (the kit's `impellerc` is linked in; icons
are not tree-shaken, so the full icon font ships), and text is drawn by
CanvasKit in the browser.
