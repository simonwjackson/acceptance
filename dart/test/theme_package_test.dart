// The theme as a package (themes/design-language/theme.json) says what the
// compiled theme says: read by the shell's own loader, field by field. What
// only the package has is named here; anything else is a value that changed in
// one place and not in the other.
import 'dart:convert';
import 'dart:io';

import 'package:acceptance/acceptance.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:denial_flutter_sdk/themes.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fields the compiled theme leaves at Denial's, and why the package has them.
const _packageOnly = {
  'colors.': 'Denial\'s colours made opaque, in two tiers',
  'components.glyphs': 'glyphs without a plate',
  'components.keyboard': 'the flat keyboard',
  'elevation.': 'one shadow for all that floats',
  'motion.curves.': 'the curves of the restyle',
  'states.highlight': 'the same inset, written as a length for each input',
};

Map<String, String> _leaves(Object? json, [String path = '']) => json is Map
    ? {
        for (final MapEntry(:key, :value) in json.entries)
          ..._leaves(value, path.isEmpty ? '$key' : '$path.$key'),
      }
    : {path: jsonEncode(json)};

void main() {
  final file = jsonDecode(
    File('../themes/design-language/theme.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final unknown = <String>[];
  final package = ShellThemeFile.tokens(
    file['shell'],
    acceptanceTokens.id,
    unknown,
  );

  test('the package has every value of the compiled theme', () {
    final theirs = _leaves(ShellThemeFile.sectionOf(package, complete: true));
    final ours = _leaves(
      ShellThemeFile.sectionOf(acceptanceTokens, complete: true),
    );
    expect(unknown, isEmpty);
    expect([
      for (final path in {...ours.keys, ...theirs.keys})
        if (ours[path] != theirs[path] &&
            !_packageOnly.keys.any(path.startsWith))
          '$path: package ${theirs[path]}, compiled ${ours[path]}',
    ], isEmpty);
  });

  test('a shell from before topBar.style still finds its strip', () {
    // It knows only components.topBar, and draws Denial's cards without it.
    // A newer one reads topBar.style and lets the old name be.
    final shell = file['shell']! as Map<String, Object?>;
    expect((shell['components']! as Map)['topBar'], 'strip');
    expect(package.topBar.style, ShellTopBarStyle.line);
  });

  test('radii are written before the user\'s roundness, which scales them', () {
    expect(package.radii.notification, 21);
    for (final tokens in [package, acceptanceTokens]) {
      final theme = ShellThemeData(cornerRadiusScale: 1.2, tokens: tokens);
      expect(theme.notificationRadius, closeTo(25.2, 1e-9));
      for (final density in ShellDensity.values) {
        expect(
          theme.highlightInset(density),
          theme.space(density).unit / 4,
          reason: density.name,
        );
      }
    }
  });
}
