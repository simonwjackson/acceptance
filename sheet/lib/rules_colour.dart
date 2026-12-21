// Rules card 04 Colour, in the Geist-style form: one line under the title,
// then the swatches (name, token, a few words), the contrast they reach,
// the accent as Do / Avoid pairs, and every preset. The floor's long
// explanation sits in a fold. Every value is read from the exports.
import 'color.dart';
import 'data.dart';
import 'html.dart';
import 'sections_colour.dart' show chromaCap;
import 'rules_kit.dart';

/// A chroma over the spec's cap, compared as the sheet writes it (two decimals).
bool _over(num chroma) => (chroma * 100).round() / 100 > chromaCap;

String _swatches(Dl dl, String scheme) {
  final t = dl.tiers(scheme), raw = dl.raw(scheme);
  final base = 'colors.$scheme';
  final cells = [
    ('Ground', t['ground'], '$base.tiers.ground', 'Window and sheet'),
    ('Tier 1', t['tier1'], '$base.tiers.tier1', 'Groups; keys that act'),
    ('Tier 2', t['tier2'], '$base.tiers.tier2', 'Controls; pressed'),
    (
      'Panel',
      dl.panelBottom(scheme),
      '$base.panelGradient',
      'Floating panels, bottom',
    ),
    ('Ink', raw['textPrimary'], '$base.raw.textPrimary', 'Text'),
    (
      'Ink 2',
      raw['textSecondary'],
      '$base.raw.textSecondary',
      'Glyphs, values',
    ),
    ('Ink 3', raw['textTertiary'], '$base.raw.textTertiary', 'Details, labels'),
  ];
  // The heading carries the shared prefix; each item shows the rest.
  final items = cells.map(
    (c) => labelledItem(
      pic: '<i style="background:${c.$2}"></i>',
      name: c.$1,
      use: esc(c.$4),
      meta: [
        tokenPath(c.$3.substring(base.length + 1), full: c.$3),
        metaLine('${c.$2}'),
      ],
    ),
  );
  return '<div class="gswatches">${prefixedHeading(scheme == 'dark' ? 'Dark' : 'Light', base)}<div class="gsrow">${items.join()}</div></div>';
}

String _matrix(Dl dl, String scheme) {
  final t = dl.tiers(scheme), raw = dl.raw(scheme);
  final you = dl.accents(scheme).first;
  final bgs = [
    t['ground'],
    t['tier1'],
    t['tier2'],
    dl.panelBottom(scheme),
  ].map((h) => Rgba.hex(h as String)).toList();
  final fgs = [
    ('Ink', raw['textPrimary'] as String),
    ('Ink 2', raw['textSecondary'] as String),
    ('Ink 3', raw['textTertiary'] as String),
    ('Accent', you['accent'] as String),
  ];
  final rows = fgs.map((f) {
    final cells = bgs.map((b) {
      final r = contrast(Rgba.hex(f.$2), b);
      return '<td class="${r >= dl.floor ? '' : 'low'}">${r.toStringAsFixed(1)}</td>';
    }).join();
    return '<tr><td><i class="dot" style="background:${f.$2}"></i>${f.$1}</td>$cells</tr>';
  }).join();
  return '''
<div class="tablewrap appearance" data-appearance="$scheme"><table class="ratios">
<tr><th>Contrast, ${scheme == 'dark' ? 'dark' : 'light'}</th><th>Ground</th><th>Tier 1</th><th>Tier 2</th><th>Panel</th></tr>
$rows
<tr><td><i class="dot" style="background:${you['onAccent']}"></i>Knob on accent</td><td colspan="4">${n1(num_(you['onAccentContrast']))} (${you['onAccent']})</td></tr>
<tr><td><i class="dot" style="background:#d2453b"></i>White on destructive</td><td colspan="4">${contrast(Rgba.hex('#ffffff'), Rgba.hex('#d2453b')).toStringAsFixed(1)} on ${unexported('#d2453b')}</td></tr>
</table></div>''';
}

String _presets(Dl dl, String scheme) {
  final shell = dl.accents(scheme).skip(1).toList();
  final app = dl.appAccents(scheme).skip(1).toList();
  final items = [
    for (var i = 0; i < shell.length; i++)
      (shell[i], i < app.length ? num_(app[i]['chroma']) : double.nan),
  ];
  final cells = items.map((p) {
    final a = p.$1;
    final moved = a['moved'] == true ? ', from ${a['chosen']}' : '';
    return labelledItem(
      cls: 'preset${_over(p.$2) ? ' strong' : ''}',
      pic: '<i style="background:${a['accent']}"></i>',
      name: esc(a['name']),
      meta: [
        metaLine('${a['accent']}'),
        metaLine(
          '${n1(num_(a['onTier2']))} on tier 2 · knob ${n1(num_(a['onAccentContrast']))} · chroma ${p.$2.toStringAsFixed(2)}${esc(moved)}',
        ),
      ],
    );
  }).join();
  return '<div class="presets appearance" data-appearance="$scheme">$cells</div>';
}

String _overNames(Dl dl) {
  final app = dl.appAccents('dark').skip(1);
  return app
      .where((a) => _over(num_(a['chroma'])))
      .map((a) => a['name'])
      .join(', ');
}

/// The accent as Do / Avoid pairs, each with a small picture.
String _accentRules(Dl dl) {
  const pair = doAvoid;
  const tile = '<span class="ptile">Wi-Fi</span>';
  return '''
<div class="dopairs">
${pair('<span class="miniswitch"><i></i></span>', 'Accent on a switch that is on; knob in onAccent.', '<span class="ptile fill">Wi-Fi</span>', 'Accent as a fill on a tile or a slab.')}
${pair('<span class="pundo">Undo</span>', 'Accent text for the one recovery action, ${dl.weights['medium']}.', '<span class="prow sel">Display</span>', 'Accent for a selected row; selection is tier 2.')}
${pair('$tile<span class="pglyph"></span>', 'A tile that is on keeps its tier; only its glyph takes the accent.', '<span class="pbar"><i></i></span>', 'Accent in a slider or progress fill; levels are ink.')}
</div>''';
}

/// Colour as a card on the one-page sheet.
String colourCard(Dl dl) {
  final t = colourTopic(dl);
  return ruleCard(t.number, t.title, t.said, t.body, wide: true);
}

/// Colour's content: shared by the card and the Colour page.
Topic colourTopic(Dl dl) => (
  number: '04',
  slug: 'colour',
  title: 'Colour',
  said: 'Cool neutrals, opaque. The accent marks only what is on.',
  body:
      '''
${_swatches(dl, 'dark')}${_swatches(dl, 'light')}
${_matrix(dl, 'dark')}${_matrix(dl, 'light')}
<h3>Accent</h3>
${_accentRules(dl)}
<h3>Presets in Settings</h3>
${_presets(dl, 'dark')}${_presets(dl, 'light')}
<details class="fold"><summary>The contrast floor</summary>
<p>The accent must reach ${n(dl.floor)} : 1 on tier 2, the lightest surface under it, and its knob ${n(dl.floor)} : 1 on the accent. A colour under the floor keeps its hue and moves in tone until it passes. Presets sit at one tone with chroma at most $chromaCap; a preset marked “over the cap” is stronger (${_overNames(dl)}). The accent also fills Shift’s arrow while Shift is on, and draws the focused window’s border (Denial draws it). Your accent: ${dl.accents('dark').first['chosen']}. The page’s Dark / Light switch picks which contrast table and presets show.</p>
<p class="source">From ShellColorScheme, ShellAccentRule and Settings’ ACCENTS (chroma from denial_look). Contrast computed here from the exported hex values.</p>
</details>''',
);
