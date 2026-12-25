// Acceptance against its spec (DESIGN-LANGUAGE.md), under Simon's settings:
// accent #d0bcff, roundness 1.2.
import 'package:acceptance/acceptance.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:denial_flutter_sdk/tokens.dart';
import 'package:flutter/painting.dart';
import 'package:test/test.dart';

void main() {
  const theme = ShellThemeData(
    accent: Color(0xffd0bcff),
    cornerRadiusScale: 1.2,
    tokens: acceptanceTokens,
  );

  test('appearance.theme design-language picks it from the contribution', () {
    final catalog = ShellThemeCatalog([const AcceptanceTheme().tokens]);
    expect(
      identical(catalog.resolve('design-language'), acceptanceTokens),
      isTrue,
    );
    expect(catalog.ids, ['denial', 'design-language']);
    expect(identical(const AcceptanceTheme().tokens, acceptanceTokens), isTrue);
  });

  test('the type scale has two weights and the spec sizes', () {
    final touch = theme.type(ShellDensity.touch);
    final pointer = theme.type(ShellDensity.pointer);
    expect(
      [
        touch.display,
        touch.heading,
        touch.title,
        touch.body,
        touch.caption,
      ].map((step) => step.size),
      [34, 26, 20, 16, 14],
    );
    expect(
      [
        pointer.display,
        pointer.heading,
        pointer.title,
        pointer.body,
      ].map((step) => step.size),
      [22, 17, 14, 12],
    );
    final roles = acceptanceTokens.type.roles;
    final weights = {
      for (final style in [
        roles.base,
        roles.statusClock,
        roles.systemBarValue,
        roles.systemBarCaption,
        roles.shadeClock,
        roles.shadeDate,
        roles.lockDate,
        roles.lockStatus,
        roles.lockChip,
        roles.cardTitle,
      ])
        style.fontWeight ?? FontWeight.w400,
    };
    expect(weights, {FontWeight.w400, FontWeight.w500});
  });

  test('spacing, radii and highlights follow the spec', () {
    expect(theme.space(ShellDensity.touch).m, 22);
    expect(theme.space(ShellDensity.pointer).m, 12);
    expect(theme.highlightInset(ShellDensity.touch) * 2, 11);
    expect(theme.highlightInset(ShellDensity.pointer) * 2, 6);
    expect(theme.baseRadius(ShellDensity.touch), closeTo(25.2, 1e-9));
    expect(theme.baseRadius(ShellDensity.pointer), closeTo(12.6, 1e-9));
    // Keys: nested in the pointer base, 6.9 lp at roundness 1.2.
    final radii = acceptanceTokens.radii;
    expect(
      theme.scaledRadius(radii.nested(radii.baseFor(ShellDensity.pointer))),
      closeTo(6.93, 0.01),
    );
    // The undo bar is a floating panel: R.
    expect(theme.notificationRadius, closeTo(25.2, 1e-9));
  });

  test("Simon's accent passes the floor as it is", () {
    expect(theme.accent, const Color(0xffd0bcff));
    final tier2 = theme.colors.surfaceContainerHighest.withValues(alpha: 1);
    expect(shellContrast(theme.accent, tier2), greaterThanOrEqualTo(4.5));
    expect(
      shellContrast(theme.accentPalette.onPrimary, theme.accent),
      greaterThanOrEqualTo(4.5),
    );
  });

  test('the drawer draws the denser grid and recents the strip', () {
    final drawer = acceptanceTokens.home.drawer;
    expect(
      [drawer.icon, drawer.tileMaxWidth, drawer.minColumns, drawer.columnGap],
      [60, 88, 5, 11],
    );
    final recents = acceptanceTokens.recents;
    expect(recents.load, ShellRecentsLoad.strip);
    expect(recents.cardLabel, isNull);
    expect(recents.cardFitsRoom, isTrue);
    expect(recents.sampleBlend, Duration.zero);
  });

  test('home names and the open folder follow direction A', () {
    final home = acceptanceTokens.home;
    expect(home.label.fontWeight, FontWeight.w400);
    expect(home.label.height, 1.3);
    expect(home.label.fontSize, isNull, reason: 'the size is the user\'s');
    expect(home.labelShadowBlur, 8);
    final folder = home.folder;
    expect(
      [folder.margin, folder.padding, folder.gap, folder.titleHeight],
      [22, 22, 11, 66],
    );
    expect(folder.radius, ShellRadii.chip);
    expect(folder.fill, ShellFolderFill.panel);
    expect(folder.edge, isTrue);
    expect(folder.title.fontSize, 20);
    expect(folder.title.fontWeight, FontWeight.w500);
    expect(folder.label?.fontSize, 14);
    expect(folder.label?.fontWeight, FontWeight.w400);
  });

  test('the top bar is one strip, its dashboard under the time', () {
    final bar = acceptanceTokens.topBar;
    expect(bar.style, ShellTopBarStyle.line);
    expect(bar.dashboardAtTime, isTrue);
    final u = theme.space(ShellDensity.pointer);
    expect([bar.item, bar.groupGap, bar.menuRow], [u.xl, u.l, 3 * u.unit]);
    expect([bar.itemInset, bar.itemGap, bar.edgeInset], [u.sm, u.s, u.s]);
    expect([bar.menuInset, bar.menuGap], [u.s, u.s]);
  });
}
