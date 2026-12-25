import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import 'tool_controls.dart';

/// A component's Playground (pattern B, Simon's pick, 22 Dec 2026): the
/// real widget on a framed stage at true size, in context, and its values
/// behind one quiet "Adjust values" disclosure under the stage, closed at
/// first. Every component page uses this, so they all read the same.
class GalleryStage extends StatefulWidget {
  const GalleryStage({
    super.key,
    required this.child,
    required this.controls,
    this.note,
    this.action,
    this.padding,
  });

  /// The component in its context.
  final Widget child;

  /// The tool controls, shown in a grid when the disclosure is open.
  final List<Widget> controls;

  /// One line of tool text under the component (what a tap would do), or
  /// none. It sits in the stage's bottom padding and reserves no line.
  final String? note;

  /// A tool action at the end of the "Adjust values" line, while there is
  /// one to take (bring back what was cleared), or none.
  final Widget? action;

  /// The stage's padding; by default a little at the sides, room above,
  /// and the note's room below.
  final EdgeInsets? padding;

  @override
  State<GalleryStage> createState() => _GalleryStageState();
}

class _GalleryStageState extends State<GalleryStage> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final space = theme.space(ShellDensity.touch);
    final tool = ToolStyle.of(context);
    final note = widget.note;
    final stage = Container(
      decoration: BoxDecoration(
        color: theme.surface(ShellSurfaceTier.ground),
        border: Border.all(color: theme.colors.hairlineSoft),
        borderRadius: BorderRadius.circular(space.m),
      ),
      clipBehavior: Clip.antiAlias,
      padding:
          widget.padding ??
          EdgeInsets.fromLTRB(space.s, space.xl, space.s, space.l),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (note != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: -26,
              child: Center(child: Text(note, style: tool.label)),
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stage,
        SizedBox(height: space.m),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              button: true,
              expanded: _open,
              child: ToolPress(
                onPressed: () => setState(() => _open = !_open),
                builder: (context, focused) => toolFocusRing(
                  context,
                  focused,
                  SizedBox(
                    height: 32,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _open
                              ? Icons.expand_more_rounded
                              : Icons.chevron_right_rounded,
                          size: 16,
                          color: tool.colors.textTertiary,
                        ),
                        const SizedBox(width: 6),
                        Text('Adjust values', style: tool.label),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ?widget.action,
          ],
        ),
        if (_open) ...[
          const SizedBox(height: 8),
          ToolGrid(children: widget.controls),
        ],
      ],
    );
  }
}
