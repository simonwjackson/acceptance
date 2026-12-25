// Reference › Notification card: the shade's cards, one app's group and the
// banner, Denial's own widgets compiled for the web (gallery/), live: two
// Playgrounds, the fixed states, Do / Avoid and the tokens they read.
import 'data.dart';
import 'html.dart';
import 'rules_gallery.dart';
import 'rules_kit.dart';

String _pic(String html) => '<span class="pnote">$html</span>';
const _title = '<b></b>';
const _body = '<i></i>';
const _words = '<span class="w"><b></b><i></i></span>';

String _rules() =>
    '''
<div class="dopairs">
${doAvoid(_pic('<span class="c">$_title$_body$_words</span>'), 'The words lead: title, body, then app and time; actions and Clear are words, with no fill.', _pic('<span class="c">$_title$_body<span class="w"><u></u><u></u></span></span>'), 'Filled buttons, or the accent on an action: nothing here is on.')}
${doAvoid(_pic('<span class="c"><span class="h"><em></em><i></i><b class="end"></b></span>$_title$_body<hr>$_title$_body</span>'), 'Two or more from one app share a card, which names the app once and ends its head with Clear all.', _pic('<span class="c">$_title$_body</span><span class="c">$_title$_body</span>'), 'A card for each message, with the app’s name on every one.')}
${doAvoid(_pic('<span class="c">$_title$_body$_words</span>'), 'Clear in a list, Hide on a banner: hiding leaves the message in the list.', _pic('<span class="c"><s>×</s>$_title$_body</span>'), 'A cross in the corner. It does not say whether the message goes or stays.')}
</div>''';

String _tokens(Dl dl) {
  final cards = obj(obj(dl.shell['surfaces'])['notifications']);
  String type(String name) {
    final t = obj(cards[name]);
    final height = t['height'];
    // An action's height is its touch target's, not its line's.
    return '${n(num_(t['size']))} / ${t['weight']}'
        '${height == null || name == 'action' ? '' : ', height ${n(num_(height))}'}';
  }

  String item(String name, String use, List<String> paths, String value) =>
      labelledItem(
        name: name,
        use: esc(use),
        meta: [
          for (final path in paths)
            tokenPath(path, full: 'notifications.$path'),
          metaLine(value),
        ],
      );
  final inset = obj(cards['inset']);
  final items = [
    item('Title', 'One line, in ink', ['titleFontSize'], type('title')),
    item('Body', 'At most three lines, in ink 2', [
      'bodyFontSize',
    ], type('body')),
    item('App and time', 'After the body, in ink 3', [
      'metaFontSize',
    ], unexported('14 / 400')),
    item('Action', 'A word in ink, no fill', [
      'actionFontSize',
    ], type('action')),
    item('Action height', 'The touch target under a word', [
      'actionHeight',
    ], n(num_(obj(cards['action'])['height']))),
    item('Padding', 'Content to the card’s edges', [
      'horizontalContentInset',
      'verticalContentInset',
    ], '${n(num_(inset['horizontal']))}, ${n(num_(inset['vertical']))}'),
    item('Icon', 'A single card’s app icon', [
      'leadingArtwork',
    ], unexported('40')),
    item('Group icon', 'The app’s icon on a group’s head', [
      'groupIcon',
    ], unexported('22')),
    item('Row inset', 'Where a group’s words start, under the app’s name', [
      'groupRowInset',
    ], unexported('55')),
    item('Rows', 'Shown before one line counts the rest: shade, lock', [
      'groupRows',
      'lockGroupRows',
    ], unexported('3, 1')),
    item('Between cards', 'One card to the next', [
      'rowSpacing',
    ], unexported('11')),
    item('Banner width', 'The widest a banner gets', [
      'bannerMaxWidth',
    ], unexported('560')),
  ];
  final closing = [
    labelledItem(
      name: 'Closing word',
      use: 'Clear, Clear all and Hide, in ink 2',
      meta: [
        tokenPath('fontSize', full: 'closing.fontSize'),
        metaLine(unexported('16 / 500')),
      ],
    ),
    labelledItem(
      name: 'Its target',
      use: 'Least height and width under the word',
      meta: [
        tokenPath('minExtent', full: 'closing.minExtent'),
        metaLine(unexported('44')),
      ],
    ),
  ];
  return '<div class="gswatches">${prefixedHeading('Tokens', 'notifications')}<div class="gsrow">${items.join()}</div></div>'
      '<div class="gswatches">${prefixedHeading('Closing words', 'closing')}<div class="gsrow">${closing.join()}</div></div>';
}

/// The Notification card's page.
Topic notificationCardTopic(Dl dl) => (
  number: '',
  slug: 'notification-card',
  wide: true,
  attrs: '',
  title: 'Notification card',
  said: 'A message where the words lead, one card for each app, and words to clear it.',
  body:
      '''
<h3>Playground</h3>
<p class="fine webnote">On the web: drawn as on the phone, but every app has the shell’s stand-in icon, and the page scrolls instead of the list.</p>
<p>The shade’s own list, live, with made-up apps. Clear a card, clear the group, open it, or swipe a card or a row sideways. “Bring the cards back”, under the stage, undoes it all.</p>
${flutterView('nc-playground', 'notification-stage', 'Notification cards playground')}
<h3>Banner</h3>
<p>The same card over an app, when a message arrives. Hide leaves the message in the list; a sideways swipe clears it. Here the banner stays until you do one; on the phone it leaves after five seconds.</p>
${flutterView('nc-banner', 'notification-banner-stage', 'Notification banner playground')}
<h3>States</h3>
${flutterView('nc-states', 'notification-states', 'Notification card states')}
<h3>Do / Avoid</h3>
${_rules()}
${_tokens(dl)}
<p class="fine">Cards sit on tier 1 with no outline; the banner takes the panel’s fill and a hairline. Values marked spec are not in the exports yet: they are from this theme’s dart/lib/src/tokens.dart, and Denial’s ShellNotificationTokens where the theme sets none.</p>''',
);
