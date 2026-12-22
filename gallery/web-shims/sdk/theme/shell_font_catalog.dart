// WEB SHIM (gallery/build-web.sh): replaces denial_flutter_sdk's
// src/theme/shell_font_catalog.dart in the gallery's web build only. The
// web has no Fontconfig and no dart:ffi: the catalog finds no fonts, as
// the original does when Fontconfig fails. normalizeShellFontFamilies is
// the original's, verbatim.
import 'package:denial_flutter_sdk/tokens.dart';

/// Discovers font families exposed by the same Fontconfig installation used
/// by Denial's Flutter engine. On the web: none.
class ShellFontCatalog {
  const ShellFontCatalog();

  Future<List<String>> discover() async =>
      normalizeShellFontFamilies(const <String>[]);
}

List<String> normalizeShellFontFamilies(Iterable<String> families) {
  final normalized = <String, String>{
    ShellText.systemBarFontFamily.toLowerCase(): ShellText.systemBarFontFamily,
  };
  for (final rawFamily in families) {
    final family = rawFamily.trim();
    if (family.isEmpty ||
        family.length > maximumShellFontFamilyLength ||
        family.runes.any((rune) => rune < 0x20 || rune == 0x7f)) {
      continue;
    }
    normalized.putIfAbsent(family.toLowerCase(), () => family);
  }
  final result = normalized.values.toList(growable: false);
  result.sort((first, second) {
    final folded = first.toLowerCase().compareTo(second.toLowerCase());
    return folded != 0 ? folded : first.compareTo(second);
  });
  return result;
}
