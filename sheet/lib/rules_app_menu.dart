// Reference › App menu: what a hold on an app's icon on home shows,
// Denial's own HomeAppMenuLayer compiled for the web (gallery/), live on a
// stand-in home: a Playground, the fixed states, Do / Avoid and the tokens
// it reads.
import 'data.dart';
import 'html.dart';
import 'rules_gallery.dart';
import 'rules_kit.dart';

String _pic(String html) => '<span class="pmenu">$html</span>';
const _row = '<i></i>';

String _rules() =>
    '''
<div class="dopairs">
${doAvoid(_pic('<span class="isl">$_row$_row</span><span class="ico"></span>'), 'One island next to the held icon, home dimmed beneath; the icon stays in view.', _pic('<span class="ico"></span><span class="sheet">$_row$_row</span>'), 'A sheet from the screen’s edge, away from the app it belongs to.')}
${doAvoid(_pic('<span class="isl">$_row<i class="bad"></i></span>'), 'Red only on Uninstall, and only once a tap has armed it.', _pic('<span class="isl"><i class="bad"></i><i class="acc"></i></span>'), 'Red, or the accent, on rows that are not destructive.')}
${doAvoid(_pic('<span class="isl">$_row<b></b>$_row</span>'), 'The app’s shortcuts first, at most four, a line, then the shell’s rows.', _pic('<span class="isl"><b></b>$_row$_row</span>'), 'A line with nothing on one side of it.')}
</div>''';

String _tokens() {
  String item(String name, String use, String path, String value) =>
      labelledItem(
        name: name,
        use: esc(use),
        meta: [
          tokenPath(path, full: 'home.holdMenu.$path'),
          metaLine(unexported(value)),
        ],
      );
  final items = [
    item(
      'Width',
      'The menu’s widest; a narrow screen takes less',
      'width',
      '264',
    ),
    item('Row', 'One row’s height', 'row', '52'),
    item(
      'Divider',
      'The band holding the line after the shortcuts',
      'divider',
      '13',
    ),
    item('Padding', 'Rows to the island’s edge, all sides', 'padding', '6'),
    item('Radius', 'The island’s corners, before roundness', 'radius', '26'),
    item(
      'Row radius',
      'A pressed row’s corners, before roundness',
      'rowRadius',
      '18',
    ),
    item(
      'Row text',
      'A row’s words, in the panel’s ink',
      'rowText',
      '16 / 500, height 1.2',
    ),
    item('Press', 'Ink over a pressed row', 'press', '8 %'),
    item('Dim', 'Over home beneath the menu', 'dim', '#000000 at 28 %'),
    item('Open', 'The island growing out of the icon', 'open', '320 ms'),
    item('Fold', 'The island folding back into the icon', 'fold', '200 ms'),
  ];
  return '<div class="gswatches">${prefixedHeading('Tokens', 'home.holdMenu')}<div class="gsrow">${items.join()}</div></div>';
}

/// The App menu's page.
Topic appMenuTopic(SheetData data) => (
  number: '',
  slug: 'app-menu',
  wide: true,
  attrs: '',
  title: 'App menu',
  said: 'What a hold on an app’s icon shows: its shortcuts, then the shell’s rows, in one island over home.',
  body:
      '''
<h3>Playground</h3>
<p class="fine webnote">On the web: the island is its flat panel colour; on the phone it is frosted wallpaper (the web has no backdrop blur).</p>
<p>The shell’s own menu, live, on a stand-in home. Tap Firefox to let go of it or hold it again; Adjust values under the stage changes the app.</p>
${flutterView('am-playground', 'app-menu-stage', 'App menu playground')}
<h3>States</h3>
${flutterView('am-states', 'app-menu-states', 'App menu states')}
<h3>Do / Avoid</h3>
${_rules()}
${_tokens()}
<p class="fine">Acceptance sets none of these yet: they are Denial’s (ShellHoldMenuTokens), not in the exports. The armed Uninstall’s red, ${data.destructive}, is the shell’s AppMenuStyle.destructive (shell.destructive in the exports), not a theme token. Rows read the panel ink (colors.raw.panelText) and the hairline.</p>''',
);
