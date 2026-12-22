/// Acceptance: Simon's design language as a Denial shell theme. The user
/// picks it with `appearance.theme: design-language`.
@Plugin()
library;

import 'package:denial_flutter_sdk/themes.dart';
import 'package:denial_sdk/composition.dart';

import 'src/tokens.dart';

export 'src/tokens.dart' show acceptanceTokens;

/// Contributes [acceptanceTokens] to the shell's theme catalog.
@Provides(ShellThemeContribution)
final class AcceptanceTheme implements ShellThemeContribution {
  const AcceptanceTheme();

  @override
  ShellDesignTokens get tokens => acceptanceTokens;
}
