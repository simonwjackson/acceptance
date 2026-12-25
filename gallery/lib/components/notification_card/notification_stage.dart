import 'dart:async';
import 'dart:math' as math;

import 'package:denial_desktop/src/widgets/shade/mobile_notification_history.dart';
import 'package:denial_desktop/src/widgets/shade/shade_reference_geometry.dart';
import 'package:denial_flutter_sdk/models.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../gallery/stage.dart';
import '../../gallery/tool_controls.dart';
import 'notification_fakes.dart';
import 'notification_notes.dart';
import 'phone_screen.dart';

/// The cards' Playground: the shade's own list (MobileNotificationHistory)
/// at the phone's width, holding a single card with actions, one app's
/// group and a single card without. Everything on them works; what was
/// cleared comes back with one press.
class NotificationStage extends StatefulWidget {
  const NotificationStage({super.key});

  @override
  State<NotificationStage> createState() => _NotificationStageState();
}

class _NotificationStageState extends State<NotificationStage> {
  double _count = 4;
  bool _actions = true, _long = false, _still = false;
  bool _missing = false;
  String? _note;
  Timer? _noteTimer;
  late GalleryNotifications _phone = _post();

  GalleryNotifications _post() {
    final List<DesktopNotification> notes = [
      galleryParcel(actions: _actions, long: _long),
      ...galleryMessages(count: _count.round(), actions: _actions, long: _long),
      galleryBackup(),
    ];
    return GalleryNotifications(
      notes,
      onClosed: () => setState(() => _missing = true),
      ran: _ran,
    );
  }

  /// All the cards again, after [change].
  void _again([VoidCallback? change]) => setState(() {
    change?.call();
    _missing = false;
    _phone = _post();
  });

  void _ran(String what) {
    _noteTimer?.cancel();
    setState(() => _note = what);
    _noteTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _note = null);
    });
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
    action: _missing
        ? ToolAction(label: 'Bring the cards back', onPressed: _again)
        : null,
    controls: [
      ToolSlider(
        label: 'Messages from one app',
        value: _count,
        min: 1,
        max: galleryMostMessages.toDouble(),
        format: (v) => '${v.round()}',
        onChanged: (v) {
          if (v.round() != _count.round()) {
            _again(() => _count = v.roundToDouble());
          }
        },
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
      builder: (context, width) => Padding(
        padding: const EdgeInsets.only(top: 22),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: _still),
          child: _ShadeList(
            // Another set of cards is measured afresh.
            fit: (_count.round(), _actions, _long),
            width: width,
            child: notificationScope(
              phone: _phone,
              child: const MobileNotificationHistory(
                progress: kAlwaysCompleteAnimation,
                closed: false,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The shade's list as tall as its cards. On the phone the list has the
/// screen's height and scrolls; here the page scrolls. It grows when a
/// group opens and keeps its height when a card goes, so the page does not
/// jump under the pointer; another [fit] or [width] measures it afresh.
class _ShadeList extends StatefulWidget {
  const _ShadeList({
    required this.fit,
    required this.width,
    required this.child,
  });

  final Object fit;
  final double width;
  final Widget child;

  @override
  State<_ShadeList> createState() => _ShadeListState();
}

class _ShadeListState extends State<_ShadeList> {
  final _list = GlobalKey();
  double _height = 1000;

  /// The height it does not go under: the last one that fitted.
  double _floor = 0;
  bool _measuring = false;

  @override
  void initState() {
    super.initState();
    _measureSoon();
  }

  @override
  void didUpdateWidget(_ShadeList old) {
    super.didUpdateWidget(old);
    if (old.fit != widget.fit || old.width != widget.width) _floor = 0;
    _measureSoon();
  }

  /// One measure a frame, after its layout.
  void _measureSoon() {
    if (_measuring) return;
    _measuring = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measuring = false;
      if (mounted) _measure();
    });
  }

  void _measure() {
    final extent = _extent();
    if (extent == null || widget.width <= 0) return;
    // The cards arrive a moment after the list. Once they have, an empty
    // list folds, so the way to bring them back comes into view.
    if (extent <= 0) {
      if (_floor == 0) return;
      _floor = 0;
    }
    // The shade lays out in its reference units (ShadeReferenceViewport),
    // upright as the phone is: never lower than wide.
    final content = extent * widget.width / colorOsReferenceShortSide;
    final next = math.max(
      math.max(content, widget.width).ceilToDouble(),
      _floor,
    );
    if (next == _height) {
      _floor = next;
      return;
    }
    // While some cards are still out of view the length is the list's
    // guess, so measure again at the new height.
    setState(() => _height = next);
    _measureSoon();
  }

  /// The list's whole length, from its own scroll view.
  double? _extent() {
    RenderViewport? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderViewport) {
        found = object;
      } else {
        object.visitChildren(visit);
      }
    }

    _list.currentContext?.findRenderObject()?.visitChildren(visit);
    return found?.firstChild?.geometry?.scrollExtent;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _measureSoon();
          return false;
        },
        child: SizedBox(
          key: _list,
          width: widget.width,
          height: _height,
          child: ShadeReferenceViewport(child: widget.child),
        ),
      );
}
