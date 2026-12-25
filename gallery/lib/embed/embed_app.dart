// The gallery embedded in a docs page: Flutter in multi-view mode, one view
// per host element the page adds. Each view names its component in its
// initial data ({component: 'playground' | 'states'}), sizes to its
// content's height (the page passes viewConstraints with no height cap),
// and follows the page's Dark / Light switch through a JS hook.
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui' show FlutterView;
import 'dart:ui_web' as ui_web;

import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

import '../components/app_menu/app_menu_stage.dart';
import '../components/app_menu/app_menu_states.dart';
import '../components/notification_card/notification_banner_stage.dart';
import '../components/notification_card/notification_stage.dart';
import '../components/notification_card/notification_states.dart';
import '../components/recents_load_strip_page.dart';
import '../components/recents_load_strip_playground.dart';
import '../components/recents_load_strip_stage.dart';
import '../gallery/themes.dart';

/// The page's appearance: `globalThis.acceptanceAppearance` at start-up,
/// then each call of `globalThis.acceptanceSetAppearance('dark'|'light')`.
final ValueNotifier<Brightness> pageBrightness = ValueNotifier(
  _parse(globalContext.getProperty<JSAny?>('acceptanceAppearance'.toJS)),
);

Brightness _parse(JSAny? v) =>
    v.isA<JSString>() && (v as JSString).toDart == 'light'
    ? Brightness.light
    : Brightness.dark;

void installAppearanceHook() {
  globalContext.setProperty(
    'acceptanceSetAppearance'.toJS,
    ((JSAny? v) {
      pageBrightness.value = _parse(v);
    }).toJS,
  );
}

class EmbedApp extends StatefulWidget {
  const EmbedApp({super.key});

  @override
  State<EmbedApp> createState() => _EmbedAppState();
}

class _EmbedAppState extends State<EmbedApp> with WidgetsBindingObserver {
  Iterable<FlutterView> get _views =>
      WidgetsBinding.instance.platformDispatcher.views;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => setState(() {});

  @override
  Widget build(BuildContext context) => ViewCollection(
    views: [
      for (final view in _views)
        View(
          key: ValueKey(view.viewId),
          view: view,
          child: _EmbeddedComponent(name: _component(view.viewId)),
        ),
    ],
  );

  String _component(int viewId) {
    final data = ui_web.views.getInitialData(viewId);
    if (data == null || !data.isA<JSObject>()) return 'playground';
    final c = (data as JSObject).getProperty<JSAny?>('component'.toJS);
    return c.isA<JSString>() ? (c as JSString).toDart : 'playground';
  }
}

class _EmbeddedComponent extends StatelessWidget {
  const _EmbeddedComponent({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: pageBrightness,
    builder: (context, brightness, _) {
      final theme = acceptanceTheme(brightness);
      // The shell's strings (the hold menu's rows) in English, and its times
      // as asama's setting writes them (4:59 PM).
      return DenialLocalizationScope(
        locale: const Locale('en'),
        twentyFourHourClock: false,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: ShellTheme(
            data: theme,
            child: DefaultTextStyle(
              style: theme.text.base,
              child: ColoredBox(
                color: theme.colors.background,
                // No height cap from the page: the content sets the height.
                child: Align(
                  alignment: Alignment.topLeft,
                  heightFactor: 1,
                  child: switch (name) {
                    'states' => const RecentsLoadStripPage(),
                    'stage-b' => const RecentsLoadStripStage(),
                    'app-menu-stage' => const AppMenuStage(),
                    'app-menu-states' => const AppMenuStates(),
                    'notification-stage' => const NotificationStage(),
                    'notification-banner-stage' =>
                      const NotificationBannerStage(),
                    'notification-states' => const NotificationStates(),
                    _ => const RecentsLoadStripPlayground(),
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
