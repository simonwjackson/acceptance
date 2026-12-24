{
  description = "Acceptance, Simon's design language, as a theme for Denial";

  # No inputs: the outputs are plain data, so a flake that takes this one
  # gains no lock entries but its own.
  outputs =
    { self }:
    let
      # dart/ without local build state or its tests: a change elsewhere
      # in this repository does not change its store path, so it does not
      # rebuild a shell that compiles it in.
      dart = builtins.path {
        name = "denial-plugin-acceptance";
        path = ./dart;
        filter =
          path: _:
          !(builtins.elem (baseNameOf path) [
            ".dart_tool"
            ".flutter-plugins"
            ".flutter-plugins-dependencies"
            "build"
            "pubspec.lock"
            "pubspec_overrides.yaml"
            "test"
          ]);
      };
    in
    {
      # The shell's theme: one Denial plugin, in the shape mountainous's
      # shell build (lib/nx809j/system/denial/shell.nix) takes in
      # localPlugins. `themes` are the ReferenceDesktop `themes:` entries;
      # provides matches dart/pubspec.yaml.
      lib.localPlugins.acceptance = {
        name = "acceptance";
        src = dart;
        provides = [
          {
            contract = "package:denial_flutter_sdk/themes.dart#ShellThemeContribution";
            count = 1;
          }
        ];
        themes = [ "AcceptanceTheme()" ];
      };

      # The apps' theme: denial-look's src/contributed.rs
      # (recompithecus/nutus), which a build copies over the fork's empty
      # one.
      # A path of its own: a change elsewhere here does not rebuild the apps.
      lib.denialLookThemes = builtins.path {
        name = "contributed.rs";
        path = ./rust/contributed.rs;
      };

      # The theme as data, for a Denial that reads theme packages: the folder
      # to install as share/denial/themes/design-language. The shell and the
      # apps take it before what is compiled in.
      lib.themePackages.design-language = builtins.path {
        name = "acceptance-theme-package";
        path = ./themes/design-language;
      };
    };
}
