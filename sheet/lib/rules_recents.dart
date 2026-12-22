// Reference › Recents load strip: the shell's real widget, compiled for the
// web and embedded live (Flutter multi-view, one view per host element):
// a Playground, the four fixed states, Do / Avoid and the tokens it reads.
// The Flutter build sits beside the page in flutter/ (see
// recents-load-strip.js); the page's Dark / Light switch drives it.
import 'html.dart';
import 'rules_kit.dart';

/// The page's scripts, after the frame's own.
const List<String> recentsLoadStripJs = [
  'flutter/flutter.js',
  'flutter/build-config.js',
  'recents-load-strip.js',
];

String _view(String id, String component, String label) =>
    '<div class="fview" id="$id" data-component="$component" role="group" aria-label="${esc(label)}"></div>';

String _pic(String html) => '<span class="pstrip">$html</span>';

String _rules() =>
    '''
<div class="dopairs">
${doAvoid(_pic('CPU <b>94%</b> RAM <b class="bad">22.5 GB</b>'), 'Red only on a value past its bad point: CPU or GPU 90 %, RAM 92 %, 80 °C.', _pic('CPU <b class="warn">74%</b>'), 'A warning colour, or the accent, before the bad point.')}
${doAvoid(_pic('CPU <b>19%</b> GPU <b>27%</b>'), 'Names in ink 3, values in ink, tabular figures, on the scrim itself.', _pic('<span class="fill">CPU <b>19%</b></span>'), 'A surface or fill behind the strip; it is not a control until pressed.')}
${doAvoid(_pic('CPU <b>19%</b> GPU <b>27%</b><br>RAM <b>6.3 GB</b> Temp <b>49 °C</b>'), 'Two rows of two when one row does not fit the slot.', _pic('CPU <b>19%</b> GPU <b>2…</b>'), 'Cut or drop a number to keep one row.')}
</div>''';

String _tokens() {
  String item(
    String name,
    String use,
    String path,
    String value, {
    String pic = '',
  }) => labelledItem(
    pic: pic,
    name: name,
    use: esc(use),
    meta: [
      tokenPath(path, full: 'recents.$path'),
      metaLine(unexported(value)),
    ],
  );
  final items = [
    item('Load', 'How the load shows under the card', 'load', 'strip'),
    item('Bad', 'Ink of a value past its bad point', 'bad', '#d2453b'),
    item('Chevron', 'Size of the chevron that opens Tasks', 'chevron', '24'),
    item(
      'Sample blend',
      'A new sample replaces the last at once',
      'sampleBlend',
      '0 ms',
    ),
  ];
  return '<div class="gswatches">${prefixedHeading('Tokens', 'recents')}<div class="gsrow">${items.join()}</div></div>';
}

/// The Recents load strip's page. The Playground is the strip on a stage
/// under a stand-in Recents card, its values behind one folded "Adjust
/// values" (Flutter component `stage-b`; Simon's pick, 22 Dec 2026).
Topic recentsLoadStripTopic() => (
  number: '',
  slug: 'recents-load-strip',
  wide: true,
  attrs: '',
  title: 'Recents load strip',
  said: 'The phone’s load under the Recents card: four numbers, red only past a bad point.',
  body:
      '''
<h3>Playground</h3>
<p>The shell’s own widget, live, under a stand-in Recents card. Adjust values under the stage changes what it shows; tap the strip to press it.</p>
${_view('rls-playground', 'stage-b', 'Recents load strip playground')}
<h3>States</h3>
${_view('rls-states', 'states', 'Recents load strip states')}
<h3>Do / Avoid</h3>
${_rules()}
${_tokens()}
<p class="fine">It also reads the touch body step (type), ink and ink 3 (colors.raw.textPrimary, textTertiary) and the touch unit (space). The recents values are not in the exports yet: from ShellRecentsTokens and this theme’s dart/lib/src/tokens.dart.</p>''',
);
