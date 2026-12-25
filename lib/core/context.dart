import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme/tokens.dart';

extension AppContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
  AppLocalizations get l10n => AppLocalizations.of(this);
}
