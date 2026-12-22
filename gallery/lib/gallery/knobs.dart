import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

/// Gallery chrome: quiet controls in the theme's inks. Only a toggle that is
/// on takes the accent.

/// A labelled slider: name and value on one line, a hairline track under it.
/// Drag or tap anywhere on the track.
class GallerySlider extends StatelessWidget {
  const GallerySlider({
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

  /// A tick on the track, such as a bad point.
  final double? mark;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final type = theme.type(ShellDensity.touch);
    final space = theme.space(ShellDensity.touch);
    double share(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: label,
      value: format(value),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: type.body.style.copyWith(color: colors.textSecondary),
                ),
              ),
              Text(
                format(value),
                style: type.body.style.copyWith(
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, c) {
              void at(Offset p) => onChanged(
                min + (p.dx / c.maxWidth).clamp(0.0, 1.0) * (max - min),
              );
              final thumb = share(value) * c.maxWidth;
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => at(d.localPosition),
                  onHorizontalDragStart: (d) => at(d.localPosition),
                  onHorizontalDragUpdate: (d) => at(d.localPosition),
                  child: SizedBox(
                    height: 36,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(height: 2, color: colors.hairline),
                        Container(
                          height: 2,
                          width: thumb,
                          color: colors.textSecondary,
                        ),
                        if (mark != null)
                          Positioned(
                            left: share(mark!) * c.maxWidth - 0.5,
                            top: 12,
                            child: Container(
                              width: 1,
                              height: 12,
                              color: colors.textTertiary,
                            ),
                          ),
                        Positioned(
                          left: (thumb - 8).clamp(
                            0.0,
                            c.maxWidth < 16 ? 0.0 : c.maxWidth - 16,
                          ),
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.textPrimary,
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
          SizedBox(height: space.xs),
        ],
      ),
    );
  }
}

/// A labelled on/off switch. On: the accent fill; off: a hairline outline.
class GalleryToggle extends StatelessWidget {
  const GalleryToggle({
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
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final type = theme.type(ShellDensity.touch);
    return Semantics(
      toggled: value,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: SizedBox(
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: type.body.style.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 40,
                  height: 24,
                  padding: const EdgeInsets.all(3),
                  alignment: value
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: value
                          ? BorderSide.none
                          : BorderSide(color: colors.hairline),
                    ),
                    color: value ? theme.accent : const Color(0x00000000),
                  ),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value ? colors.background : colors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
