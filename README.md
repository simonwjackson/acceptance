# Acceptance

Denial in cool greys, with lavender only where something is on.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/hero-dark.png">
  <img alt="Three Settings screens in Acceptance on a phone: the Settings list, Wallpaper and style, and Sound and vibration" src="docs/readme/hero-light.png">
</picture>
</p>

Acceptance is my theme for [Denial](https://github.com/denialwm/denial), the Wayland
compositor, on the phone and on the desk. Quiet surfaces, two weights, one unit. It's named for
the stage after denial.

## Lavender means on

The accent colour marks switches that are on, Shift, Undo and the focused window's border.
Sliders, selected tabs and everything else stay grey, so a look down a list shows which
settings are on.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/readme/accent-dark.png">
  <img alt="Two Settings groups: the Accent colour row lists where lavender goes; Vibration and Keyboard vibration are on in lavender, Touch sounds is off in grey, and the Vibration strength slider is grey" src="docs/readme/accent-light.png">
</picture>
</p>

<sub>Every picture on this page is a render of the theme's own code, made by CI. Nothing is mocked up.</sub>

<!-- DRAFT: the sections below are the old README, kept until the showcase is finished. -->

## Working on the theme

This repository is the theme. The [recompithecus/denial](https://github.com/recompithecus/denial)
and [recompithecus/nutus](https://github.com/recompithecus/nutus) forks keep only the theming
capability meant for upstream (theme layer, token fields, exporters).

The sheet: <https://simonwjackson.github.io/acceptance/> (token reference: `tokens.html`).

### Build the sheet

```sh
tools/fetch-data.sh in                       # the exports, from the fork's CI output
dart sheet/generate.dart in site https://recompithecus.github.io/denial/
```

The page bakes the exports into its cards at build time and loads renders, stills, fonts and
the token reference's JSON from the fork's CI output. `.github/workflows/pages.yml` rebuilds it
on every push and daily.

### The theme's code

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
