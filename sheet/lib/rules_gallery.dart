// What every live component page shares: the Flutter scripts and the host
// element a component's view grows in (gallery/, sheet/assets/gallery.js).
import 'html.dart';

/// The scripts a page with live components loads, after the frame's own.
const List<String> galleryJs = [
  'flutter/flutter.js',
  'flutter/build-config.js',
  'gallery.js',
];

/// The host of one Flutter view: [component] names what it shows
/// (gallery/lib/embed/embed_app.dart); the view is its content's height.
String flutterView(String id, String component, String label) =>
    '<div class="fview" id="$id" data-component="$component" role="group" aria-label="${esc(label)}"></div>';
