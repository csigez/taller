import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

/// Rövidítés a lokalizált szövegek eléréséhez: `context.l10n.accountsTitle`.
extension L10nExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
