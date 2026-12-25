import 'dart:math' as math;

import 'package:denial_desktop/src/widgets/notification_banner.dart';
import 'package:denial_desktop/src/widgets/shade/shade_reference_geometry.dart';
import 'package:denial_flutter_sdk/models.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:denial_flutter_sdk/state.dart';
import 'package:flutter/widgets.dart';

import 'notification_fakes.dart';
import 'notification_notes.dart';
import 'phone_screen.dart';

/// The cards' fixed states side by side, for reading: nothing on them does
/// anything. In a list they take the shade's units, as on the phone.
class NotificationStates extends StatelessWidget {
  const NotificationStates({super.key});

  @override
  Widget build(BuildContext context) {
    final limit = ShellTheme.of(context).tokens.notifications.groupRows;
    final states = <({String name, String note, Widget card})>[
      (
        name: 'With actions',
        note: 'The app’s words first, then Clear, one step quieter',
        card: _InShade(child: _single(galleryParcel())),
      ),
      (
        name: 'Without actions',
        note: 'Clear alone, on a line of its own',
        card: _InShade(child: _single(galleryBackup())),
      ),
      (
        name: 'Group',
        note: 'The newest three; one line counts the rest',
        card: _InShade(child: _group(galleryMessages(count: 4), limit)),
      ),
      (
        name: 'Group, opened',
        note: 'Every message; a tap on the head folds it',
        card: _InShade(child: _group(galleryMessages(count: 4), null)),
      ),
      (
        name: 'Long words',
        note: 'One line of title, three of body, then an ellipsis',
        card: _InShade(child: _single(galleryParcel(long: true))),
      ),
      (
        name: 'Banner',
        note: 'Over an app: the panel’s fill and a hairline; Hide, not Clear',
        card: MobileNotificationCard(
          notification: galleryBanner(),
          floating: true,
          onHide: () {},
          onDefaultAction: () {},
          onAction: (_) {},
        ),
      ),
    ];
    final space = ShellTheme.of(context).space(ShellDensity.touch);
    return notificationScope(
      child: LayoutBuilder(
        builder: (context, c) {
          final width = c.maxWidth < 2 * 340 + space.l
              ? c.maxWidth
              : math.min(496.0, (c.maxWidth - space.l) / 2);
          return Wrap(
            spacing: space.l,
            runSpacing: space.xl,
            children: [
              for (final s in states)
                SizedBox(
                  width: width,
                  child: _Specimen(name: s.name, note: s.note, card: s.card),
                ),
            ],
          );
        },
      ),
    );
  }

  static Widget _single(DesktopNotification note) => MobileNotificationCard(
    notification: note,
    onDefaultAction: () {},
    onAction: (_) {},
    onDismiss: () {},
  );

  static Widget _group(List<DesktopNotification> notes, int? maxRows) =>
      MobileNotificationAppGroup(
        group: DesktopNotificationGroup(
          key: notes.first.groupKey,
          members: [
            for (final (i, note) in notes.indexed)
              DesktopNotificationRecord(
                notification: note,
                sequence: notes.length - i,
                unread: false,
              ),
          ],
        ),
        maxRows: maxRows,
        onDismissGroup: () {},
        onOpenRow: (_) {},
        onRowAction: (_, _) {},
        onMore: () {},
        onHead: maxRows == null ? () {} : null,
      );
}

/// [child] in the shade's units at the phone's width, as
/// ShadeReferenceViewport sets them, but as tall as the card is.
class _InShade extends StatelessWidget {
  const _InShade({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const scale = galleryPhoneWidth / colorOsReferenceShortSide;
      final media = MediaQuery.of(context);
      return FittedBox(
        fit: BoxFit.fitWidth,
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: c.maxWidth / scale,
          child: MediaQuery(
            data: media.copyWith(
              devicePixelRatio: media.devicePixelRatio * scale,
              textScaler: TextScaler.linear(media.textScaler.scale(1) / scale),
            ),
            child: ShadeReferenceGeometry(scale: scale, child: child),
          ),
        ),
      );
    },
  );
}

class _Specimen extends StatelessWidget {
  const _Specimen({required this.name, required this.note, required this.card});

  final String name;
  final String note;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(name, style: type.title.style.copyWith(color: colors.textPrimary)),
        SizedBox(height: space.xs),
        Text(
          note,
          style: type.caption.style.copyWith(color: colors.textTertiary),
        ),
        SizedBox(height: space.s),
        IgnorePointer(child: card),
      ],
    );
  }
}
