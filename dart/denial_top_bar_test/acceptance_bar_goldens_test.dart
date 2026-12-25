// The desktop's top bar under Acceptance, with the Denial fork's own scenes
// (plugins/denial_top_bar/test/support/bar_scene.dart). Not a test of this
// package on its own: tools/denial-goldens.sh copies it, with goldens/, into
// a recompithecus/denial checkout and runs it there. The four states of the
// drawing Simon picked, on a monitor, on the tablet and on the phone's own
// screen, dark and light, at his roundness. Test font.
import 'package:acceptance/acceptance.dart';
import 'package:denial_flutter_sdk/panels.dart';
import 'package:denial_flutter_sdk/shell_color_scheme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/bar_scene.dart';

void main() {
  for (final (mode, colors) in [
    ('dark', ShellColorScheme.dark),
    ('light', ShellColorScheme.light),
  ]) {
    for (final (screen, width) in [
      ('monitor', 1920.0),
      ('tablet', 1280.0),
      ('phone', 540.0),
    ]) {
      for (final MapEntry(key: state, value: facts) in barStates.entries) {
        testWidgets('$state $screen $mode', (tester) async {
          await pumpBar(
            tester,
            Size(width, 300),
            facts: facts,
            tokens: acceptanceTokens,
            colors: colors,
            roundness: 1.2,
          );
          if (state == 'menu') {
            final more = find.byKey(const ValueKey('system-bar-more'));
            await tester.tap(
              more.evaluate().isNotEmpty
                  ? more
                  : find.byKey(const ValueKey('system-bar-media')),
            );
            await tester.pumpAndSettle();
          }
          await expectLater(
            find.byKey(barBoard),
            matchesGoldenFile(
              'goldens/acceptance/bar-$state-$screen-$mode.png',
            ),
          );
        });
      }
    }
  }

  // What plugins show as on, beside Do Not Disturb: words, then glyphs.
  for (final (screen, width) in [('monitor', 1920.0), ('phone', 540.0)]) {
    testWidgets('marks $screen', (tester) async {
      await pumpBar(
        tester,
        Size(width, 300),
        facts: barStates['on']!,
        tokens: acceptanceTokens,
        roundness: 1.2,
        marks: barMarks,
      );
      await expectLater(
        find.byKey(barBoard),
        matchesGoldenFile('goldens/acceptance/bar-marks-$screen.png'),
      );
    });
  }

  testWidgets('left edge', (tester) async {
    await pumpBar(
      tester,
      const Size(300, 800),
      facts: barStates['on']!,
      tokens: acceptanceTokens,
      side: PanelEdge.left,
      roundness: 1.2,
    );
    await expectLater(
      find.byKey(barBoard),
      matchesGoldenFile('goldens/acceptance/bar-left.png'),
    );
  });
}
