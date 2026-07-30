import '../../domain/entities/account.dart';
import '../../l10n/generated/app_localizations.dart';

/// Localized display labels for [AccountType] — UI-only text, so it lives
/// in the presentation layer rather than on the (framework-free) entity.
extension AccountTypeLabel on AccountType {
  String label(AppLocalizations l10n) => switch (this) {
    AccountType.checking => l10n.accountTypeChecking,
    AccountType.cash => l10n.accountTypeCash,
    AccountType.creditCard => l10n.accountTypeCreditCard,
    AccountType.savings => l10n.accountTypeSavings,
  };
}
