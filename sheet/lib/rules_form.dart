// Rules cards 01 Type, 02 Spacing and 03 Radius, from the design-language
// theme's export. Drawn 1 CSS px to 1 shell lp.
import 'data.dart';
import 'html.dart';
import 'rules_kit.dart';

// Step, sample, and what it is for (DESIGN-LANGUAGE.md › Type scale).
const _type = [
  ('display', 'Settings', 'One per screen at most'),
  ('heading', 'Display', 'The screen\'s name; letters on keys'),
  (
    'title',
    'Extra dim on the brightness slider',
    'Row titles, options, search',
  ),
  (
    'body',
    'Below the dimmest backlight, the slider dims the picture further',
    'Details, values, labels',
  ),
  ('caption', 'ctrl  alt  esc', 'The shortcut row\'s keys'),
];

/// Every named style outside the type scale whose weight is not one of the
/// theme's two, as `name weight`.
List<String> offScaleWeights(Json theme) {
  final two = {
    obj(theme['weights'])['regular'],
    obj(theme['weights'])['medium'],
  };
  final found = <String>[];
  void check(String name, Object? style) {
    final w = obj(style)['weight'];
    if (w is num && !two.contains(w)) found.add('$name ${w.toInt()}');
  }

  obj(theme['roles']).forEach(check);
  obj(theme['surfaces']).forEach((surface, styles) {
    obj(styles).forEach((name, style) => check('$surface.$name', style));
  });
  return found;
}

/// One type step: its label (name, token, use, numbers), then the sample at
/// the phone's size and at the desk's.
String _typeRow((String, String, String) s, Dl dl) {
  String spec(String input) {
    final t = dl.typeStep(input, s.$1);
    return 'font-size:${n(num_(t['size']))}px;font-weight:${t['weight']};line-height:${t['height']}';
  }

  String nums(String input) {
    final t = dl.typeStep(input, s.$1);
    return '${n(num_(t['size']))} / ${t['weight']} / ${t['height']}';
  }

  final name = '${s.$1[0].toUpperCase()}${s.$1.substring(1)}';
  return '''
<div class="trow">
  <div class="tlabel"><b>$name</b>${tokenPath('touch.type.${s.$1}')}<span>${esc(s.$3)}</span><code class="hex">${nums('touch')} · desk ${nums('pointer')}</code></div>
  <div class="tsamples"><p style="${spec('touch')}">${esc(s.$2)}</p><p class="desk" style="${spec('pointer')}"><small>Desk</small>${esc(s.$2)}</p></div>
</div>''';
}

Topic typeTopic(Dl dl) {
  int sizes(String input) =>
      {for (final s in _type) num_(dl.typeStep(input, s.$1)['size'])}.length;
  final off = offScaleWeights(dl.shell);
  final offWeights = {for (final o in off) o.split(' ').last}.toList()..sort();
  // Grouped by weight: "600: home.label, lock.message".
  final byWeight = [
    for (final w in offWeights)
      '$w: ${off.where((o) => o.endsWith(' $w')).map((o) => o.split(' ').first).join(', ')}',
  ];
  final face = dl.shell['fontFamily'] as String? ?? '';
  final reg = dl.weights['regular'], med = dl.weights['medium'];
  String weight(String name, Object? w, String token, String use) =>
      labelledItem(
        pic: '<span class="aa" style="font-weight:$w">Aa</span>',
        name: '$name $w',
        use: esc(use),
        meta: [tokenPath(token)],
      );
  final weights =
      '''
<div class="gsrow wrow">
  ${weight('Regular', reg, 'weights.regular', 'Details, values, labels')}
  ${weight('Medium', med, 'weights.medium', 'Names you act on')}
  ${labelledItem(pic: '<span class="aa">Aa</span>', name: esc(face.isEmpty ? 'No face named' : face), use: 'The face; this page uses the same file', meta: [tokenPath('fontFamily')])}
</div>''';
  final rule = doAvoid(
    '<span class="pw" style="font-weight:$reg">Aa</span><span class="pw" style="font-weight:$med">Aa</span>',
    'Two weights: $med for names you act on, $reg for the rest.',
    '<span class="pw" style="font-weight:700">Aa</span>',
    offWeights.isEmpty
        ? 'Any other weight.'
        : 'Any other weight. Still in use: ${offWeights.join(', ')}.',
  );
  return ruleTopic(
    '01',
    'Type',
    'Two weights, ${sizes('touch')} sizes on the phone, ${sizes('pointer')} on the desk.',
    '''
$weights
<div class="trows">${_type.map((s) => _typeRow(s, dl)).join()}</div>
<div class="dopairs">$rule</div>
<details class="fold"><summary>Spacing, case and where other weights remain</summary>
<p>Letter spacing 0, sentence case, tabular figures for values that change.</p>
${off.isEmpty ? '' : '<p>Named styles still off the two weights: ${byWeight.map(esc).join('; ')}.</p>'}
<p class="source">From ShellTypeScale, ShellTextRoles and the surfaces\' named styles.</p>
</details>''',
  );
}

const _steps = [
  ('xxs', 'u/8'),
  ('xs', 'u/4'),
  ('s', 'u/2'),
  ('sm', '3u/4'),
  ('m', 'u'),
  ('l', '3u/2'),
  ('xl', '2u'),
];

Topic spacingTopic(Dl dl) {
  return ruleTopic(
    '02',
    'Spacing',
    'One unit u: ${n(dl.step('touch', 'm'))} on the phone, ${n(dl.step('pointer', 'm'))} on the desk. Bars at 2×.',
    '''
<div class="srows">${_steps.map((s) => _stepRow(s, dl)).join()}</div>
${prefixedHeading('Roles', 'touch.space.roles')}
<div class="gsrow rolerow">${_roles.map((r) => _roleItem(r, dl)).join()}</div>
<h3>Rules</h3>
<div class="dopairs">${_spacingRules(dl)}</div>
${_clearSpace(dl)}
<details class="fold"><summary>Why one inset</summary>
<p>Seven steps of one unit u. Nothing else sets a padding, margin or gap. Vertical spacing follows the same inset as horizontal: content sits u from every edge of its group, top and bottom as at the sides. An inset is never smaller than the gap between siblings, and groups are u apart.</p>
<p class="source">From ShellSpaceScale; the drawing is laid out with the same values.</p>
</details>''',
  );
}

/// One step: name, token, factor and numbers, then its length drawn at 2×
/// for the phone and the desk.
String _stepRow((String, String) s, Dl dl) {
  final t = dl.step('touch', s.$1), p = dl.step('pointer', s.$1);
  return '''
<div class="srow"><div class="tlabel"><b>sp-${s.$1}</b>${tokenPath('touch.space.steps.${s.$1}')}<code class="hex">${s.$2} = ${n(t)} · desk ${n(p)}</code></div>
<div class="sbars"><i class="bar" style="width:${n(2 * t)}px"></i><i class="bar p" style="width:${n(2 * p)}px"></i></div></div>''';
}

// Role and what it spaces (DESIGN-LANGUAGE.md › Spacing, Roles).
const _roles = [
  ('inset', 'Content to its group\'s edge'),
  ('edge', 'Page to the window\'s side'),
  ('gapGroup', 'Group to group'),
  ('labelAbove', 'Group to the next label'),
  ('labelBelow', 'Label to its group'),
  ('pageTop', 'Under a bar or search'),
  ('gapControl', 'Words to the control under them'),
  ('gapGlyph', 'Glyph or value to its words'),
  ('gapLine', 'Title to its detail line'),
  ('panelPad', 'A floating panel\'s top and bottom'),
];

// The heading carries the prefix (touch.space.roles); the name is the key.
String _roleItem((String, String) r, Dl dl) => labelledItem(
  name: '<span title="touch.space.roles.${r.$1}">${r.$1}</span>',
  use: esc(r.$2),
  meta: [
    metaLine(
      '${n(dl.role('touch', r.$1))} · desk ${n(dl.role('pointer', r.$1))}',
    ),
  ],
);

/// The five spacing rules as Do / Avoid pairs with small schematic pictures.
String _spacingRules(Dl dl) {
  double row(String i) => dl.size('switchHeight', i) + 2 * dl.role(i, 'inset');
  String hl(String i) => n1(2 * dl.highlightInset(i));
  const box = '<span class="sg"><i class="sl"></i></span>';
  const tight = '<span class="sg tight"><i class="sl"></i></span>';
  return [
    doAvoid(
      box,
      'One inset on all four sides: top and bottom as at the sides.',
      tight,
      'Content tighter at the top than at the sides.',
    ),
    doAvoid(
      '<span class="sg rows"><i class="sl"></i><i class="sl two"></i></span>',
      'Rows grow from their content; at least ${n1(row('touch'))} (desk ${n1(row('pointer'))}).',
      '<span class="sg rows fixed"><i class="sl"></i><i class="sl two"></i></span>',
      'A fixed row height that squeezes two lines.',
    ),
    doAvoid(
      '<span class="sstack"><span class="sg"><i class="sl"></i></span><span class="sg"><i class="sl"></i></span></span>',
      'Groups u apart, never more than their inset.',
      '<span class="sstack far"><span class="sg"><i class="sl"></i></span><span class="sg"><i class="sl"></i></span></span>',
      'A gap between groups larger than the inset.',
    ),
    doAvoid(
      '<span class="slabel"><i class="sk"></i><i class="sg"></i></span>',
      'A label four times nearer its group: 2u above, u/2 below.',
      '<span class="slabel mid"><i class="sk"></i><i class="sg"></i></span>',
      'A label halfway between two groups.',
    ),
    doAvoid(
      '<span class="spills"><i></i><i></i></span>',
      'A highlight is a pill u/4 in; neighbours leave ${hl('touch')} (desk ${hl('pointer')}).',
      '<span class="spills full"><i></i><i></i></span>',
      'A highlight that fills its row, so two touch.',
    ),
  ].join();
}

/// The Appearance group drawn with the touch tokens, its clear space marked.
/// Not a render: the real Settings stills are in 09.
String _clearSpace(Dl dl) {
  String v(String role) => n(dl.role('touch', role));
  final inset = dl.role('touch', 'inset');
  return '''
<figure class="clear" style="--seg:${n(dl.size('segment', 'touch'))}px">
  <div class="cgrp prev"><div class="crow"><span class="ct">Brightness</span><span class="cv">37 %</span></div></div>
  <p class="clbl">Appearance<i class="band above"><em>label above ${v('labelAbove')}</em></i><i class="band below"><em>below ${v('labelBelow')}</em></i></p>
  <div class="cgrp">
    <div class="crow seg"><i class="band t"><em>inset ${v('inset')}</em></i><i class="band l"><em>${v('inset')}</em></i>
      <div class="segctl"><span class="on">Dark</span><span>Light</span><span>No preference</span></div>
      <i class="band b"><em>2 × inset ${n(2 * inset)}</em></i></div>
    <div class="crow"><i class="band t"></i>
      <div class="ctext"><span class="ct">Schedule</span><small>Dark until sunrise, 7:12 AM</small></div><span class="cv">Sunset to sunrise</span>
      <i class="band b"><em>inset ${v('inset')}</em></i></div>
  </div>
  <figcaption>Drawn with the touch tokens, not measured from a render.</figcaption>
</figure>''';
}

Topic radiusTopic(Dl dl) {
  final r = dl.radius('touch', 'base'), rp = dl.radius('pointer', 'base');
  final rn = dl.radius('touch', 'nested'), rnp = dl.radius('pointer', 'nested');
  final hl = dl.radius('touch', 'highlight'),
      hlp = dl.radius('pointer', 'highlight');
  final u = dl.step('touch', 'm');
  final raw = obj(obj(dl.shell['radii'])['raw']);
  final roundness = num_(dl.data.user['interfaceCornerRadiusScale']);
  // Each shape: drawn size, radius, name, token, a few words, value.
  String shape(
    num w,
    num h,
    num rad,
    String name,
    String token,
    String said,
    String value, [
    String inner = '',
  ]) => labelledItem(
    cls: 'rshape',
    pic:
        '<div class="sbox"><div class="shape" style="width:${n(w)}px;height:${n(h)}px;border-radius:${n(rad)}px">$inner</div></div>',
    name: name,
    use: esc(said),
    meta: [
      token.isEmpty
          ? '<code class="tok">no token: a rule</code>'
          : tokenPath(token),
      metaLine(value),
    ],
  );
  final share = n(num_(raw['nestedShare']));
  final nestPic =
      '<i class="nest" style="inset:${n(u)}px;border-radius:${n(rn)}px"></i>';
  final flatPic =
      '<i class="nest" style="inset:${n(u)}px;border-radius:${n(r)}px"></i>';
  return ruleTopic(
    '03',
    'Radius',
    'One base R; every corner derives from it.',
    '''
<div class="gsrow shapes2">
  ${shape(160, 96, r, 'R', 'touch.radius.base', 'Touch groups, menus, dialogs', n1(r))}
  ${shape(120, 72, rp, 'R/2', 'pointer.radius.base', 'The same at pointer size; desk windows', n1(rp))}
  ${shape(160, 96, r, 'Nested', 'touch.radius.nested', 'A shape set into a container', '$share × R = ${n1(rn)} · desk ${n1(rnp)}', nestPic)}
  ${shape(160, 96, hl, 'Highlight', 'touch.radius.highlight', 'A highlight pill: max(R − hl, nested)', '${n1(hl)} · desk ${n1(hlp)}')}
  ${shape(116, 68, 34, 'Full', '', 'Switch, search field, thumb, gesture pill', 'height / 2')}
</div>
<div class="dopairs">${doAvoid('<span class="rpic"><span class="shape" style="width:160px;height:96px;border-radius:${n(r)}px">$nestPic</span></span>', 'A shape inside a container takes $share of its corner.', '<span class="rpic"><span class="shape" style="width:160px;height:96px;border-radius:${n(r)}px">$flatPic</span></span>', 'The same radius inside as outside, or a literal radius.')}</div>
<details class="fold"><summary>How R is made</summary>
<p>R = ${n(num_(raw['base']))} × roundness. At your roundness ${n(roundness)}, R = ${n1(r)}. Every corner is R, R/2, $share of its container, or fully round.</p>
<p class="source">From ShellRadiusScale (touch and pointer).</p>
</details>''',
    wide: true,
  );
}
