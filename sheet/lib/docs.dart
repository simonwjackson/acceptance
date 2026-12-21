// The documentation layout (modelled on vercel.com/geist): a top bar, a
// side navigation grouped by topic, and one topic per page in a content
// column of fixed width. Under 900 wide the navigation folds behind a menu
// button in the top bar. Topics not yet moved to their own page link to
// their card on the one-page sheet (sheet.html), so every topic stays
// reachable.
import 'data.dart';
import 'html.dart';
import 'page.dart';
import 'rules_colour.dart';
import 'rules_kit.dart';

typedef NavItem = ({String title, String slug, String sheetAnchor});

const List<(String, List<NavItem>)> nav = [
  (
    'Foundations',
    [
      (title: 'Introduction', slug: 'index', sheetAnchor: ''),
      (title: 'Type', slug: 'type', sheetAnchor: 'type'),
      (title: 'Spacing', slug: 'spacing', sheetAnchor: 'spacing'),
      (title: 'Radius', slug: 'radius', sheetAnchor: 'radius'),
      (title: 'Colour', slug: 'colour', sheetAnchor: 'colour'),
      (title: 'Icons', slug: 'icons', sheetAnchor: 'icons'),
      (title: 'Motion', slug: 'motion', sheetAnchor: 'motion'),
    ],
  ),
  (
    'Theme',
    [
      (title: 'Themes', slug: 'themes', sheetAnchor: 'themes'),
      (title: 'Do not', slug: 'do-not', sheetAnchor: 'do-not'),
      (title: 'Rules checked', slug: 'rules', sheetAnchor: 'rules'),
      (title: 'Glass guide', slug: 'glass', sheetAnchor: 'glass'),
    ],
  ),
  (
    'Reference',
    [
      (title: 'Components', slug: 'components', sheetAnchor: 'components'),
      (title: 'Tokens', slug: 'tokens', sheetAnchor: 'token-ref'),
    ],
  ),
];

/// The pages built so far, by slug. Every other topic links to the sheet.
final Map<String, Topic Function(Dl)> topicPages = {'colour': colourTopic};

String _href(NavItem i) {
  if (i.slug == 'index') return 'index.html';
  if (topicPages.containsKey(i.slug)) return '${i.slug}.html';
  return 'sheet.html#${i.sheetAnchor}';
}

String _nav(String current) => nav.map((g) {
  final items = g.$2.map((i) {
    final on = i.slug == current;
    return '<li><a href="${_href(i)}"${on ? ' aria-current="page"' : ''}>${esc(i.title)}</a></li>';
  }).join();
  return '<div class="navgroup"><p>${esc(g.$1)}</p><ul>$items</ul></div>';
}).join();

/// The frame around one page: top bar, navigation, content column.
String _frame(SheetData data, String current, String title, String main) =>
    document(
      data,
      current == 'index' ? 'Acceptance' : '$title · Acceptance',
      '''
<div class="docs">
  <header class="dtop">
    <a class="brand" href="index.html"><img src="denial-mark.svg" alt="" width="28" height="28"><span>Acceptance</span></a>
    <div class="dtools">${appearanceSwitch()}
      <button class="menubtn" type="button" aria-expanded="false" aria-controls="dnav">Menu</button></div>
  </header>
  <nav class="dnav" id="dnav" aria-label="Topics">${_nav(current)}<p class="navfoot"><a href="sheet.html">Everything on one page</a></p></nav>
  <main class="dmain">$main
  ${footer(data)}</main>
</div>''',
      extraCss: ['docs.css'],
      extraJs: ['docs.js'],
    );

/// A topic's page: its title and line, then its content without a card.
String topicPage(SheetData data, Topic t) => _frame(data, t.slug, t.title, '''
<article class="topic rc" id="${t.slug}">
  <header class="phead"><h1>${esc(t.title)}</h1><p>${t.said}</p></header>
  <div class="cbody">${t.body}</div>
</article>''');

/// The Introduction: what the sheet's header said.
String introPage(SheetData data) {
  final denial = obj(data.provenance['denial']);
  final nutus = obj(data.provenance['nutus']);
  final user = data.user;
  return _frame(data, 'index', 'Introduction', '''
<article class="topic rc" id="introduction">
  <header class="phead"><h1>Acceptance</h1><p>Quiet surfaces, two weights, one unit. The shell and its apps, phone and desk.</p></header>
  <div class="cbody">
    <p>Every number and picture comes from the theme code at denial ${esc(denial['short'] ?? '?')} and nutus ${esc(nutus['short'] ?? '?')}.</p>
    <p class="fine">Drawn under your saved layer: accent <span class="dot" style="background:${esc(user['customAccentColor'] ?? '')}"></span>${esc(user['customAccentColor'] ?? '?')} (custom), roundness ${esc(user['interfaceCornerRadiusScale'] ?? '?')}, transparency ${esc(user['transparencyMode'] ?? '?')}.</p>
  </div>
</article>''');
}

/// Every page of the layout: file name to HTML.
Map<String, String> docsPages(SheetData data) {
  final dl = Dl(data);
  return {
    'index.html': introPage(data),
    for (final e in topicPages.entries)
      '${e.key}.html': topicPage(data, e.value(dl)),
  };
}
