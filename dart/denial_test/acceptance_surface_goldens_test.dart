// Home, lock and notifications under Acceptance, with the Denial fork's own
// scenes (plugins/denial_desktop/test/support/surface_scenes.dart). Not a
// test of this package on its own: tools/denial-goldens.sh copies it, with
// goldens/, into a recompithecus/denial checkout and runs it there. Test
// font, so the goldens are the same on every host.
//
// To redraw after a deliberate change: tools/denial-goldens.sh DENIAL --update
import 'package:acceptance/acceptance.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/surface_scenes.dart';

void main() {
  for (final scene in surfaceScenes) {
    for (final (side, size) in [
      ('portrait', surfacePortrait),
      ('landscape', surfaceLandscape),
    ]) {
      final name = '${acceptanceTokens.id}-${scene.name}-$side';
      testWidgets(name, (tester) async {
        await pumpSurface(tester, scene, size, acceptanceTokens);
        await expectLater(
          find.byKey(surfaceBoard),
          matchesGoldenFile('goldens/acceptance/$name.png'),
        );
        await settleSurface(tester);
      });
    }
  }
}
