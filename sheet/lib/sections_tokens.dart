// 11 Token reference: the frame only. assets/tokens.js fills it from
// shell-tokens.json and app-tokens.json when the page loads, so no value is
// written into the HTML.
import 'rules_kit.dart';

/// [folded]: the groups start closed (inside the sheet, where 1,000 open
/// rows would bury what follows); the filter opens the groups it hits.
String tokenSection({bool folded = false}) => ruleCard(
  '11',
  'Token reference',
  'Every exported token, read live.',
  '''
<div class="tref">
  <div class="tbar">
    <input class="tfilter" type="search" placeholder="Filter by path or value" aria-label="Filter tokens by path or value">
    <span class="tshown" aria-live="polite"></span>
  </div>
  <div class="tbody"><p class="tnote">Loading shell-tokens.json and app-tokens.json…</p></div>
</div>''',
  wide: true,
  id: 'token-ref',
  attrs: folded ? ' data-folded' : '',
);
