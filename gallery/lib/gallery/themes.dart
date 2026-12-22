import 'package:acceptance/acceptance.dart' show acceptanceTokens;
import 'package:denial_flutter_sdk/glass_configuration.dart';
import 'package:denial_flutter_sdk/shell_color_scheme.dart';
import 'package:denial_flutter_sdk/shell_theme.dart';
import 'package:flutter/widgets.dart';

/// Acceptance (this repository's dart/ package) with Simon's settings on
/// asama (accent #D0BCFF, roundness 1.2, transparency off), as the strip's
/// own test builds it, in either brightness.
ShellThemeData acceptanceTheme(Brightness brightness) => ShellThemeData(
  colors: brightness == Brightness.dark
      ? ShellColorScheme.dark
      : ShellColorScheme.light,
  accent: const Color(0xffd0bcff),
  cornerRadiusScale: 1.2,
  windowCornerRadiusScale: 0.5,
  transparencyMode: ShellTransparencyMode.off,
  panelOpacity: 0.5,
  cardOpacity: 0.4421052631578947,
  tokens: acceptanceTokens,
);
