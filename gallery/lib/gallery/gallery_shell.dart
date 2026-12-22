import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

import '../components/recents_load_strip_page.dart';
import '../components/recents_load_strip_playground.dart';
import 'themes.dart';

/// The page frame: the theme, a dark and light switch, and one component
/// page. `?theme=light` opens it light (for headless checks).
class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  late Brightness _brightness = Uri.base.queryParameters['theme'] == 'light'
      ? Brightness.light
      : Brightness.dark;

  @override
  Widget build(BuildContext context) {
    final theme = acceptanceTheme(_brightness);
    return MediaQuery.fromView(
      view: View.of(context),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ShellTheme(
          data: theme,
          child: DefaultTextStyle(
            style: theme.text.base,
            child: ColoredBox(
              color: theme.colors.background,
              child: SafeArea(
                child: _Page(
                  brightness: _brightness,
                  onBrightness: (b) => setState(() => _brightness = b),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.brightness, required this.onBrightness});

  final Brightness brightness;
  final ValueChanged<Brightness> onBrightness;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    final colors = theme.colors;
    return SingleChildScrollView(
      padding: EdgeInsets.all(space.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: space.l,
            runSpacing: space.m,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Denial components · Acceptance theme',
                    style: type.caption.style.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                  SizedBox(height: space.xs),
                  Text(
                    'Recents load strip',
                    style: type.heading.style.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
              _BrightnessSwitch(value: brightness, onChanged: onBrightness),
            ],
          ),
          SizedBox(height: space.xl),
          _SectionLabel('Playground'),
          SizedBox(height: space.m),
          const RecentsLoadStripPlayground(),
          SizedBox(height: space.xl),
          _SectionLabel('States'),
          SizedBox(height: space.m),
          const RecentsLoadStripPage(),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    return Text(
      text,
      style: theme
          .type(ShellDensity.touch)
          .caption
          .style
          .copyWith(color: theme.colors.textTertiary),
    );
  }
}

/// Two segments; the chosen one sits on the tier-1 fill. No accent: the
/// switch is chrome, not a thing that is on.
class _BrightnessSwitch extends StatelessWidget {
  const _BrightnessSwitch({required this.value, required this.onChanged});

  final Brightness value;
  final ValueChanged<Brightness> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    Widget segment(String label, Brightness b) {
      final on = b == value;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => onChanged(b),
          child: Semantics(
            button: true,
            selected: on,
            label: label,
            child: Container(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 72),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: space.m),
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: on
                    ? theme.surface(ShellSurfaceTier.tier1)
                    : const Color(0x00000000),
              ),
              child: Text(
                label,
                style: type.body.style.copyWith(
                  color: on
                      ? theme.colors.textPrimary
                      : theme.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        segment('Dark', Brightness.dark),
        segment('Light', Brightness.light),
      ],
    );
  }
}
