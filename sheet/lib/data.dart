// The exported inputs the sheet is built from, read once.
import 'dart:convert';
import 'dart:io';

typedef Json = Map<String, dynamic>;

Json _read(String path) => File(path).existsSync()
    ? jsonDecode(File(path).readAsStringSync()) as Json
    : <String, dynamic>{};

Json obj(Object? value) => (value as Map?)?.cast<String, dynamic>() ?? {};

List<Json> list(Object? value) =>
    ((value as List?) ?? const []).map(obj).toList();

double num_(Object? value) => (value as num?)?.toDouble() ?? double.nan;

class SheetData {
  SheetData(this.dir, {this.base = ''})
    : shell = _read('$dir/shell-tokens.json'),
      apps = _read('$dir/app-tokens.json'),
      renders = _read('$dir/renders/index.json'),
      stills = _read('$dir/stills/index.json'),
      provenance = _read('$dir/provenance.json');

  final String dir;

  /// Where the page loads its data from (exports, renders, stills, fonts):
  /// a URL ending in `/`, or empty for files beside the page.
  final String base;

  /// The shell's themes (`ShellDesignTokens`), from the Dart export.
  final Json shell;

  /// The apps' themes (`denial_look::Theme`), from the Rust export.
  final Json apps;

  /// Flutter renders of the shell's widgets: name to size and component.
  final Json renders;

  /// GPUI stills of Settings: name to size and page.
  final Json stills;

  /// Where each input came from: repositories, commits, time, tools.
  final Json provenance;

  /// The one theme the page shows: the sheet documents the design language,
  /// not a comparison. The others stay in the exports (and their goldens).
  static const shown = 'design-language';

  /// Whether a render or still name (`part--theme--appearance`) is of
  /// [shown].
  static bool isShown(String name) => name.contains('--$shown--');

  /// Theme ids in the shell catalog's order, Denial's first.
  List<String> get ids =>
      list(shell['themes']).map((t) => t['id'] as String).toList();

  Json shellTheme(String id) =>
      list(shell['themes']).firstWhere((t) => t['id'] == id, orElse: () => {});

  Json appTheme(String id) =>
      list(apps['themes']).firstWhere((t) => t['id'] == id, orElse: () => {});

  Json get curves => obj(shell['curves']);

  Json get user => obj(shell['user']);

  /// The shell's own colour for a destructive action (the armed Uninstall),
  /// which no theme token holds: exported from AppMenuStyle.destructive.
  String get destructive {
    final hex = obj(shell['shell'])['destructive'];
    if (hex is! String) {
      throw StateError('shell-tokens.json has no shell.destructive');
    }
    return hex;
  }

  /// The renders of [component], by theme then appearance.
  String? render(String component, String theme, String appearance) {
    final name = '$component--$theme--$appearance';
    return renders.containsKey(name) ? name : null;
  }

  Json renderInfo(String name) => obj(renders[name]);

  Json stillInfo(String name) => obj(stills[name]);

  String source(String repo) =>
      obj(provenance[repo])['short'] as String? ?? '?';
}
