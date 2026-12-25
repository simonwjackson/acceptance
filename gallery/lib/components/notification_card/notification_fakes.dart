// What the notification cards need from the phone, as stand-ins: the
// notification service (deniald's side of the bridge), the shell the shade
// closes into, the settings, the media players and the icon lookup. The
// shell's own controller, reducer and widgets run on top, unchanged.
import 'dart:async';

import 'package:denial_desktop/src/state/reference_shell_controller.dart';
import 'package:denial_desktop/src/state/reference_shell_state.dart';
import 'package:denial_desktop/src/widgets/notification_media.dart';
import 'package:denial_flutter_sdk/models.dart';
import 'package:denial_flutter_sdk/platform.dart';
import 'package:denial_flutter_sdk/settings.dart';
import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart'
    show mediaPlaybackProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hears what an app would be asked to do.
typedef NotificationRan = void Function(String what);

/// The phone's notification service: it posts [notes], and answers as
/// deniald does. A dismissed notification closes, and so does one whose
/// action ran.
class GalleryNotifications implements DenialBridge {
  GalleryNotifications(
    List<DesktopNotification> notes, {
    required this.onClosed,
    required this.ran,
  }) {
    // The history puts each new one on top: the oldest goes first.
    for (final note in notes.reversed) {
      post(note);
    }
  }

  final VoidCallback onClosed;
  final NotificationRan ran;
  final _live = <int, DesktopNotification>{};
  final _events = StreamController<DesktopNotificationEvent>();

  void post(DesktopNotification note) {
    _live[note.id] = note;
    _events.add(
      DesktopNotificationEvent(
        kind: DesktopNotificationEventKind.added,
        notification: note,
        notificationId: note.id,
        closeReason: 0,
      ),
    );
  }

  @override
  Stream<DesktopNotificationEvent> get notificationEvents => _events.stream;

  @override
  bool dismissNotification(int notificationId) {
    if (_live.remove(notificationId) == null) return false;
    _events.add(
      DesktopNotificationEvent(
        kind: DesktopNotificationEventKind.closed,
        notificationId: notificationId,
        closeReason: 2,
      ),
    );
    onClosed();
    return true;
  }

  @override
  bool invokeNotificationAction(int notificationId, String actionKey) {
    final note = _live[notificationId];
    if (note == null) return false;
    final label = note.actions
        .firstWhere((action) => action.key == actionKey)
        .label;
    ran('Tells ${note.appName}: “$label”');
    return dismissNotification(notificationId);
  }

  @override
  bool invokeDefaultNotificationAction(int notificationId) {
    final note = _live[notificationId];
    if (note == null) return false;
    ran('Opens ${note.appName}');
    return dismissNotification(notificationId);
  }

  @override
  void requestDisplayOn() {}

  @override
  void dispose() => unawaited(_events.close());

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The shell with its shade open: a drag or a tap beside the cards, which
/// closes the shade on the phone, does nothing here.
class _Shell extends ReferenceShellController {
  @override
  ReferenceShellState build() => ReferenceShellState.initial(
    ShellState(windows: const [], windowSnapshotSequence: 0, locked: false),
  );

  @override
  void closeQuickSettings({double releaseVelocity = 0}) {}
  @override
  void startQuickSettingsDrag({double? progress}) {}
  @override
  void updateQuickSettingsDrag(Offset delta) {}
  @override
  void endQuickSettingsDrag(double velocity) {}
}

class _Settings extends ShellSettingsController {
  @override
  ShellSettings build() => const ShellSettings();
}

/// The provider scope the cards run under, with [phone] as their service;
/// null for cards that only show. A new [phone] starts them afresh.
Widget notificationScope({
  GalleryNotifications? phone,
  required Widget child,
}) => ProviderScope(
  key: ObjectKey(phone),
  overrides: [
    if (phone != null) denialBridgeProvider.overrideWithValue(phone),
    referenceShellProvider.overrideWith(_Shell.new),
    shellSettingsProvider.overrideWith(_Settings.new),
    mediaPlaybackProvider.overrideWith((ref) => const Stream.empty()),
    // No installed icons to look up: the shell's stand-in icon.
    notificationIconPathProvider.overrideWith((ref, request) async => null),
  ],
  child: child,
);
