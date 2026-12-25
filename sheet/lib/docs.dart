// The documentation layout (modelled on vercel.com/geist): a top bar, a
// side navigation grouped by topic, and one topic per page in a content
// column of fixed width. Under 900 wide the navigation folds behind a menu
// button in the top bar.
import 'data.dart';
import 'html.dart';
import 'page.dart';
import 'rules_apps.dart';
import 'rules_app_menu.dart';
import 'rules_colour.dart';
import 'rules_form.dart';
import 'rules_gallery.dart';
import 'rules_kit.dart';
import 'rules_more.dart';
import 'rules_notification.dart';
import 'rules_recents.dart';
import 'sections_components.dart';
import 'sections_rules.dart';
import 'sections_tokens.dart';

typedef NavItem = ({String title, String slug});

const List<(String, List<NavItem>)> nav = [
  (
    'Foundations',
    [
      (title: 'Introduction', slug: 'index'),
      (title: 'Type', slug: 'type'),
      (title: 'Spacing', slug: 'spacing'),
      (title: 'Radius', slug: 'radius'),
      (title: 'Colour', slug: 'colour'),
      (title: 'Icons', slug: 'icons'),
      (title: 'Motion', slug: 'motion'),
    ],
  ),
  (
    'Theme',
    [
      (title: 'Themes', slug: 'themes'),
      (title: 'In apps', slug: 'apps'),
      (title: 'Do not', slug: 'do-not'),
      (title: 'Rules checked', slug: 'rules'),
      (title: 'Glass guide', slug: 'glass'),
    ],
  ),
  (
    'Reference',
    [
      (title: 'Components', slug: 'components'),
      (title: 'App menu', slug: 'app-menu'),
      (title: 'Notification card', slug: 'notification-card'),
      (title: 'Recents load strip', slug: 'recents-load-strip'),
      (title: 'Tokens', slug: 'tokens'),
    ],
  ),
];

String _nav(String current) => nav.map((g) {
  final items = g.$2.map((i) {
    final on = i.slug == current;
    return '<li><a href="${i.slug}.html"${on ? ' aria-current="page"' : ''}>${esc(i.title)}</a></li>';
  }).join();
  return '<div class="navgroup"><p>${esc(g.$1)}</p><ul>$items</ul></div>';
}).join();

/// The frame around one page: top bar, navigation, content column.
String _frame(
  SheetData data,
  String current,
  String title,
  String main, {
  List<String> js = const [],
}) => document(
  data,
  current == 'index' ? 'Acceptance' : '$title · Acceptance',
  '''
<div class="docs">
  <header class="dtop">
    <a class="brand" href="index.html" aria-label="Acceptance"><span class="wm">Acceptance</span><span class="wm-short" aria-hidden="true">A</span></a>
    <div class="dtools">${appearanceSwitch()}
      <button class="menubtn" type="button" aria-expanded="false" aria-controls="dnav">Menu</button></div>
  </header>
  <nav class="dnav" id="dnav" aria-label="Topics">${_nav(current)}</nav>
  <main class="dmain">$main
  ${footer(data)}</main>
</div>''',
  extraCss: ['docs.css'],
  extraJs: ['docs.js', ...js],
);

/// A topic's page: its title and line, then its content without a card.
/// [page] is the navigation's slug (the file name); the article keeps the
/// topic's own id, which scripts look for (#token-ref).
String topicPage(
  SheetData data,
  String page,
  Topic t, {
  List<String> js = const [],
}) => _frame(data, page, t.title, js: js, '''
<article class="topic rc" id="${t.slug}"${t.attrs}>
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
Map<String, String> docsPages(SheetData data, String toolDir) {
  final dl = Dl(data);
  final topics = <String, Topic?>{
    'type': typeTopic(dl),
    'spacing': spacingTopic(dl),
    'radius': radiusTopic(dl),
    'colour': colourTopic(dl),
    'icons': iconsTopic(dl),
    'motion': motionTopic(dl),
    'themes': themesTopic(dl),
    'apps': appsTopic(),
    'do-not': dontTopic(),
    'rules': rulesTopic(data),
    'glass': compareTopic(data, toolDir),
    'components': componentsTopic(data),
    'app-menu': appMenuTopic(data),
    'notification-card': notificationCardTopic(dl),
    'recents-load-strip': recentsLoadStripTopic(),
    'tokens': tokenTopic(),
  };
  return {
    'index.html': introPage(data),
    for (final e in topics.entries)
      if (e.value != null)
        '${e.key}.html': topicPage(
          data,
          e.key,
          e.value!,
          js: _live.contains(e.key) ? galleryJs : const [],
        ),
  };
}

/// The pages with live components (gallery/): they load Flutter.
const Set<String> _live = {
  'app-menu',
  'notification-card',
  'recents-load-strip',
};
