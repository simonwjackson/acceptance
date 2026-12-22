# Acceptance, a theme for Denial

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
| `flake.nix` | Those two as data, no inputs | mountainous, the fork's UI sheet CI (`tools/ui-sheet/add-themes.sh`) |

Both keep the id `design-language`, the one `appearance.theme` has named since the theme was
built into the forks. The forks need their theme layer: recompithecus/denial
`local/theme-layer` and recompithecus/nutus `local/look-theme-layer`, or an integration build.

Check it against checkouts of both forks (scratch copies: it writes into them):

```sh
tools/check.sh ../denial ../nutus             # dart: analyze, format, test; rust: denial-look's tests
tools/denial-goldens.sh ../denial [--update]  # home, lock and notifications with the fork's scenes
```
