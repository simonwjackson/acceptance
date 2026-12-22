import 'dart:async';
import 'dart:math' as math;

import 'package:denial_flutter_sdk/applications.dart' show HomeGridItem;
import 'package:flutter/widgets.dart';

import '../../gallery/stage.dart';
import '../../gallery/tool_controls.dart';
import 'app_menu_fakes.dart';
import 'home_menu_scene.dart';

/// The hold menu's Playground: a stand-in home at the phone's width (540
/// lp, or the page's when narrower), Firefox held and its menu open; tap
/// Firefox to let go or hold it again. Adjust values changes the app.
class AppMenuStage extends StatefulWidget {
  const AppMenuStage({super.key});

  @override
  State<AppMenuStage> createState() => _AppMenuStageState();
}

class _AppMenuStageState extends State<AppMenuStage> {
  double _shortcuts = 2;
  bool _long = false, _uninstallable = true, _open = true, _still = false;
  String? _note;
  Timer? _noteTimer;

  /// The app, made again only when its shortcuts change: a new app opens
  /// the menu again.
  late HomeGridItem _app;
  (int, bool)? _appKey;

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
  Widget build(BuildContext context) {
    final key = (_shortcuts.round(), _long);
    if (key != _appKey) {
      _appKey = key;
      _app = galleryApp(shortcuts: key.$1, longNames: key.$2);
    }
    final app = _app;
    return GalleryStage(
      note: _note ?? (_open ? null : 'Tap Firefox to hold it'),
      padding: const EdgeInsets.only(bottom: 33),
      controls: [
        ToolSlider(
          label: 'App’s shortcuts',
          value: _shortcuts,
          min: 0,
          max: 4,
          format: (v) => '${v.round()}',
          onChanged: (v) => setState(() => _shortcuts = v.roundToDouble()),
        ),
        ToolCheck(
          label: 'Long shortcut names',
          value: _long,
          onChanged: (v) => setState(() => _long = v),
        ),
        ToolCheck(
          label: 'Its installer can remove it',
          value: _uninstallable,
          onChanged: (v) => setState(() => _uninstallable = v),
        ),
        ToolCheck(
          label: 'Held (menu open)',
          value: _open,
          onChanged: (v) => setState(() => _open = v),
        ),
        ToolCheck(
          label: 'Reduce motion',
          value: _still,
          onChanged: (v) => setState(() => _still = v),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, c) => Center(
          child: SizedBox(
            width: math.min(540, c.maxWidth),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: _still),
              child: menuScope(
                app: app,
                uninstallable: _uninstallable,
                ran: _ran,
                child: HomeMenuScene(
                  app: app,
                  uninstallable: _uninstallable,
                  open: _open,
                  height: 720,
                  ran: _ran,
                  onOpenChanged: (open) {
                    if (open != _open) setState(() => _open = open);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
