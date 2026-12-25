import 'dart:math' as math;

import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

/// The phone's width, in the shell's logical pixels.
const double galleryPhoneWidth = 540;

/// The phone's screen on a stage: its width, or the stage's when that is
/// narrower, between two quiet lines. A card swiped sideways leaves at a
/// line, as it leaves at the phone's edge.
class PhoneScreen extends StatelessWidget {
  const PhoneScreen({super.key, required this.builder});

  final Widget Function(BuildContext context, double width) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final width = math.min(galleryPhoneWidth, c.maxWidth);
      final line = BorderSide(
        color: ShellTheme.of(context).colors.hairlineSoft,
      );
      final side = c.maxWidth > width ? line : BorderSide.none;
      return Center(
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(left: side, right: side, bottom: line),
          ),
          child: SizedBox(width: width, child: builder(context, width)),
        ),
      );
    },
  );
}
