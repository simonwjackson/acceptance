import 'dart:async';
import 'dart:math' as math;

import 'package:denial_desktop/src/widgets/overview/recents_load_strip.dart';
import 'package:denial_desktop/src/widgets/overview/recents_load_values.dart';
import 'package:denial_desktop/src/widgets/overview/recents_system_stats.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;

import '../gallery/tool_controls.dart';

const double _ramTotalGb = 23.928942592;

/// The strip on a stage, in context under a stand-in Recents card, with its
/// controls as tool chrome behind one "Adjust values" disclosure under the
/// stage, closed at first (Simon's pick of two directions, 22 Dec 2026).
class RecentsLoadStripStage extends StatefulWidget {
  const RecentsLoadStripStage({super.key});

  @override
  State<RecentsLoadStripStage> createState() => _StageState();
}

class _StageState extends State<RecentsLoadStripStage> {
  double _cpu = 19, _gpu = 27, _gpuMhz = 282, _ramGb = 6.3, _temp = 49;
  double _slot = 540;
  bool _gpuShare = true, _holdPressed = false, _fingerDown = false;
  bool _open = false, _note = false;
  Timer? _noteTimer;

  RecentsSystemStats get _stats => RecentsSystemStats(
    hasSample: true,
    ramUsedBytes: (_ramGb * 1e9).round(),
    ramTotalBytes: (_ramTotalGb * 1e9).round(),
    cpuTotalUsage: _cpu / 100,
    cpuCoreCount: 8,
    gpuUsage: _gpuShare ? _gpu / 100 : null,
    gpuFreqHz: (_gpuMhz * 1e6).round(),
    gpuMaxFreqHz: 1200000000,
    cpuTempC: _temp,
    gpuTempC: _temp - 5,
  );

  void _opened() {
    _noteTimer?.cancel();
    setState(() => _note = true);
    _noteTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _note = false);
    });
  }

  @override
  void dispose() {
    _noteTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final space = theme.space(ShellDensity.touch);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stage(context),
        SizedBox(height: space.m),
        _disclosure(context),
      ],
    );
  }

  /// The framed preview: the stand-in card, then the strip in the slot the
  /// deck gives it, at true size.
  Widget _stage(BuildContext context) {
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final space = theme.space(ShellDensity.touch);
    final tool = ToolStyle.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.surface(ShellSurfaceTier.ground),
        border: Border.all(color: colors.hairlineSoft),
        borderRadius: BorderRadius.circular(space.m),
      ),
      // The note sits in the bottom padding over nothing, so it reserves no
      // line of its own.
      padding: EdgeInsets.fromLTRB(space.s, space.xl, space.s, space.l),
      child: LayoutBuilder(
        builder: (context, c) {
          final slot = math.min(_slot, c.maxWidth);
          return Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              Column(
                children: [
                  // The card the strip sits under: its lower part, quiet. Upright
                  // on the phone the card is 0.63 of the screen wide.
                  Container(
                    width: slot * 0.63,
                    height: 132,
                    decoration: BoxDecoration(
                      color: theme.surface(ShellSurfaceTier.tier1),
                      borderRadius: BorderRadius.circular(space.m),
                    ),
                  ),
                  SizedBox(
                    height: RecentsLoadStrip.slotGap(const Size(540, 1195)),
                  ),
                  SizedBox(
                    width: slot,
                    child: Center(
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTapDown: (_) => setState(() => _fingerDown = true),
                          onTapUp: (_) => setState(() => _fingerDown = false),
                          onTapCancel: () =>
                              setState(() => _fingerDown = false),
                          onTap: _opened,
                          child: RecentsLoadStrip(
                            stats: _stats,
                            opensApp: true,
                            pressed: _holdPressed || _fingerDown,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_note)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -26,
                  child: Center(child: Text('Opens Tasks', style: tool.label)),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _controls() => [
    ToolSlider(
      label: 'CPU',
      value: _cpu,
      min: 0,
      max: 100,
      mark: recentsLoadBad * 100,
      format: (v) => '${v.round()}%',
      onChanged: (v) => setState(() => _cpu = v),
    ),
    if (_gpuShare)
      ToolSlider(
        label: 'GPU',
        value: _gpu,
        min: 0,
        max: 100,
        mark: recentsLoadBad * 100,
        format: (v) => '${v.round()}%',
        onChanged: (v) => setState(() => _gpu = v),
      )
    else
      ToolSlider(
        label: 'GPU clock',
        value: _gpuMhz,
        min: 100,
        max: 1200,
        format: (v) => '${v.round()} MHz',
        onChanged: (v) => setState(() => _gpuMhz = v),
      ),
    ToolSlider(
      label: 'RAM',
      value: _ramGb,
      min: 0,
      max: _ramTotalGb,
      mark: recentsMemoryBad * _ramTotalGb,
      format: (v) => '${v.toStringAsFixed(1)} GB',
      onChanged: (v) => setState(() => _ramGb = v),
    ),
    ToolSlider(
      label: 'Temp',
      value: _temp,
      min: 20,
      max: 100,
      mark: recentsTemperatureBad,
      format: (v) => '${v.round()} °C',
      onChanged: (v) => setState(() => _temp = v),
    ),
    ToolSlider(
      label: 'Slot width',
      value: _slot,
      min: 300,
      max: 600,
      format: (v) => '${v.round()} lp',
      onChanged: (v) => setState(() => _slot = v),
    ),
    ToolCheck(
      label: 'GPU share readable',
      value: _gpuShare,
      onChanged: (v) => setState(() => _gpuShare = v),
    ),
    ToolCheck(
      label: 'Hold pressed',
      value: _holdPressed,
      onChanged: (v) => setState(() => _holdPressed = v),
    ),
  ];

  /// One quiet disclosure, closed at first; the controls when open.
  Widget _disclosure(BuildContext context) {
    final tool = ToolStyle.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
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
        ),
        if (_open) ...[
          const SizedBox(height: 8),
          ToolGrid(children: _controls()),
        ],
      ],
    );
  }
}
