// Acceptance's lock face keeps its glyph in the status row, clear of the
// date and every other line of text, upright and turned, in every clock
// style; the date sits two big steps down. Like the goldens, this runs in a
// recompithecus/denial checkout: tools/denial-goldens.sh copies it there.
import 'package:acceptance/acceptance.dart';
import 'package:denial_flutter_sdk/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'lock_glyph_clearance_test.dart' show textRects;
import 'support/surface_scenes.dart';

void main() {
  for (final style in LockClockStyle.values) {
    for (final (side, size) in [
      ('upright', surfacePortrait),
      ('turned', surfaceLandscape),
    ]) {
      testWidgets('the glyph clears every line, ${style.name}, $side', (
        tester,
      ) async {
        await pumpSurface(
          tester,
          lockNotesScene(style),
          size,
          acceptanceTokens,
        );
        final glyph = tester.getRect(find.byIcon(Icons.lock_rounded));
        expect(glyph.height, 22);
        final lines = textRects(tester);
        expect(lines, isNotEmpty);
        for (final (text, rect) in lines) {
          expect(
            glyph.overlaps(rect),
            isFalse,
            reason: 'the glyph $glyph overlaps "$text" at $rect',
          );
        }
        await settleSurface(tester);
      });
    }
  }

  testWidgets('the date sits 176 down, centred', (tester) async {
    await pumpSurface(
      tester,
      lockNotesScene(LockClockStyle.classic),
      surfacePortrait,
      acceptanceTokens,
    );
    final dates = [
      for (final (text, rect) in textRects(tester))
        if (text.contains('December')) rect,
    ];
    expect(dates, isNotEmpty);
    for (final date in dates) {
      expect(date.top, closeTo(176, 0.01));
      expect(date.center.dx, closeTo(surfacePortrait.width / 2, 0.5));
    }
    await settleSurface(tester);
  });
}
