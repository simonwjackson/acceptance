// 12 In apps: what an app takes from Acceptance on Denial and on other
// desktops. The full rule is THEMING.md in the nutus fork.
import 'rules_kit.dart';

const _guide =
    'https://github.com/recompithecus/nutus/blob/integration/libraries/denial-look/THEMING.md';

String _list(String title, List<String> items) =>
    '<div class="tlist"><h3>$title</h3><ul>${items.map((i) => '<li>$i</li>').join()}</ul></div>';

Topic appsTopic() => ruleTopic(
  '12',
  'In apps',
  'Denial’s own apps take all of Acceptance; other apps take light, dark and the accent.',
  '''
<div class="throw">
${_list('On Denial', ['Denial’s own apps (Settings, Camera, Messages and the rest) and the shell: every value, so spacing, corners, type, colours and timing', 'GTK, Qt and other apps: light or dark and the lavender accent, through the desktop portal', 'Denial makes no GTK or Qt theme from Acceptance'])}
${_list('On other desktops', ['Acceptance isn’t there', 'An app made to fit in, like Markup, looks like the desktop it runs on: GNOME’s look on GNOME, Plasma’s on Plasma', 'Elsewhere it takes light or dark and the accent from the portal, or its own defaults'])}
</div>
<p>An app with a look of its own, like pyxis, keeps that look on every desktop. It takes only light or dark and, if it wants, the accent.</p>
<h3>Not yet</h3>
<p>Acceptance’s sizes show 1.25 times too big in apps, and a fix is being built. Markup doesn’t read Acceptance yet. Apps can’t yet read GNOME’s or Plasma’s look.</p>
<p>The full rule, for people who write apps: <a href="$_guide">THEMING.md</a>.</p>''',
  wide: true,
);
