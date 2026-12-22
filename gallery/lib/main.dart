// Denial component gallery: real shell widgets, compiled for the web, in the
// design-language (Acceptance) theme. Scratch, not part of the fork.
//
// Standalone (index.html): the gallery page. Embedded in a docs page
// (multi-view, no implicit view): one view per host element.
import 'package:flutter/widgets.dart';

import 'embed/embed_app.dart';
import 'gallery/gallery_shell.dart';

void main() {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  if (binding.platformDispatcher.implicitView != null) {
    runApp(const GalleryApp());
    return;
  }
  installAppearanceHook();
  runWidget(const EmbedApp());
}
