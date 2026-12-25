import 'package:denial_flutter_sdk/shell_color_scheme.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Tool chrome: compact, plain controls for adjusting what a stage shows.
/// Deliberately NOT Acceptance components: small type, ink 3 labels, a
/// hairline track and a small square thumb, so they never read as the
/// thing being presented.

/// The tool chrome's sizes and inks.
class ToolStyle {
  ToolStyle.of(BuildContext context)
    : colors = ShellTheme.of(context).colors,
      base = DefaultTextStyle.of(context).style;

  final ShellColorScheme colors;
  final TextStyle base;

  TextStyle get label => base.copyWith(
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w400,
    color: colors.textTertiary,
  );

  TextStyle get value => label.copyWith(
    color: colors.textSecondary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// A compact slider: label and value on one 12 px line, a 1 px track.
class ToolSlider extends StatelessWidget {
  const ToolSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.mark,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double) format;
  final ValueChanged<double> onChanged;
  final double? mark;

  @override
  Widget build(BuildContext context) {
    final s = ToolStyle.of(context);
    double share(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
    // Keys: arrows step 1 % of the range (Shift: 10 %), Home / End jump.
    KeyEventResult key(FocusNode _, KeyEvent e) {
      if (e is KeyUpEvent) return KeyEventResult.ignored;
      final step =
          (max - min) * (HardwareKeyboard.instance.isShiftPressed ? 0.1 : 0.01);
      final k = e.logicalKey;
      final next = switch (k) {
        LogicalKeyboardKey.arrowRight ||
        LogicalKeyboardKey.arrowUp => value + step,
        LogicalKeyboardKey.arrowLeft ||
        LogicalKeyboardKey.arrowDown => value - step,
        LogicalKeyboardKey.home => min,
        LogicalKeyboardKey.end => max,
        _ => null,
      };
      if (next == null) return KeyEventResult.ignored;
      onChanged(next.clamp(min, max));
      return KeyEventResult.handled;
    }

    return Semantics(
      slider: true,
      label: label,
      value: format(value),
      child: Focus(
        onKeyEvent: key,
        child: ToolKeysListener(
          builder: (context) {
            final focused = Focus.of(context).hasFocus && toolKeys.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label, style: s.label)),
                    Text(format(value), style: s.value),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth;
                    void at(Offset p) => onChanged(
                      min +
                          (w <= 0 ? 0 : (p.dx / w).clamp(0.0, 1.0)) *
                              (max - min),
                    );
                    final x = share(value) * w;
                    return MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        // A press takes focus, so the arrows then move it.
                        onTapDown: (d) {
                          Focus.of(context).requestFocus();
                          at(d.localPosition);
                        },
                        onHorizontalDragStart: (d) {
                          Focus.of(context).requestFocus();
                          at(d.localPosition);
                        },
                        onHorizontalDragUpdate: (d) => at(d.localPosition),
                        child: SizedBox(
                          height: 24,
                          child: Stack(
                            alignment: Alignment.centerLeft,
                            children: [
                              Container(
                                height: 1,
                                color: s.colors.hairlineSoft,
                              ),
                              Container(
                                height: 1,
                                width: x,
                                color: s.colors.textTertiary,
                              ),
                              if (mark != null)
                                Positioned(
                                  left: share(mark!) * w,
                                  top: 8,
                                  child: Container(
                                    width: 1,
                                    height: 8,
                                    color: s.colors.hairline,
                                  ),
                                ),
                              Positioned(
                                left: (x - 4).clamp(0.0, w < 8 ? 0.0 : w - 8),
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: s.colors.textSecondary,
                                    // Focus: a ring in ink, outside the thumb.
                                    boxShadow: focused
                                        ? [
                                            BoxShadow(
                                              color: s.colors.textPrimary,
                                              spreadRadius: 2,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A compact checkbox: a 12 px square, filled in ink 2 when on.
class ToolCheck extends StatelessWidget {
  const ToolCheck({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = ToolStyle.of(context);
    return Semantics(
      checked: value,
      label: label,
      child: ToolPress(
        onPressed: () => onChanged(!value),
        builder: (context, focused) => toolFocusRing(
          context,
          focused,
          SizedBox(
            height: 32,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: value
                        ? s.colors.textSecondary
                        : const Color(0x00000000),
                    border: Border.all(color: s.colors.textTertiary),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(child: Text(label, style: s.label)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A grid of tool controls: columns of about 200 lp, as many as fit.
class ToolGrid extends StatelessWidget {
  const ToolGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = 24.0;
      final cols = ((c.maxWidth + gap) / (200 + gap)).floor().clamp(1, 4);
      final w = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: 8,
        children: [
          for (final child in children) SizedBox(width: w, child: child),
        ],
      );
    },
  );
}

/// Something tool chrome presses: a click, or Space / Enter while it has
/// focus. [builder] gets whether it has focus, to draw a ring.
class ToolPress extends StatelessWidget {
  const ToolPress({super.key, required this.onPressed, required this.builder});

  final VoidCallback onPressed;
  final Widget Function(BuildContext context, bool focused) builder;

  @override
  Widget build(BuildContext context) => Focus(
    onKeyEvent: (_, e) {
      if (e is KeyUpEvent) return KeyEventResult.ignored;
      final k = e.logicalKey;
      if (k == LogicalKeyboardKey.space ||
          k == LogicalKeyboardKey.enter ||
          k == LogicalKeyboardKey.numpadEnter) {
        if (e is KeyDownEvent) onPressed();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: ToolKeysListener(
      builder: (context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // A click does not take focus, so the ring shows only for keys.
          onTap: onPressed,
          child: builder(context, Focus.of(context).hasFocus && toolKeys.value),
        ),
      ),
    ),
  );
}

/// A tool action in words, one ink up from the labels: something to press
/// now, not a value to set.
class ToolAction extends StatelessWidget {
  const ToolAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: ToolPress(
      onPressed: onPressed,
      builder: (context, focused) => toolFocusRing(
        context,
        focused,
        SizedBox(
          height: 32,
          child: Align(
            widthFactor: 1,
            child: Text(label, style: ToolStyle.of(context).value),
          ),
        ),
      ),
    ),
  );
}

/// The focus ring tool chrome draws: 1 px of ink around [child].
Widget toolFocusRing(BuildContext context, bool focused, Widget child) =>
    DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: focused
              ? ToolStyle.of(context).colors.textPrimary
              : const Color(0x00000000),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: child,
      ),
    );

/// Whether the reader is using keys: set by a key press, cleared by a
/// pointer press. Tool chrome shows its focus ring only then, so a click
/// leaves no ring behind.
final ValueNotifier<bool> toolKeys = () {
  final keys = ValueNotifier<bool>(false);
  HardwareKeyboard.instance.addHandler((event) {
    if (event is KeyDownEvent) keys.value = true;
    return false;
  });
  GestureBinding.instance.pointerRouter.addGlobalRoute((event) {
    if (event is PointerDownEvent) keys.value = false;
  });
  return keys;
}();

/// Rebuilds [builder] when [toolKeys] changes.
class ToolKeysListener extends StatelessWidget {
  const ToolKeysListener({super.key, required this.builder});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: toolKeys,
    builder: (context, _, _) => builder(context),
  );
}
