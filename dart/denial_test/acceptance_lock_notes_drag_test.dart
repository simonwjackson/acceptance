// Lock A's notifications under Acceptance, with the Denial fork's scenes:
// a drag on the list scrolls it while it has more to show that way, to its
// last card; a swipe on a list at its end, on a list that fits, or beside
// the list opens the PIN. Upright and turned, with a group and single
// cards. Run in a recompithecus/denial checkout by tools/denial-goldens.sh.
import 'package:acceptance/acceptance.dart';
import 'package:denial_desktop/src/widgets/notification_banner.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/surface_scenes.dart';

SurfaceScene get _grouped =>
    notificationGroupScenes.firstWhere((scene) => scene.name == 'lock-grouped');

/// Every card on the lock: a group or a single card.
Finder get _cards => find.byWidgetPredicate(
  (widget) =>
      widget is MobileNotificationAppGroup || widget is MobileNotificationCard,
);

Finder get _viewport =>
    find.ancestor(of: _cards.first, matching: find.byType(Scrollable));

ScrollPosition _list(WidgetTester tester) =>
    tester.state<ScrollableState>(_viewport).position;

bool _pinShown(WidgetTester tester) => find
    .byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == '_MobileLockPinStage',
    )
    .evaluate()
    .isNotEmpty;

/// A slow swipe up by [dy] from [from]: a drag, not a fling.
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

/// Upright, a smaller phone than asama: on asama three cards fit upright.
const _smallUpright = Size(412, 839);

void main() {
  for (final (side, size, beside) in [
    ('upright', _smallUpright, const Offset(206, 100)),
    ('turned', surfaceLandscape, const Offset(300, 270)),
  ]) {
    testWidgets('$side: a group and two cards scroll to the last card', (
      tester,
    ) async {
      await pumpSurface(tester, _grouped, size, acceptanceTokens);
      expect(find.byType(MobileNotificationAppGroup), findsOneWidget);
      final list = _list(tester);
      expect(list.maxScrollExtent, greaterThan(0), reason: 'overflows');
      final viewport = tester.getRect(_viewport);
      expect(tester.getRect(_cards.last).bottom, greaterThan(viewport.bottom));

      // Started on the group, the drag scrolls the list, not the face.
      await _swipeUp(tester, tester.getCenter(_cards.first), 500);
      expect(_pinShown(tester), isFalse);
      expect(list.pixels, list.maxScrollExtent);
      expect(
        tester.getRect(_cards.last).bottom,
        lessThanOrEqualTo(viewport.bottom + 0.5),
        reason: 'the last card is in view',
      );

      // Back down, then at the top a swipe beside the list opens the PIN.
      final gesture = await tester.startGesture(tester.getCenter(_cards.last));
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      expect(list.pixels, list.minScrollExtent);
      expect(_pinShown(tester), isFalse);

      await _swipeUp(tester, beside, 500);
      expect(_pinShown(tester), isTrue);
      await settleSurface(tester);
    });

    testWidgets('$side: at its end, a swipe on the list opens the PIN', (
      tester,
    ) async {
      await pumpSurface(tester, _grouped, size, acceptanceTokens);
      final list = _list(tester);
      await _swipeUp(tester, tester.getCenter(_cards.first), 900);
      expect(list.pixels, list.maxScrollExtent);
      expect(_pinShown(tester), isFalse);
      await _swipeUp(tester, tester.getCenter(_cards.last), 500);
      expect(_pinShown(tester), isTrue);
      await settleSurface(tester);
    });

    testWidgets('$side: one card that fits opens the PIN from the card', (
      tester,
    ) async {
      await pumpSurface(tester, lockChatScene(1), size, acceptanceTokens);
      expect(_list(tester).maxScrollExtent, 0);
      await _swipeUp(tester, tester.getCenter(_cards.first), 500);
      expect(_pinShown(tester), isTrue);
      await settleSurface(tester);
    });
  }
}
