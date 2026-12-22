import 'dart:async';
import 'dart:math' as math;

import 'package:denial_desktop/src/launcher/home_drag_controller.dart';
import 'package:denial_desktop/src/launcher/home_grid_geometry.dart';
import 'package:denial_desktop/src/launcher/home_interactions.dart';
import 'package:denial_desktop/src/launcher/widgets/home_app_menu_layer.dart';
import 'package:denial_flutter_sdk/applications.dart';
import 'package:denial_flutter_sdk/rendering.dart' show AppIconImage;
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_menu_fakes.dart';

/// A stand-in home, quiet tiles on a grid, with one app (Firefox) the
/// reader can hold, and Denial's own hold menu (HomeAppMenuLayer) over it.
/// [open] holds the app; [press] keeps a finger down on the row with that
/// label; [tap] taps the row with that label once (Uninstall's first tap
/// arms it). [ran] hears what a row would do.
class HomeMenuScene extends StatefulWidget {
  const HomeMenuScene({
    super.key,
    required this.app,
    required this.uninstallable,
    required this.open,
    required this.height,
    this.press,
    this.tap,
    this.ran,
    this.onOpenChanged,
  });

  final HomeGridItem app;
  final bool uninstallable;
  final bool open;
  final double height;
  final String? press;
  final String? tap;
  final MenuRan? ran;
  final ValueChanged<bool>? onOpenChanged;

  @override
  State<HomeMenuScene> createState() => _HomeMenuSceneState();
}

class _HomeMenuSceneState extends State<HomeMenuScene> {
  late final GalleryInteractions _interactions = GalleryInteractions(_ran);
  final _home = GlobalKey();
  Rect? _held;
  static int _pointers = 7000;

  void _ran(String what) => widget.ran?.call(what);

  @override
  void initState() {
    super.initState();
    _interactions.drag.drag.addListener(_dragChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void didUpdateWidget(HomeMenuScene old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open ||
        old.app != widget.app ||
        old.uninstallable != widget.uninstallable) {
      // A new app or entry: the menu opens again to read it.
      if (old.app != widget.app || old.uninstallable != widget.uninstallable) {
        _interactions.drag.drag.value = null;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    }
  }

  @override
  void dispose() {
    _interactions.drag.drag.removeListener(_dragChanged);
    super.dispose();
  }

  void _dragChanged() {
    final open = _interactions.drag.drag.value != null;
    if (open != widget.open) widget.onOpenChanged?.call(open);
    if (mounted) setState(() {});
  }

  /// Holds or lets go of the app, as [HomeMenuScene.open] says.
  void _sync() {
    if (!mounted) return;
    final drag = _interactions.drag.drag;
    if (!widget.open) {
      drag.value = null;
      return;
    }
    if (drag.value != null) return;
    final box = _home.currentContext?.findRenderObject();
    final held = _held;
    if (box is! RenderBox || !box.hasSize || held == null) return;
    final grip = Offset(held.width / 2, held.width * 0.42);
    drag.value = HomeDrag(
      item: widget.app,
      source: 0,
      inFolder: false,
      size: held.size,
      grip: grip,
      held: true,
      resting: true,
      anchor: box.localToGlobal(held.topLeft + grip),
    );
    if (widget.press != null || widget.tap != null) {
      // Once the island has grown and read the app's entry.
      Timer(const Duration(milliseconds: 500), _touchRows);
    }
  }

  /// The row with [label], in global coordinates.
  Rect? _rowOf(String label) {
    Rect? found;
    void visit(Element element) {
      if (found != null) return;
      final widget = element.widget;
      if (widget is Text && widget.data == label) {
        final box = element.findRenderObject();
        if (box is RenderBox && box.hasSize) {
          found = box.localToGlobal(Offset.zero) & box.size;
        }
        return;
      }
      element.visitChildren(visit);
    }

    if (mounted) (context as Element).visitChildren(visit);
    return found;
  }

  /// A finger on the rows, as the scene asks: real pointer events, so the
  /// rows draw their own pressed and armed looks.
  void _touchRows() {
    if (!mounted) return;
    final view = View.of(context).viewId;
    void down(Offset at, int pointer) =>
        GestureBinding.instance.handlePointerEvent(
          PointerDownEvent(
            pointer: pointer,
            viewId: view,
            position: at,
            kind: PointerDeviceKind.touch,
          ),
        );
    if (widget.tap case final label?) {
      final row = _rowOf(label);
      if (row != null) {
        final pointer = _pointers++;
        down(row.center, pointer);
        GestureBinding.instance.handlePointerEvent(
          PointerUpEvent(
            pointer: pointer,
            viewId: view,
            position: row.center,
            kind: PointerDeviceKind.touch,
          ),
        );
      }
    }
    if (widget.press case final label?) {
      final row = _rowOf(label);
      if (row != null) down(row.center, _pointers++);
    }
  }

  /// A tap on the app holds it, or lets it go: the parent decides.
  void _toggle() =>
      widget.onOpenChanged?.call(_interactions.drag.drag.value == null);

  @override
  Widget build(BuildContext context) {
    final theme = ShellTheme.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final size = Size(c.maxWidth, widget.height);
        final cells = _cells(size);
        _held = cells.last;
        final held = _interactions.drag.drag.value != null;
        final quiet = theme.colors.textPrimary.withValues(alpha: 0.07);
        return SizedBox.fromSize(
          size: size,
          child: Stack(
            key: _home,
            clipBehavior: Clip.hardEdge,
            children: [
              for (final cell in cells.take(cells.length - 1))
                Positioned.fromRect(
                  rect: HomeTileMetrics.iconRectIn(cell),
                  child: _Tile(color: quiet),
                ),
              Positioned.fill(
                child: HomeInteractionScope(
                  interactions: _interactions,
                  child: const HomeAppMenuLayer(),
                ),
              ),
              // The held app, lifted over the dim as home's drag layer
              // draws it.
              Positioned.fromRect(
                rect: HomeTileMetrics.iconRectIn(cells.last),
                child: GestureDetector(
                  onTap: _toggle,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: AnimatedScale(
                      scale: held ? 1.06 : 1,
                      duration: const Duration(milliseconds: 150),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                        child: const AppIconImage(iconPath: null),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Home's grid for [size]: four columns, the held app last, in the
  /// bottom row's second cell, so its menu opens above it.
  static List<Rect> _cells(Size size) {
    const inset = 22.0, gap = 22.0;
    final w = (size.width - 2 * inset - 3 * gap) / 4;
    final h = w / HomeTileMetrics.cellAspectRatio;
    final rows = math.max(1, ((size.height - inset) / (h + gap)).floor());
    Rect cell(int col, int row) =>
        Rect.fromLTWH(inset + col * (w + gap), inset + row * (h + gap), w, h);
    return [
      for (var row = 0; row < rows; row++)
        for (var col = 0; col < 4; col++)
          if (!(row == rows - 1 && col == 1)) cell(col, row),
      cell(1, rows - 1),
    ];
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          c.maxWidth * HomeTileMetrics.iconRadiusFraction,
        ),
      ),
    ),
  );
}

/// The provider scope one scene runs under.
Widget menuScope({
  required HomeGridItem app,
  required bool uninstallable,
  required MenuRan ran,
  required Widget child,
}) => ProviderScope(
  overrides: galleryMenuOverrides(
    app: app,
    uninstallable: uninstallable,
    ran: ran,
  ).cast(),
  child: child,
);
