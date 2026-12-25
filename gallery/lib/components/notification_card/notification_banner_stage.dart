import 'dart:async';

import 'package:denial_desktop/src/widgets/notification_banner.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:denial_flutter_sdk/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../gallery/stage.dart';
import '../../gallery/tool_controls.dart';
import 'notification_fakes.dart';
import 'notification_notes.dart';
import 'phone_screen.dart';

/// The phone's height upright, at the width of [galleryPhoneWidth].
const double _phoneHeight = 1195;

/// The banner's Playground: the shell's own banner at the top of a stand-in
/// app, at the phone's width. "Hide" and an upward swipe hide it, a
/// sideways swipe clears it, and one press brings it back.
class NotificationBannerStage extends StatefulWidget {
  const NotificationBannerStage({super.key});

  @override
  State<NotificationBannerStage> createState() =>
      _NotificationBannerStageState();
}

class _NotificationBannerStageState extends State<NotificationBannerStage> {
  bool _actions = true, _long = false, _leaves = false, _still = false;
  bool _gone = false, _cleared = false;
  String? _note;
  Timer? _noteTimer;
  late GalleryNotifications _phone = _post();

  GalleryNotifications _post() => GalleryNotifications(
    [galleryBanner(actions: _actions, long: _long, stays: !_leaves)],
    onClosed: () => _cleared = true,
    ran: _say,
  );

  void _again([VoidCallback? change]) {
    _noteTimer?.cancel();
    setState(() {
      change?.call();
      _gone = _cleared = false;
      _note = null;
      _phone = _post();
    });
  }

  void _say(String what) {
    _noteTimer?.cancel();
    setState(() => _note = what);
    _noteTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _note = null);
    });
  }

  /// The banner left: hidden, cleared, or its action ran.
  void _left() {
    if (_note == null) {
      _say(_cleared ? 'Cleared' : 'Hidden; the list still has it');
    }
    setState(() => _gone = true);
  }

  @override
  void dispose() {
    _noteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GalleryStage(
    note: _note,
    padding: const EdgeInsets.only(bottom: 33),
    action: _gone
        ? ToolAction(label: 'Bring the banner back', onPressed: _again)
        : null,
    controls: [
      ToolCheck(
        label: 'Leaves after 5 seconds',
        value: _leaves,
        onChanged: (v) => _again(() => _leaves = v),
      ),
      ToolCheck(
        label: 'With actions',
        value: _actions,
        onChanged: (v) => _again(() => _actions = v),
      ),
      ToolCheck(
        label: 'Long words',
        value: _long,
        onChanged: (v) => _again(() => _long = v),
      ),
      ToolCheck(
        label: 'Reduce motion',
        value: _still,
        onChanged: (v) => setState(() => _still = v),
      ),
    ],
    child: PhoneScreen(
      builder: (context, width) => SizedBox(
        height: _long ? 400 : 340,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const _App(),
              MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: Size(width, _phoneHeight),
                  disableAnimations: _still,
                ),
                child: notificationScope(
                  phone: _phone,
                  child: _Banner(onLeft: _left),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The shell's banner, wired to the notifications as its own layer does
/// (NotificationBannerLayer).
class _Banner extends ConsumerWidget {
  const _Banner({required this.onLeft});

  final VoidCallback onLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(
      desktopNotificationsProvider.select(
        (state) => state.bannerNotification?.id,
      ),
      (before, now) {
        if (before != null && now == null) onLeft();
      },
    );
    final controller = ref.read(desktopNotificationsProvider.notifier);
    return MobileNotificationBannerView(
      notification: ref.watch(
        desktopNotificationsProvider.select(
          (state) => state.bannerNotification,
        ),
      ),
      onHide: controller.hideBanner,
      onDismiss: controller.dismiss,
      onDefaultAction: (id) => openNotification(ref, id),
      onAction: controller.invokeAction,
    );
  }
}

/// A stand-in app under the banner: a page of quiet pictures.
class _App extends StatelessWidget {
  const _App();

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final gap = theme.space(ShellDensity.touch).s;
    final quiet = theme.colors.textPrimary.withValues(alpha: 0.05);
    return GridView.count(
      crossAxisCount: 3,
      padding: EdgeInsets.fromLTRB(gap, gap, gap, 0),
      mainAxisSpacing: gap,
      crossAxisSpacing: gap,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < 12; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              color: quiet,
              borderRadius: BorderRadius.circular(gap),
            ),
          ),
      ],
    );
  }
}
