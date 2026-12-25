# Working on Acceptance

This repository is the theme. The [recompithecus/denial](https://github.com/recompithecus/denial)
and [recompithecus/nutus](https://github.com/recompithecus/nutus) forks keep only the theming
capability meant for upstream (theme layer, token fields, exporters).

The sheet: <https://simonwjackson.github.io/acceptance/> (token reference: `tokens.html`).

## Build the sheet

```sh
tools/fetch-data.sh in                       # the exports, from the fork's CI output
dart sheet/generate.dart in site https://recompithecus.github.io/denial/
```

The page bakes the exports into its cards at build time and loads renders, stills, fonts and
the token reference's JSON from the fork's CI output. `.github/workflows/pages.yml` rebuilds it
on every push and daily.

## The theme's code

| Folder | What | Compiled into |
|---|---|---|
| `dart/` | The shell's theme: a Denial plugin package, `AcceptanceTheme` provides `ShellThemeContribution` | the shell, as a plugin (mountainous `lib.localPlugins.acceptance`) |
| `rust/contributed.rs` | The apps' theme: palettes, sizes, timing and the accent colours Settings offers | denial-look, copied over its empty `src/contributed.rs` (`lib.denialLookThemes`) |
| `themes/design-language/` | The whole theme as a package: `theme.json` for the shell and the apps, and the icons (`ICONS-SOURCES.md`) | nothing: installed as `share/denial/themes/design-language` (`lib.themePackages.design-language`) |
| `flake.nix` | Those as data, no inputs | mountainous, the fork's UI sheet CI (`tools/ui-sheet/add-themes.sh`) |

Both keep the id `design-language`, the one `appearance.theme` has named since the theme was
built into the forks. The forks need their theme layer: recompithecus/denial
`local/theme-layer` with `local/top-bar-line` and recompithecus/nutus `local/look-theme-layer` with `local/file-chooser`
(the disc under a mark over a picture, `picture_mark`), or an integration build.

Check it against checkouts of both forks (scratch copies: it writes into them):

```sh
tools/check.sh ../denial ../nutus             # dart: analyze, format, test; rust: denial-look's tests
tools/denial-goldens.sh ../denial [--update]  # home, lock, notifications and the top bar with the fork's scenes
```

### The README's pictures

`tools/readme-images.sh docs/readme` remakes `docs/readme/*.png` from the newest stills and
renders the fork's UI sheet publishes, and from the guide built from `sheet/`. Every tool comes
from one pinned nixpkgs, so the same inputs give the same bytes. `docs/readme/manifest.tsv`
names each picture's sources, modes and crops; when a source changes size, the run stops and
names the crop to update.

`.github/workflows/readme-images.yml` runs it when the fork's `ui-sheet.yml` sends
`denial-sheet-published`, hourly as a check, on changes to the guide or the tool, and by hand,
and commits only when a picture changed. The same dispatch rebuilds Pages (`pages.yml`).
