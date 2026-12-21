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
