import 'dart:async';
import 'dart:math' as math;

import 'package:denial_desktop/src/widgets/overview/recents_load_strip.dart';
import 'package:denial_desktop/src/widgets/overview/recents_load_values.dart';
import 'package:denial_desktop/src/widgets/overview/recents_system_stats.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

import '../gallery/knobs.dart';

/// Asama's memory, so the RAM slider's bad point is the phone's.
const double _ramTotalGb = 23.928942592;

/// One live strip driven by knobs. Starts at asama's calm sample.
class RecentsLoadStripPlayground extends StatefulWidget {
  const RecentsLoadStripPlayground({super.key});

  @override
  State<RecentsLoadStripPlayground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<RecentsLoadStripPlayground> {
  double _cpu = 19;
  double _gpu = 27;
  bool _gpuShare = true;
  double _gpuMhz = 282;
  double _ramGb = 6.3;
  double _temp = 49;
  double _slot = 540;
  bool _holdPressed = false;
  bool _fingerDown = false;
  int _opens = 0;
  Timer? _noteTimer;
  bool _note = false;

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
    setState(() {
      _opens++;
      _note = true;
    });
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
    final colors = theme.colors;
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    return LayoutBuilder(
      builder: (context, c) {
        final slot = math.min(_slot, c.maxWidth);
        final stage = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'slot ${slot.round()} lp'
              '${slot < _slot ? ' (page limits it; set ${_slot.round()})' : ''}',
              style: type.caption.style.copyWith(color: colors.textTertiary),
            ),
            SizedBox(height: space.s),
            Container(
              width: slot,
              decoration: BoxDecoration(
                color: colors.background,
                border: Border.all(color: colors.hairlineSoft),
                borderRadius: BorderRadius.circular(space.s),
              ),
              child: Center(
                // The deck owns the tap; the gallery stands in for it.
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTapDown: (_) => setState(() => _fingerDown = true),
                    onTapUp: (_) => setState(() => _fingerDown = false),
                    onTapCancel: () => setState(() => _fingerDown = false),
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
            SizedBox(height: space.s),
            SizedBox(
              height: type.body.style.fontSize! * 1.6,
              child: AnimatedOpacity(
                opacity: _note ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: Text(
                  'Opens Tasks (tap $_opens)',
                  style: type.body.style.copyWith(color: colors.textSecondary),
                ),
              ),
            ),
          ],
        );
        final knobs = SizedBox(
          width: math.min(400, c.maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GallerySlider(
                label: 'CPU',
                value: _cpu,
                min: 0,
                max: 100,
                mark: recentsLoadBad * 100,
                format: (v) => '${v.round()}%',
                onChanged: (v) => setState(() => _cpu = v),
              ),
              GalleryToggle(
                label: 'GPU share available',
                value: _gpuShare,
                onChanged: (v) => setState(() => _gpuShare = v),
              ),
              if (_gpuShare)
                GallerySlider(
                  label: 'GPU',
                  value: _gpu,
                  min: 0,
                  max: 100,
                  mark: recentsLoadBad * 100,
                  format: (v) => '${v.round()}%',
                  onChanged: (v) => setState(() => _gpu = v),
                )
              else
                GallerySlider(
                  label: 'GPU clock',
                  value: _gpuMhz,
                  min: 100,
                  max: 1200,
                  format: (v) => '${v.round()} MHz',
                  onChanged: (v) => setState(() => _gpuMhz = v),
                ),
              GallerySlider(
                label: 'RAM',
                value: _ramGb,
                min: 0,
                max: _ramTotalGb,
                mark: recentsMemoryBad * _ramTotalGb,
                format: (v) => '${v.toStringAsFixed(1)} GB',
                onChanged: (v) => setState(() => _ramGb = v),
              ),
              GallerySlider(
                label: 'Temp',
                value: _temp,
                min: 20,
                max: 100,
                mark: recentsTemperatureBad,
                format: (v) => '${v.round()} °C',
                onChanged: (v) => setState(() => _temp = v),
              ),
              GallerySlider(
                label: 'Slot width',
                value: _slot,
                min: 300,
                max: 600,
                format: (v) => '${v.round()} lp',
                onChanged: (v) => setState(() => _slot = v),
              ),
              GalleryToggle(
                label: 'Hold pressed',
                value: _holdPressed,
                onChanged: (v) => setState(() => _holdPressed = v),
              ),
            ],
          ),
        );
        return Wrap(
          spacing: space.xl,
          runSpacing: space.l,
          children: [
            SizedBox(width: math.min(600, c.maxWidth), child: stage),
            knobs,
          ],
        );
      },
    );
  }
}
