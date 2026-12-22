// Acceptance closes with words (direction 1 of the closing mock-up) and
// shows every app on the lock, with the Denial fork's scenes: no cross on
// the shade, the banner, the cards or the lock; twenty apps on the lock
// scroll to the last card upright and turned, and a swipe up on the clock
// still asks for the PIN. Run in a recompithecus/denial checkout by
// tools/denial-goldens.sh.
import 'package:acceptance/acceptance.dart';
import 'package:denial_desktop/src/widgets/notification_banner.dart';
import 'package:denial_desktop/src/widgets/shell_closing.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/surface_scenes.dart';

SurfaceScene _named(String name) => [
  ...surfaceScenes,
  ...notificationGroupScenes,
].firstWhere((scene) => scene.name == name);

Finder get _cards => find.byWidgetPredicate(
  (widget) =>
      widget is MobileNotificationCard || widget is MobileNotificationAppGroup,
);

bool _pinShown(WidgetTester tester) => find
    .byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_MobileLockPinStage',
    )
    .evaluate()
    .isNotEmpty;

Future<void> _swipeUp(WidgetTester tester, Offset from, double dy) async {
  final gesture = await tester.startGesture(from);
  for (var i = 0; i < 20; i++) {
    await gesture.moveBy(Offset(0, -dy / 20));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  for (final (side, size) in [
    ('upright', surfacePortrait),
    ('turned', surfaceLandscape),
  ]) {
    for (final scene in [
      _named('history-grouped'),
      _named('lock-grouped'),
      _named('cards'),
      bannerOfScene,
    ]) {
      testWidgets('$side ${scene.name}: words, no cross', (tester) async {
        await pumpSurface(tester, scene, size, acceptanceTokens);
        expect(find.byIcon(Icons.close_rounded), findsNothing);
        // The cards scene gives its cards nothing to clear them with.
        if (scene.name != 'cards') {
          expect(find.byType(ShellClosingWord), findsWidgets);
        }
        await settleSurface(tester);
      });
    }

    testWidgets('$side: twenty apps on the lock scroll to the last', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        lockOfScene('lock-twenty', surfaceApps(20)),
        size,
        acceptanceTokens,
      );
      final viewportFinder = find.ancestor(
        of: _cards.first,
        matching: find.byType(Scrollable),
      );
      final viewport = tester.getRect(viewportFinder);
      final list = tester.state<ScrollableState>(viewportFinder).position;
      for (var i = 0; i < 40 && list.pixels < list.maxScrollExtent; i++) {
        await _swipeUp(tester, viewport.center, 400);
        expect(_pinShown(tester), isFalse);
      }
      expect(list.pixels, list.maxScrollExtent);
      expect(find.text('Note from app 19', findRichText: true), findsOneWidget);

      // The clock's part of the screen still opens the PIN: above the list
      // upright, its left half turned.
      final clock = viewport.left > size.width / 4
          ? Offset(viewport.left / 2, size.height / 2)
          : Offset(size.width / 2, viewport.top - 44);
      await _swipeUp(tester, clock, 500);
      expect(_pinShown(tester), isTrue);
      await settleSurface(tester);
    });
  }
}
