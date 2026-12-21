// The rules cards (01–08) in the hand-built design language sheet's form:
// a number, a name, one paragraph, then the drawing. Every number on them
// is read from the exports (shell-tokens.json, app-tokens.json); a value
// the exports do not carry is marked with [unexported].
import 'data.dart';
import 'html.dart';

/// One topic's content: shown as a card on the one-page sheet, or as its
/// own page in the documentation layout.
typedef Topic = ({
  String number,
  String slug,
  String title,
  String said,
  String body,
  bool wide,
  String attrs,
});

/// A topic from a card's parts. [id] is its anchor on the sheet and its
/// page's slug; by default the title, lower case, dashed.
Topic ruleTopic(
  String number,
  String title,
  String said,
  String body, {
  bool wide = false,
  String source = '',
  String id = '',
  String attrs = '',
}) => (
  number: number,
  slug: id.isEmpty ? title.toLowerCase().replaceAll(' ', '-') : id,
  title: title,
  said: said,
  body: source.isEmpty ? body : '$body\n<p class="source">$source</p>',
  wide: wide,
  attrs: attrs,
);

/// A topic as a card on the one-page sheet. [wide] spans the page's grid.
String cardOf(Topic t) =>
    '''
<section class="card rc${t.wide ? ' wide' : ''}" id="${t.slug}" aria-labelledby="r-${t.number}"${t.attrs}>
  <header><span class="num">${t.number}</span><div><h2 id="r-${t.number}">${esc(t.title)}</h2><p>${t.said}</p></div></header>
  <div class="cbody">${t.body}</div>
</section>''';

/// One rules card.
String ruleCard(
  String number,
  String title,
  String said,
  String body, {
  bool wide = false,
  String source = '',
  String id = '',
  String attrs = '',
}) => cardOf(
  ruleTopic(
    number,
    title,
    said,
    body,
    wide: wide,
    source: source,
    id: id,
    attrs: attrs,
  ),
);

/// A Do / Avoid pair, each with a small picture (the Geist-style rule).
String doAvoid(String doPic, String doSaid, String noPic, String noSaid) =>
    '''
<div class="dopair">
  <figure class="do"><div class="pic">$doPic</div><figcaption><b>Do</b> $doSaid</figcaption></figure>
  <figure class="avoid"><div class="pic">$noPic</div><figcaption><b>Avoid</b> $noSaid</figcaption></figure>
</div>''';

/// A token path that may break at its dots, and only there. [full], when
/// the path shown is shortened (its prefix sits in the section heading),
/// is the whole path, kept in the tooltip.
String tokenPath(String path, {String full = ''}) =>
    '<code class="tok"${full.isEmpty ? '' : ' title="${esc(full)}"'}>${esc(path).replaceAll('.', '.<wbr>')}</code>';

/// One labelled item, the same shape everywhere: an optional picture, then
/// group 1 (the name, its use directly under it), then group 2 (token and
/// values as one quiet mono block). [meta] is already-built HTML lines.
String labelledItem({
  String pic = '',
  required String name,
  String use = '',
  List<String> meta = const [],
  String cls = '',
}) =>
    '<div class="gsw item${cls.isEmpty ? '' : ' $cls'}">$pic'
    '<div class="lgrp"><b>$name</b>${use.isEmpty ? '' : '<span class="luse">$use</span>'}</div>'
    '${meta.isEmpty ? '' : '<div class="lmeta">${meta.join()}</div>'}</div>';

/// A mono value line inside an item's meta block.
String metaLine(String html) => '<code class="hex">$html</code>';

/// A section heading with the shared token prefix of its items.
String prefixedHeading(String title, String prefix) =>
    '<h3>${esc(title)}<code class="hprefix"> · ${esc(prefix)}</code></h3>';

/// A value the exports do not carry: the spec's number, marked so.
String unexported(String value) =>
    '$value<sup class="unx" title="Not in the exports: the spec\'s value">spec</sup>';

/// The design-language theme's values, read the same way by every card.
class Dl {
  Dl(this.data)
    : shell = data.shellTheme('design-language'),
      app = data.appTheme('design-language');

  final SheetData data;
  final Json shell;
  final Json app;

  Json density(String input) => obj(shell[input]);

  Json typeStep(String input, String step) =>
      obj(obj(density(input)['type'])[step]);

  double step(String input, String name) =>
      num_(obj(obj(density(input)['space'])['steps'])[name]);

  double role(String input, String name) =>
      num_(obj(obj(density(input)['space'])['roles'])[name]);

  double radius(String input, String name) =>
      num_(obj(density(input)['radius'])[name]);

  double highlightInset(String input) => num_(density(input)['highlightInset']);

  /// An app size in shell lp (`sizes.<name>.touchLp` / `pointerLp`).
  double size(String name, String input) =>
      num_(obj(obj(app['sizes'])[name])['${input}Lp']);

  Json colors(String scheme) => obj(obj(shell['colors'])[scheme]);

  Json tiers(String scheme) => obj(colors(scheme)['tiers']);

  Json raw(String scheme) => obj(colors(scheme)['raw']);

  String panelBottom(String scheme) =>
      (colors(scheme)['panelGradient'] as List).last as String;

  List<Json> accents(String scheme) => list(obj(shell['accents'])[scheme]);

  /// The apps' accents carry the chroma the shell's do not.
  List<Json> appAccents(String scheme) => list(obj(app['accents'])[scheme]);

  Json get motion => obj(shell['motion']);

  Json get spring => obj(motion['spring']);

  double get floor => num_(obj(shell['accentRule'])['contrast']);

  Json get weights => obj(shell['weights']);
}

/// "14.2" style, one decimal at most, as the hand-built sheet wrote them.
String n1(num v) => n((v * 10).round() / 10);
