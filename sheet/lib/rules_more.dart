// Rules cards 05 Icons, 06 Motion, 07 Themes and 08 Do not.
import 'data.dart';
import 'html.dart';
import 'rules_glyphs.dart';
import 'rules_kit.dart';

String glyph(String name, {String cls = 'ig'}) =>
    '<svg class="$cls" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" '
    'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${lucide[name] ?? ''}</svg>';

String _osk(String name) {
  final parts = oskGlyphs[name]!.map((p) {
    final fill = p.$2 ? 'var(--accent)' : 'none';
    final stroke = p.$2 ? 'var(--accent)' : 'currentColor';
    return '<path d="${p.$1}" fill="$fill" stroke="$stroke"/>';
  }).join();
  return '<svg class="kg" viewBox="0 0 24 24" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">$parts</svg>';
}

const _icons = [
  'wifi',
  'bluetooth',
  'sun',
  'power',
  'lock',
  'bell',
  'palette',
  'puzzle',
  'search',
  'chevron-right',
  'arrow-left',
  'info',
];

Topic iconsTopic(Dl dl) {
  const k = 8, s = 24 * k;
  final grid = StringBuffer();
  for (var i = 0; i <= 24; i++) {
    grid.write(
      '<line x1="${i * k}" y1="0" x2="${i * k}" y2="$s"/><line x1="0" y1="${i * k}" x2="$s" y2="${i * k}"/>',
    );
  }
  final big =
      '<svg class="igrid" width="$s" height="$s" viewBox="0 0 $s $s"><g class="gl">$grid</g>'
      '<rect class="key" x="${2 * k}" y="${2 * k}" width="${20 * k}" height="${20 * k}"/>'
      '<g transform="scale($k)" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">${lucide['sun']}</g></svg>';
  // A row of glyphs, labelled like every item: name, token, use, value.
  String row(String name, String input, String said) {
    final size = dl.size('glyph', input);
    return '<div class="srow"><div class="tlabel"><b>$name</b>${tokenPath('sizes.glyph.${input}Lp')}<span>$said</span><code class="hex">${n(size)} lp</code></div>'
        '<div class="irow">${_icons.map((g) => '<span style="width:${n(size)}px;height:${n(size)}px">${glyph(g)}</span>').join()}</div></div>';
  }

  final keys = oskGlyphs.keys
      .map((g) => '<span class="ikey">${_osk(g)}<small>$g</small></span>')
      .join();
  final on = '<span class="ikey">${_osk('Shift, on')}</span>';
  final filledAtRest =
      '<span class="ikey"><svg class="kg" viewBox="0 0 24 24" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'
      '<path d="${oskGlyphs['Shift']!.first.$1}" fill="currentColor" stroke="currentColor"/></svg></span>';
  final plate = '<span class="iplate">${glyph('wifi')}</span>';
  final bare =
      '<span class="ibare">${glyph('wifi')}<small>Wi-Fi</small></span>';
  return ruleTopic('05', 'Icons', 'One outline family on a 24 grid.', '''
<div class="icons">$big<div class="icol srows">
${row('Phone', 'touch', 'Rows on the phone, ink 2')}
${row('Desk', 'pointer', 'Rows on the desk, ink 2')}
<div class="srow"><div class="tlabel"><b>Keys</b><code class="tok">osk_glyphs.dart</code><span>The keyboard\'s own glyphs</span><code class="hex">${unexported('24')} lp</code></div><div class="keys">$keys</div></div>
</div></div>
<div class="dopairs">
${doAvoid(bare, 'A bare glyph in ink 2, with a word where it would need a key.', plate, 'A plate or disc behind a glyph.')}
${doAvoid(on, 'Fill a glyph only for a state that is on, in the accent.', filledAtRest, 'A filled glyph for a state that is off.')}
</div>
<details class="fold"><summary>Stroke, keyline and stand-ins</summary>
<p>Stroke ${unexported('1.75')} units, round caps and joins, 2-unit keyline, no plates. Keys draw their glyph at ${unexported('24')} lp, at most 0.68 of the key’s height. The keyboard draws its glyphs in code (osk_glyphs.dart, copied here); lucide stands in for the rest.</p>
<p class="source">Glyph sizes from denial_look (sizes.glyph); stroke and key size from osk_glyphs.dart, not exported.</p>
</details>''');
}

String _durations(Dl dl) {
  final m = dl.motion;
  int ms(String k) => num_(m[k]).round();
  // Bars are shares of the longest duration, so they fit any width.
  final longest = ms('structural');
  String pct(int w) => '${n(w / longest * 100)}%';
  String bar(int w, {bool ghost = false}) =>
      '<i class="mbar${ghost ? ' ghost' : ''}" style="width:${pct(w)}"></i>';
  // Name, token, use, value, bar.
  final rows = [
    (
      'Press',
      'motion.pressHold',
      'Press fills: at once, shown at least this long',
      '0 in, ≥ ${ms('pressHold')} ms',
      bar(ms('pressHold'), ghost: true),
    ),
    (
      'Micro',
      'motion.microIn',
      'A balloon on a key, in and out',
      '${ms('microIn')} / ${ms('microOut')} ms',
      '${bar(ms('microIn'))}${bar(ms('microOut'), ghost: true)}',
    ),
    (
      'Quick',
      'motion.quick',
      'Pointer menu, scrim, page beside the list',
      '${ms('quick')} ms',
      bar(ms('quick')),
    ),
    (
      'Settle',
      'motion.settle',
      'What closes or returns',
      '${ms('settle')} ms',
      bar(ms('settle')),
    ),
    (
      'Structural',
      'motion.structural',
      'In and back: out by ${unexported('30 %')}, in from ${unexported('20 %')}',
      '${ms('structural')} ms',
      '<span class="axis" style="width:100%"><i class="out" style="width:30%"></i><i class="in" style="left:20%;width:80%"></i></span>',
    ),
  ];
  return '<div class="srows">${rows.map((r) => '<div class="srow"><div class="tlabel"><b>${r.$1}</b>${tokenPath(r.$2)}<span>${r.$3}</span><code class="hex">${r.$4}</code></div><div class="mviz">${r.$5}</div></div>').join()}</div>';
}

String _spring(Dl dl) {
  final sp = dl.spring;
  final frames = (sp['frames60'] as List)
      .map((v) => (v as num).toDouble())
      .toList();
  const w = 420.0, h = 150.0;
  final total = (frames.length - 1) * 1000 / 60;
  double x(num at) => at / total * w;
  final pts = [
    for (var i = 0; i < frames.length; i++)
      '${n1(x(i * 1000 / 60))},${n1(h - frames[i] * (h - 20))}',
  ].join(' ');
  String mark(num t, String label) =>
      '<line x1="${n1(x(t))}" y1="0" x2="${n1(x(t))}" y2="$h"/><text x="${n1(x(t) + 4)}" y="${h - 4}">$label</text>';
  final t90 = num_(sp['ms90']), t99 = num_(sp['ms99']);
  return '<svg class="spring" viewBox="0 0 $w ${h + 4}" width="$w" height="${h + 4}"><g class="marks">'
      '${mark(t90, '90 % ${n(t90)} ms')}${mark(t99, '99 % ${n(t99)}')}</g><polyline points="$pts"/></svg>';
}

// Curve and what it moves (DESIGN-LANGUAGE.md › Motion).
const _curveUse = {
  'emphasized': 'Leaves and arrives',
  'decelerate': 'Enters',
  'accelerate': 'Leaves for good',
  'standard': 'Small state changes',
};

String _curve(String name, Json c) {
  final a = num_(c['a']), b = num_(c['b']), cc = num_(c['c']), d = num_(c['d']);
  return labelledItem(
    cls: 'bez',
    pic:
        '<svg width="72" height="72" viewBox="-0.1 -0.1 1.2 1.2"><path d="M0 1 C${n(a)} ${n(1 - b)} ${n(cc)} ${n(1 - d)} 1 0"/></svg>',
    name: '${name[0].toUpperCase()}${name.substring(1)}',
    use: _curveUse[name] ?? '',
    meta: [
      tokenPath(name, full: 'curves.$name'),
      metaLine('${n(a)}, ${n(b)}, ${n(cc)}, ${n(d)}'),
    ],
  );
}

Topic motionTopic(Dl dl) {
  final sp = dl.spring, curves = dl.data.curves;
  return ruleTopic(
    '06',
    'Motion',
    'Five durations, one spring. No idle motion.',
    '''
${_durations(dl)}
${labelledItem(cls: 'spr', pic: _spring(dl), name: 'Spring', use: 'Switch, segmented slab, a touch menu opening, a released edge pull; no overshoot', meta: [tokenPath('motion.spring'), metaLine('Motion.snappy · k ${n(num_(sp['stiffness']))}, c ${n(num_(sp['damping']))}, ζ ${sp['zeta']} · 90 % at ${n(num_(sp['ms90']))} ms, 99 % at ${n(num_(sp['ms99']))} ms')])}
${prefixedHeading('Curves', 'curves')}
<div class="gsrow bezs">${['emphasized', 'decelerate', 'accelerate', 'standard'].map((k) => _curve(k, obj(curves[k]))).join()}</div>
<div class="dopairs">${doAvoid('<span class="mfollow"><i></i></span>', 'What the finger holds follows it 1:1, then settles on the spring.', '<span class="mloop"><i></i><i></i><i></i></span>', 'Idle motion, or effects with no state behind them.')}</div>
<details class="fold"><summary>Reduced motion and sampling</summary>
<p>Motion answers a finger, then settles. With Denial’s duration scale at 0 every move ends at once; finger-following still follows. The spring curve is sampled at 60 frames a second.</p>
<p class="source">From ShellMotionScale and Motion; spring sampled with Flutter’s SpringSimulation.</p>
</details>''',
  );
}

String _themeSaid(Json t) {
  final s = obj(t['states']);
  final m = obj(t['motion']);
  return [
    s['opaqueTiers'] == true ? 'opaque tiers' : 'see-through tiers',
    s['accentFills'] == true ? 'accent fills' : 'the accent only on what is on',
    m['liquid'] == true ? 'liquid effects' : 'no effects',
  ].join(', ');
}

Topic themesTopic(Dl dl) {
  final rowFloor = num_(obj(obj(dl.app['space'])['rowFloor'])['touchLp']);
  final figs = [SheetData.shown].map((id) {
    final t = dl.data.shellTheme(id);
    final tiers = obj(obj(obj(t['colors'])['dark'])['tiers']);
    final r = num_(obj(obj(t['touch'])['radius'])['base']);
    final bands = [
      'ground',
      'tier1',
      'tier2',
    ].map((k) => '<i style="background:${tiers[k]}"></i>').join();
    // Component rule 3: the theme's R, scaled from a row to the square.
    return labelledItem(
      cls: 'thfig',
      pic:
          '<span class="tsw" style="border-radius:${n1(r * 96 / rowFloor)}px">$bands</span>',
      name: esc(themeName(id)),
      use: esc(_themeSaid(t)),
      meta: [
        tokenPath('colors.dark.tiers'),
        metaLine(
          '${tiers['ground']} · ${tiers['tier1']} · ${tiers['tier2']} · R ${n1(r)}',
        ),
      ],
    );
  }).join();
  String list(String title, List<String> items) =>
      '<div class="tlist"><h3>$title</h3><ul>${items.map((i) => '<li>${esc(i)}</li>').join()}</ul></div>';
  return ruleTopic(
    '07',
    'Themes',
    'A theme decides the look; your choices hold over any theme.',
    '''
<div class="throw">$figs
${list('The theme decides', ['Neutrals, dark and light (both required)', 'Face, type scale, the two weights', 'Unit and spacing roles; R’s base', 'Elevation, highlight shape, icons, motion', 'Component shapes; the top bar’s strip and cards', 'Its own options (Denial: glass)', 'A suggested accent'])}
${list('You keep', ['Dark, light or no preference', 'The accent (the floor holds against the theme’s tier 2)', 'Roundness (scales the theme’s R)', 'App size; a font, if picked', 'The animation duration scale'])}
</div>
<details class="fold"><summary>The default theme and the picker</summary>
<p>Upstream’s look stays the default theme; this language is the theme Acceptance (id design-language in the code). The picker is a choice list: a swatch of each theme’s surfaces, its name, where it comes from, and a check.</p>
<p class="source">Swatch: the theme’s dark ground, tier 1 and tier 2 from ShellColorScheme, cornered with its own R. Only the Acceptance theme is shown.</p>
</details>''',
    wide: true,
  );
}

const _dont = [
  (
    'Accent as a large fill',
    'T6',
    '<div class="dn-tiles"><i class="lav"><b>Wi-Fi</b><small>vrackie</small></i><i class="lav"><b>Bluetooth</b><small>On</small></i></div>',
  ),
  (
    'Caps accent labels and icon plates',
    'T11',
    '<div class="dn-grp"><b class="caps">CONNECTIONS</b><div class="dn-row"><i class="plate">@wifi</i><span>Wi-Fi</span></div></div>',
  ),
  (
    'Outline and shadow on cards in flow',
    'T10',
    '<div class="dn-card">Display<small>Brightness, appearance</small></div>',
  ),
  (
    'Bold everywhere',
    'T1',
    '<div class="dn-bold"><b>10:47 AM</b><b>Monday 14 December</b><b>Mobile data</b></div>',
  ),
  (
    'Content tighter at the top than at the sides',
    'review',
    '<div class="dn-tight"><i class="slab">Dark</i><i>Light</i><i>No preference</i></div>',
  ),
  (
    'A saturated corporate blue',
    'taste',
    '<div class="dn-blue"><i class="pill"></i><b>Undo</b></div>',
  ),
  (
    'A divider between every row',
    'T10',
    '<div class="dn-grp"><div class="dn-row">Screen timeout</div><hr><div class="dn-row">Refresh rate</div><hr><div class="dn-row">App size</div></div>',
  ),
  (
    'Two-tone clock, glass rims, liquid pours',
    'T3, T5, T12',
    '<div class="dn-clock"><b>10:</b><b class="dim">47</b></div>',
  ),
];

Topic dontTopic() => ruleTopic(
  '08',
  'Do not',
  'Each drawn as upstream does it.',
  '<div class="donts">${_dont.map((d) => '<figure class="dont"><div class="dn">${d.$3.replaceAll('@wifi', glyph('wifi'))}<i class="x"></i></div>'
          '<figcaption><span><b class="avoidk">Avoid</b> ${d.$1}</span><small>${d.$2}</small></figcaption></figure>').join()}</div>'
      '<details class="fold"><summary>Where these come from</summary><p>From the design audit of 18 Dec 2026 (its T numbers) and Simon’s review. '
      'Card 10 checks the same rules against this theme’s tokens.</p></details>',
  wide: true,
);
