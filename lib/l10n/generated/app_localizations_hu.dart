// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'Költségvetés app';

  @override
  String get cancel => 'Mégse';

  @override
  String get delete => 'Törlés';

  @override
  String get save => 'Mentés';

  @override
  String get create => 'Létrehozás';

  @override
  String errorWithMessage(String message) {
    return 'Hiba történt: $message';
  }

  @override
  String get previousMonth => 'Előző hónap';

  @override
  String get nextMonth => 'Következő hónap';

  @override
  String get nameLabel => 'Név';

  @override
  String get nameRequired => 'A név megadása kötelező';

  @override
  String get tabDashboard => 'Kezdőlap';

  @override
  String get tabAccounts => 'Fiókok';

  @override
  String get tabBudget => 'Büdzsé';

  @override
  String get tabTransactions => 'Tranzakciók';

  @override
  String get tabReports => 'Riportok';

  @override
  String get dashboardTitle => 'Kezdőlap';

  @override
  String get readyToAssign => 'Beosztható pénz';

  @override
  String get overspentCategoriesTitle => 'Legjobban túlköltött kategóriák';

  @override
  String get noOverspentCategories =>
      'Nincs túlköltött kategóriád ebben a hónapban.';

  @override
  String get createAccountFirst =>
      'Előbb hozz létre egy fiókot a Fiókok képernyőn';

  @override
  String get accountsTitle => 'Fiókok';

  @override
  String get accountsEmpty => 'Még nincs fiókod, adj hozzá egyet';

  @override
  String get deleteAccountTitle => 'Fiók törlése';

  @override
  String deleteAccountConfirm(String name) {
    return 'Biztosan törlöd a(z) \"$name\" fiókot? Ez nem vonható vissza.';
  }

  @override
  String get newAccount => 'Új fiók';

  @override
  String get editAccount => 'Fiók szerkesztése';

  @override
  String get accountTypeLabel => 'Típus';

  @override
  String get openingBalanceLabel => 'Kezdő egyenleg (Ft)';

  @override
  String get invalidAmount => 'Érvénytelen összeg';

  @override
  String get accountTypeChecking => 'Folyószámla';

  @override
  String get accountTypeCash => 'Készpénz';

  @override
  String get accountTypeCreditCard => 'Hitelkártya';

  @override
  String get accountTypeSavings => 'Megtakarítás';

  @override
  String get budgetTitle => 'Büdzsé';

  @override
  String get assignedColumn => 'Hozzárendelve';

  @override
  String get activityColumn => 'Aktivitás';

  @override
  String get availableColumn => 'Elérhető';

  @override
  String get otherCategories => 'Egyéb kategóriák';

  @override
  String get categoriesEmpty => 'Még nincs kategóriád, adj hozzá egyet';

  @override
  String get deleteCategoryTitle => 'Kategória törlése';

  @override
  String deleteCategoryConfirm(String name) {
    return 'Biztosan törlöd a(z) \"$name\" kategóriát? A hozzá tartozó tranzakciók megmaradnak, de kategória nélkül.';
  }

  @override
  String get newCategory => 'Új kategória';

  @override
  String get editCategory => 'Kategória szerkesztése';

  @override
  String get groupOptionalLabel => 'Csoport (opcionális)';

  @override
  String get transactionsTitle => 'Tranzakciók';

  @override
  String get accountLabel => 'Fiók';

  @override
  String get categoryLabel => 'Kategória';

  @override
  String get allAccounts => 'Minden fiók';

  @override
  String get allCategories => 'Minden kategória';

  @override
  String get uncategorized => 'Kategorizálatlan';

  @override
  String get searchLabel => 'Keresés (kedvezményezett, megjegyzés)';

  @override
  String get transactionsEmpty => 'Még nincs tranzakciód, rögzíts egyet';

  @override
  String get unknownAccount => 'Ismeretlen fiók';

  @override
  String get unknownCategory => 'Ismeretlen kategória';

  @override
  String get noPayee => '(nincs kedvezményezett)';

  @override
  String get deleteTransactionTitle => 'Tranzakció törlése';

  @override
  String get deleteTransactionConfirm => 'Biztosan törlöd ezt a tranzakciót?';

  @override
  String get expense => 'Kiadás';

  @override
  String get income => 'Bevétel';

  @override
  String get amountLabel => 'Összeg (Ft)';

  @override
  String get accountRequired => 'A fiók kiválasztása kötelező';

  @override
  String get amountRequired => 'Az összeg megadása kötelező';

  @override
  String get amountMustBePositive => 'Adj meg egy pozitív egész összeget';

  @override
  String get dateLabel => 'Dátum';

  @override
  String get payeeLabel => 'Kedvezményezett';

  @override
  String get memoOptionalLabel => 'Megjegyzés (opcionális)';

  @override
  String get record => 'Rögzítés';

  @override
  String get editTransaction => 'Tranzakció szerkesztése';

  @override
  String get newTransaction => 'Új tranzakció';

  @override
  String get reportsTitle => 'Riportok';

  @override
  String get spendingByCategory => 'Költés kategóriánként';

  @override
  String spendingLastMonths(int count) {
    return 'Költés az elmúlt $count hónapban';
  }

  @override
  String get noSpendingThisMonth => 'Nincs kiadás ebben a hónapban.';

  @override
  String get noSpendingRecentMonths => 'Nincs kiadás az elmúlt hónapokban.';

  @override
  String get settingsTitle => 'Beállítások';

  @override
  String get appLockToggle => 'Alkalmazászár';

  @override
  String get appLockToggleSubtitle =>
      'PIN-kód és biometrikus azonosítás az app megnyitásához';

  @override
  String get changePin => 'PIN-kód módosítása';

  @override
  String get setPinTitle => 'PIN-kód beállítása';

  @override
  String get currentPinLabel => 'Jelenlegi PIN-kód';

  @override
  String get newPinLabel => 'Új PIN-kód (4-6 számjegy)';

  @override
  String get confirmPinLabel => 'Új PIN-kód megerősítése';

  @override
  String get pinInvalidFormat => 'A PIN-kód 4-6 számjegy legyen';

  @override
  String get pinMismatch => 'A két PIN-kód nem egyezik';

  @override
  String get pinIncorrect => 'Hibás PIN-kód';

  @override
  String get pinSaved => 'PIN-kód elmentve';

  @override
  String get lockScreenTitle => 'Az alkalmazás zárolva van';

  @override
  String get pinLabel => 'PIN-kód';

  @override
  String get unlock => 'Feloldás';

  @override
  String get unlockWithBiometrics => 'Feloldás biometrikus azonosítással';

  @override
  String get biometricReason => 'Oldd fel a költségvetés alkalmazást';

  @override
  String get onboardingWelcomeTitle => 'Üdvözöl a borítékos költségvetés!';

  @override
  String get onboardingWelcomeBody =>
      'Minden forintnak adj feladatot: oszd be a pénzed kategóriákba (borítékokba), így mindig látod, mire mennyit költhetsz.';

  @override
  String get onboardingBudgetTitle => 'Büdzsé és kategóriák';

  @override
  String get onboardingBudgetBody =>
      'A Büdzsé képernyőn rendelsz pénzt a kategóriákhoz. A Beosztható pénz mutatja, mennyit oszthatsz még be.';

  @override
  String get onboardingTrackTitle => 'Fiókok és tranzakciók';

  @override
  String get onboardingTrackBody =>
      'Rögzítsd a kiadásaid és bevételeid — a fiókegyenlegek és a kategóriák azonnal frissülnek, a riportokon pedig követheted a költéseid.';

  @override
  String get onboardingAccountStepTitle => 'Hozd létre az első fiókod';

  @override
  String get onboardingAccountStepBody =>
      'Add meg a fiók nevét, típusát és jelenlegi egyenlegét — ez lesz a kezdő beosztható pénzed.';

  @override
  String get onboardingCategoriesStepTitle => 'Válassz kezdő kategóriákat';

  @override
  String get onboardingCategoriesStepBody =>
      'Ezeket később bármikor módosíthatod vagy bővítheted.';

  @override
  String get next => 'Tovább';

  @override
  String get getStarted => 'Kezdés';

  @override
  String get templateHousing => 'Lakhatás';

  @override
  String get templateGroceries => 'Élelmiszer';

  @override
  String get templateTransport => 'Közlekedés';

  @override
  String get templateHealth => 'Egészség';

  @override
  String get templateEntertainment => 'Szórakozás';

  @override
  String get templateSavings => 'Megtakarítás';
}
