import 'dart:math' as math;

import 'package:denial_flutter_sdk/applications.dart' show HomeGridItem;
import 'package:denial_flutter_sdk/localization.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

import 'app_menu_fakes.dart';
import 'home_menu_scene.dart';

/// One fixed state: its name, a line on it, and the scene.
typedef _State = ({
  String name,
  String note,
  HomeGridItem app,
  bool open,
  String? press,
  String? tap,
});

/// The hold menu's fixed states side by side, each in a narrow home (the
/// menu keeps its own width), still: no motion, values as given.
class AppMenuStates extends StatelessWidget {
  const AppMenuStates({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final two = galleryApp(shortcuts: 2);
    final List<_State> states = [
      (
        name: 'Closed',
        note: 'Home before the hold',
        app: two,
        open: false,
        press: null,
        tap: null,
      ),
      (
        name: 'Open',
        note: 'The app’s two shortcuts, a line, then the shell’s rows',
        app: two,
        open: true,
        press: null,
        tap: null,
      ),
      (
        name: 'No shortcuts',
        note: 'An app with none: the shell’s rows alone, no line',
        app: galleryApp(shortcuts: 0),
        open: true,
        press: null,
        tap: null,
      ),
      (
        name: 'Long label',
        note: 'A long shortcut name ends in an ellipsis; the menu keeps its width',
        app: galleryApp(shortcuts: 1, longNames: true),
        open: true,
        press: null,
        tap: null,
      ),
      (
        name: 'Pressed',
        note: 'A finger on App info: the row takes the ink at 8 %',
        app: two,
        open: true,
        press: l10n.homeAppMenuAppInfo,
        tap: null,
      ),
      (
        name: 'Uninstall armed',
        note: 'The only destructive row: one tap arms it, the second removes',
        app: two,
        open: true,
        press: null,
        tap: l10n.homeAppMenuUninstall,
      ),
    ];
    final space = ShellTheme.of(context).space(ShellDensity.touch);
    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth < 2 * 340 + space.l
            ? c.maxWidth
            : math.min(380.0, (c.maxWidth - space.l) / 2);
        return Wrap(
          spacing: space.l,
          runSpacing: space.l,
          children: [
            for (final s in states)
              SizedBox(
                width: width,
                child: _Specimen(state: s),
              ),
          ],
        );
      },
    );
  }
}

class _Specimen extends StatelessWidget {
  const _Specimen({required this.state});

  final _State state;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          state.name,
          style: type.title.style.copyWith(color: colors.textPrimary),
        ),
        SizedBox(height: space.xs),
        Text(
          state.note,
          style: type.caption.style.copyWith(color: colors.textTertiary),
        ),
        SizedBox(height: space.s),
        Container(
          decoration: BoxDecoration(
            color: theme.surface(ShellSurfaceTier.ground),
            border: Border.all(color: colors.hairlineSoft),
            borderRadius: BorderRadius.circular(space.s),
          ),
          clipBehavior: Clip.antiAlias,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: menuScope(
              app: state.app,
              uninstallable: true,
              ran: (_) {},
              child: HomeMenuScene(
                app: state.app,
                uninstallable: true,
                open: state.open,
                height: 600,
                press: state.press,
                tap: state.tap,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
