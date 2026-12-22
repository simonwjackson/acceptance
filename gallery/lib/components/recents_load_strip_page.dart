import 'dart:math' as math;

import 'package:denial_desktop/src/widgets/overview/recents_load_strip.dart';
import 'package:denial_desktop/src/widgets/overview/recents_system_stats.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

/// Asama's load, read on 21 Dec 2026 07:00 (the strip test's calm sample).
const _calm = RecentsSystemStats(
  hasSample: true,
  ramUsedBytes: 6266105856,
  ramTotalBytes: 23928942592,
  cpuTotalUsage: 0.187,
  cpuCoreCount: 8,
  gpuUsage: 0.269,
  gpuFreqHz: 282000000,
  gpuMaxFreqHz: 1200000000,
  cpuTempC: 48.6,
  gpuTempC: 43.6,
  batteryTempC: 36,
);

/// Every number past its bad point (render test's busy sample).
const _busy = RecentsSystemStats(
  hasSample: true,
  ramUsedBytes: 22500000000,
  ramTotalBytes: 23928942592,
  cpuTotalUsage: 0.94,
  cpuCoreCount: 8,
  gpuUsage: 0.92,
  gpuFreqHz: 1200000000,
  gpuMaxFreqHz: 1200000000,
  cpuTempC: 85.3,
  gpuTempC: 79.6,
  batteryTempC: 41,
);

/// The GPU share cannot be read: its clock shows (render test's no-GPU
/// sample).
const _noGpu = RecentsSystemStats(
  hasSample: true,
  ramUsedBytes: 6266105856,
  ramTotalBytes: 23928942592,
  cpuTotalUsage: 0.13,
  cpuCoreCount: 8,
  gpuFreqHz: 282000000,
  gpuMaxFreqHz: 1200000000,
  cpuTempC: 48.2,
  gpuTempC: 43.6,
  batteryTempC: 36,
);

/// The slot asama gives the strip upright (540 lp wide), and a narrow one
/// that makes it wrap.
const double _phoneSlot = 540;
const double _narrowSlot = 340;

typedef _State = ({
  String name,
  String note,
  RecentsSystemStats stats,
  double slot,
});

const List<_State> _states = [
  (name: 'Calm', note: 'Asama at rest', stats: _calm, slot: _phoneSlot),
  (
    name: 'Busy',
    note: 'Red past the bad point: CPU/GPU\u00a0≥\u00a090\u00a0%, RAM\u00a0≥\u00a092\u00a0%, ≥\u00a080\u00a0°C',
    stats: _busy,
    slot: _phoneSlot,
  ),
  (
    name: 'No GPU share',
    note: 'GPU busy share unreadable: its clock shows instead',
    stats: _noGpu,
    slot: _phoneSlot,
  ),
  (
    name: 'Narrow',
    note: 'One row does not fit: two rows of two',
    stats: _calm,
    slot: _narrowSlot,
  ),
];

/// The strip's states side by side; they stack when the page is narrow.
class RecentsLoadStripPage extends StatelessWidget {
  const RecentsLoadStripPage({super.key});

  @override
  Widget build(BuildContext context) {
    final space = ShellTheme.of(context).space(ShellDensity.touch);
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        spacing: space.l,
        runSpacing: space.l,
        children: [
          for (final s in _states)
            _Specimen(state: s, maxWidth: constraints.maxWidth),
        ],
      ),
    );
  }
}

class _Specimen extends StatelessWidget {
  const _Specimen({required this.state, required this.maxWidth});

  final _State state;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    final colors = theme.colors;
    final space = theme.space(ShellDensity.touch);
    final type = theme.type(ShellDensity.touch);
    final slot = math.min(state.slot, maxWidth);
    return SizedBox(
      width: math.min(_phoneSlot, maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            state.name,
            style: type.title.style.copyWith(color: colors.textPrimary),
          ),
          SizedBox(height: space.xs),
          Text(
            '${state.note} · slot ${slot.round()} lp',
            style: type.caption.style.copyWith(color: colors.textTertiary),
          ),
          SizedBox(height: space.s),
          // The slot the deck gives the strip, outlined so its edge shows.
          Container(
            width: slot,
            decoration: BoxDecoration(
              color: colors.background,
              border: Border.all(color: colors.hairlineSoft),
              borderRadius: BorderRadius.circular(space.s),
            ),
            // Centred in its slot, as the deck places it (inferred from the
            // deck renders).
            child: Center(
              child: RecentsLoadStrip(stats: state.stats, opensApp: true),
            ),
          ),
        ],
      ),
    );
  }
}
