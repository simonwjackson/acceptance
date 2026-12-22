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
      lib.denialLookThemes = ./rust/contributed.rs;
    };
}
