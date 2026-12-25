import 'package:denial_flutter_sdk/motion.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:denial_flutter_sdk/tokens.dart';
import 'package:flutter/widgets.dart';

/// Acceptance, Simon's design language (DESIGN-LANGUAGE.md in the restyle's
/// notes): one focal point, tone instead of lines, two tiers of fill, two
/// weights, one spacing unit, radii from one base, and the accent only on
/// what is on. Picked by `appearance.theme: design-language`, the id it had
/// when it was built into the shell.
const ShellDesignTokens acceptanceTokens = ShellDesignTokens(
  id: 'design-language',
  // Inter-derived; 2nd in Denial's own fallback list.
  fontFamily: 'Adwaita Sans',
  type: ShellTypeScale(
    touch: ShellTypeSteps(
      display: ShellTypeStep(34, FontWeight.w500, height: 1.15),
      heading: ShellTypeStep(26, FontWeight.w500, height: 1.25),
      title: ShellTypeStep(20, FontWeight.w500, height: 1.25),
      body: ShellTypeStep(16, FontWeight.w400, height: 1.3),
      caption: ShellTypeStep(14, FontWeight.w400, height: 1.3),
    ),
    pointer: ShellTypeSteps(
      display: ShellTypeStep(22, FontWeight.w500, height: 1.15),
      heading: ShellTypeStep(17, FontWeight.w500, height: 1.25),
      title: ShellTypeStep(14, FontWeight.w500, height: 1.25),
      body: ShellTypeStep(12, FontWeight.w400, height: 1.3),
      caption: ShellTypeStep(12, FontWeight.w400, height: 1.3),
    ),
    regular: FontWeight.w400,
    medium: FontWeight.w500,
    roles: _roles,
  ),
  space: ShellSpaceScale(touchUnit: 22, pointerUnit: 12),
  // Recents, direction C of the recents mock-up as Simon decided it (21 Dec
  // 2026): the load as one strip of numbers under the card, a card's name
  // in the title step, the card shrinking so its name clears the status
  // bar, new samples written at once, and red (the destructive colour,
  // Denial's token) only past a bad point.
  recents: ShellRecentsTokens(
    load: ShellRecentsLoad.strip,
    cardLabel: null,
    cardFitsRoom: true,
    sampleBlend: Duration.zero,
  ),
  // The desktop's top bar, direction A "One line" of the top bar mock-up as
  // Simon picked it (25 Dec 2026): one opaque strip on the panel's colour,
  // workspaces first and the time last, words and numbers without pills or
  // graphs, and the accent only on Do Not Disturb and playing music. The
  // dashboard opens under the time. Sizes are steps of the pointer unit (12):
  // items 2u, groups 1.5u apart, a glyph u/2 from its words, menu rows 3u.
  topBar: ShellTopBarTokens(
    style: ShellTopBarStyle.line,
    item: 24,
    itemInset: 9,
    itemGap: 6,
    edgeInset: 6,
    groupGap: 18,
    glyph: 16,
    trayIcon: 16,
    songWidth: 240,
    menuWidth: 240,
    menuRow: 36,
    menuInset: 6,
    menuGap: 6,
    dashboardAtTime: true,
  ),
  radii: ShellRadiusScale(
    // R = the chip radius; everything floating or grouped takes it, and the
    // same surfaces for a pointer take half.
    base: ShellRadii.chip,
    notification: ShellRadii.chip,
    tile: ShellRadii.chip,
    tileWide: ShellRadii.chip,
    pointerShare: 0.5,
    nestedShare: 0.55,
  ),
  states: ShellStateStyle(
    opaqueTiers: true,
    inFlowOutlines: false,
    highlightShare: 0.25,
    accentFills: false,
    pressTier: true,
    stateEchoes: false,
  ),
  motion: ShellMotionScale(
    microIn: Duration(milliseconds: 80),
    microOut: Duration(milliseconds: 60),
    quick: Duration(milliseconds: 150),
    settle: Duration(milliseconds: 200),
    structural: Duration(milliseconds: 300),
    spring: Motion.snappy,
    liquid: false,
  ),
  shade: ShellShadeTokens(
    tileRadius: ShellRadii.chip,
    title: TextStyle(
      fontSize: 18,
      height: 1.25,
      fontWeight: FontWeight.w500,
      decoration: TextDecoration.none,
    ),
    subtitle: TextStyle(
      fontSize: 14,
      height: 1.3,
      fontWeight: FontWeight.w400,
      decoration: TextDecoration.none,
    ),
  ),
  accent: ShellAccentRule(contrast: 4.5),
  // The lock screen, direction A "Centred" of the lock mock-up as Simon
  // picked it (22 Dec 2026): the lock glyph in the status row, the date two
  // big steps down and a half step over the time's digits, the time at the
  // size Denial gives it upright, the cards a big step under the time and a
  // half step apart, fading out past 70 % of the height. Turned, the clock
  // takes the left half and the cards the right. The face and its status
  // row stay white on every theme, with black behind them (the theme's
  // scrim, 28 %) fading out by the cards. The cards are the shade's
  // (notifications, below), a group showing its newest row only, and every
  // app shows (Simon, 22 Dec 2026), the list scrolling past the fade.
  lock: ShellLockTokens(
    glyphPlacement: ShellLockGlyphPlacement.statusRow,
    glyph: 22,
    centredFace: ShellLockCentredFace(
      dateTop: 176,
      dateGap: 11,
      notesGap: 66,
      margin: 44,
      turnedNotesTop: 22,
    ),
    dateFromRole: true,
    faceScrim: 0.28,
    statusInFaceInk: true,
    notesOverrun: 88,
    notesFade: 44,
    notesGroups: null,
  ),
  // Notifications, "B grouped" of the notifications mock-up as Simon picked
  // it (22 Dec 2026), in the shade, the banner and on the lock screen alike:
  // the words lead (the title in the title step, the body in the second ink,
  // the app and time last in the third, actions as words with no fill), and
  // an app's notifications in one group that names the app once, shows its
  // newest three rows (one locked) and counts the rest. Lock A's container:
  // a unit from the sides, a half unit apart, a unit of padding, tier 1, R,
  // no line. The banner floats over an app on the panel's fill and edge.
  notifications: ShellNotificationTokens(
    horizontalMargin: 22,
    rowSpacing: 11,
    horizontalContentInset: 22,
    verticalContentInset: 22,
    leadingArtwork: 40,
    leadingGap: 16.5,
    groupHeaderFontSize: 14,
    groupHeaderWeight: FontWeight.w400,
    titleFontSize: 20,
    titleWeight: FontWeight.w500,
    titleHeight: 1.25,
    bodyFontSize: 16,
    bodyHeight: 1.3,
    bodyMaxLines: 3,
    bodySecondaryInk: true,
    copySpacing: 5.5,
    sectionSpacing: 11,
    actionStyle: ShellNotificationActionStyle.words,
    actionsAlwaysShown: true,
    actionHeight: 44,
    actionMinimumWidth: 44,
    actionHorizontalInset: 0,
    actionSpacing: 22,
    actionFontSize: 16,
    actionWeight: FontWeight.w500,
    outline: false,
    fill: ShellNotificationFill.tier1,
    bannerFill: ShellNotificationFill.panel,
    bannerOutline: true,
    bannerMaxWidth: 560,
    listMaxWidth: 652,
    meta: ShellNotificationMeta.afterBody,
    metaFontSize: 14,
    metaWeight: FontWeight.w400,
    grouping: ShellNotificationGrouping.appGroup,
    groupIcon: 22,
    groupHeadTop: 16.5,
    groupHeadExtent: 44,
    groupRowInset: 55,
    groupRowEndInset: 66,
    groupRowSpacing: 16.5,
    groupRows: 3,
    lockGroupRows: 1,
    // R, the theme's notification radius, the same on screen in the
    // shade, on the lock and on the banner, as the spec has it.
    themeCorners: true,
  ),
  // Clearing without a cross, direction 1 "A word in it" of the closing
  // mock-up as Simon picked it (22 Dec 2026): "Clear" the last of a card's
  // word actions (or on a line of its own), "Clear all" on a group's head,
  // "Hide" on a banner, "Done" on a dialog where the cross was. 16/500 in the
  // second ink, a step quieter than the actions, on a 44 target.
  closing: ShellClosingTokens(
    words: true,
    fontSize: 16,
    weight: FontWeight.w500,
    secondaryInk: true,
    minExtent: 44,
    headGap: 22,
  ),
  // Home, direction A "Denial's shapes" of the home mock-up as Simon picked
  // it (22 Dec 2026): Denial's grid, icons and layout, only values change.
  // Names under icons in the regular weight at the body's line height; the
  // size stays the user's. They stay white with their own shadow (blur 8)
  // over home's flat scrim, on every theme, with no scrim of the lock's
  // kind. Not in A, a proposal only: a stronger shadow (alpha 0.65) if names
  // fail on a bright wallpaper.
  //
  // The drawer's denser grid (Simon, mock-up direction D): icons 60 in
  // columns at most 88 wide, half a unit apart, at least five; names in the
  // caption step. The search field and its text stay Denial's.
  home: ShellHomeTokens(
    label: TextStyle(
      height: 1.3,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
    ),
    // An open folder floats: the theme's opaque panel with its hairline and
    // R corners, a unit to the screen's sides, apps half a unit apart, the
    // name in the title step in a band of three units, names inside in the
    // caption step in the panel's ink.
    folder: ShellFolderTokens(
      margin: 22,
      gap: 11,
      titleHeight: 66,
      radius: ShellRadii.chip,
      title: TextStyle(
        fontSize: 20,
        height: 1.25,
        fontWeight: FontWeight.w500,
        letterSpacing: 0,
      ),
      fill: ShellFolderFill.panel,
      edge: true,
      label: TextStyle(
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
      ),
    ),
    drawer: ShellDrawerTokens(
      icon: 60,
      tileMaxWidth: 88,
      minColumns: 5,
      columnGap: 11,
      label: TextStyle(
        fontFamilyFallback: ShellText.fallbackFontFamilies,
        fontSize: 14,
        height: 1.3,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        decoration: TextDecoration.none,
      ),
    ),
  ),
);

/// Denial's named text roles in two weights: the sizes stay, the clocks and
/// labels lose their bold, the system bar leaves the monospace face for the
/// UI face with tabular figures, and nothing is tracked.
const ShellTextRoles _roles = ShellTextRoles(
  base: ShellText.base,
  statusClock: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 18,
    height: 1,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
    decoration: TextDecoration.none,
  ),
  systemBarValue: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 13,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
    decoration: TextDecoration.none,
  ),
  systemBarCaption: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 11,
    height: 1,
    leadingDistribution: TextLeadingDistribution.even,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
  ),
  shadeClock: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 64,
    height: 1,
    fontWeight: FontWeight.w400,
    fontFeatures: [FontFeature.tabularFigures()],
    decoration: TextDecoration.none,
  ),
  shadeDate: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 16,
    height: 1,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
  ),
  // The lock clock keeps its light stretched face: the one thing Denial's
  // look owns.
  lockClock: ShellText.lockClock,
  lockDate: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 24,
    height: 1.15,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
  ),
  lockStatus: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 18,
    height: 1.1,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.none,
  ),
  lockChip: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 12,
    height: 1,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
  ),
  cardTitle: TextStyle(
    fontFamilyFallback: ShellText.fallbackFontFamilies,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    decoration: TextDecoration.none,
  ),
);
