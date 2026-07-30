import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hu.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hu'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In hu, this message translates to:
  /// **'Költségvetés app'**
  String get appTitle;

  /// No description provided for @cancel.
  ///
  /// In hu, this message translates to:
  /// **'Mégse'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In hu, this message translates to:
  /// **'Törlés'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In hu, this message translates to:
  /// **'Mentés'**
  String get save;

  /// No description provided for @create.
  ///
  /// In hu, this message translates to:
  /// **'Létrehozás'**
  String get create;

  /// No description provided for @errorWithMessage.
  ///
  /// In hu, this message translates to:
  /// **'Hiba történt: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @previousMonth.
  ///
  /// In hu, this message translates to:
  /// **'Előző hónap'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In hu, this message translates to:
  /// **'Következő hónap'**
  String get nextMonth;

  /// No description provided for @nameLabel.
  ///
  /// In hu, this message translates to:
  /// **'Név'**
  String get nameLabel;

  /// No description provided for @nameRequired.
  ///
  /// In hu, this message translates to:
  /// **'A név megadása kötelező'**
  String get nameRequired;

  /// No description provided for @tabDashboard.
  ///
  /// In hu, this message translates to:
  /// **'Kezdőlap'**
  String get tabDashboard;

  /// No description provided for @tabAccounts.
  ///
  /// In hu, this message translates to:
  /// **'Fiókok'**
  String get tabAccounts;

  /// No description provided for @tabBudget.
  ///
  /// In hu, this message translates to:
  /// **'Büdzsé'**
  String get tabBudget;

  /// No description provided for @tabTransactions.
  ///
  /// In hu, this message translates to:
  /// **'Tranzakciók'**
  String get tabTransactions;

  /// No description provided for @tabReports.
  ///
  /// In hu, this message translates to:
  /// **'Riportok'**
  String get tabReports;

  /// No description provided for @dashboardTitle.
  ///
  /// In hu, this message translates to:
  /// **'Kezdőlap'**
  String get dashboardTitle;

  /// No description provided for @readyToAssign.
  ///
  /// In hu, this message translates to:
  /// **'Beosztható pénz'**
  String get readyToAssign;

  /// No description provided for @overspentCategoriesTitle.
  ///
  /// In hu, this message translates to:
  /// **'Legjobban túlköltött kategóriák'**
  String get overspentCategoriesTitle;

  /// No description provided for @noOverspentCategories.
  ///
  /// In hu, this message translates to:
  /// **'Nincs túlköltött kategóriád ebben a hónapban.'**
  String get noOverspentCategories;

  /// No description provided for @createAccountFirst.
  ///
  /// In hu, this message translates to:
  /// **'Előbb hozz létre egy fiókot a Fiókok képernyőn'**
  String get createAccountFirst;

  /// No description provided for @accountsTitle.
  ///
  /// In hu, this message translates to:
  /// **'Fiókok'**
  String get accountsTitle;

  /// No description provided for @accountsEmpty.
  ///
  /// In hu, this message translates to:
  /// **'Még nincs fiókod, adj hozzá egyet'**
  String get accountsEmpty;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In hu, this message translates to:
  /// **'Fiók törlése'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In hu, this message translates to:
  /// **'Biztosan törlöd a(z) \"{name}\" fiókot? Ez nem vonható vissza.'**
  String deleteAccountConfirm(String name);

  /// No description provided for @newAccount.
  ///
  /// In hu, this message translates to:
  /// **'Új fiók'**
  String get newAccount;

  /// No description provided for @editAccount.
  ///
  /// In hu, this message translates to:
  /// **'Fiók szerkesztése'**
  String get editAccount;

  /// No description provided for @accountTypeLabel.
  ///
  /// In hu, this message translates to:
  /// **'Típus'**
  String get accountTypeLabel;

  /// No description provided for @openingBalanceLabel.
  ///
  /// In hu, this message translates to:
  /// **'Kezdő egyenleg (Ft)'**
  String get openingBalanceLabel;

  /// No description provided for @invalidAmount.
  ///
  /// In hu, this message translates to:
  /// **'Érvénytelen összeg'**
  String get invalidAmount;

  /// No description provided for @accountTypeChecking.
  ///
  /// In hu, this message translates to:
  /// **'Folyószámla'**
  String get accountTypeChecking;

  /// No description provided for @accountTypeCash.
  ///
  /// In hu, this message translates to:
  /// **'Készpénz'**
  String get accountTypeCash;

  /// No description provided for @accountTypeCreditCard.
  ///
  /// In hu, this message translates to:
  /// **'Hitelkártya'**
  String get accountTypeCreditCard;

  /// No description provided for @accountTypeSavings.
  ///
  /// In hu, this message translates to:
  /// **'Megtakarítás'**
  String get accountTypeSavings;

  /// No description provided for @budgetTitle.
  ///
  /// In hu, this message translates to:
  /// **'Büdzsé'**
  String get budgetTitle;

  /// No description provided for @assignedColumn.
  ///
  /// In hu, this message translates to:
  /// **'Hozzárendelve'**
  String get assignedColumn;

  /// No description provided for @activityColumn.
  ///
  /// In hu, this message translates to:
  /// **'Aktivitás'**
  String get activityColumn;

  /// No description provided for @availableColumn.
  ///
  /// In hu, this message translates to:
  /// **'Elérhető'**
  String get availableColumn;

  /// No description provided for @otherCategories.
  ///
  /// In hu, this message translates to:
  /// **'Egyéb kategóriák'**
  String get otherCategories;

  /// No description provided for @categoriesEmpty.
  ///
  /// In hu, this message translates to:
  /// **'Még nincs kategóriád, adj hozzá egyet'**
  String get categoriesEmpty;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In hu, this message translates to:
  /// **'Kategória törlése'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In hu, this message translates to:
  /// **'Biztosan törlöd a(z) \"{name}\" kategóriát? A hozzá tartozó tranzakciók megmaradnak, de kategória nélkül.'**
  String deleteCategoryConfirm(String name);

  /// No description provided for @newCategory.
  ///
  /// In hu, this message translates to:
  /// **'Új kategória'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In hu, this message translates to:
  /// **'Kategória szerkesztése'**
  String get editCategory;

  /// No description provided for @groupOptionalLabel.
  ///
  /// In hu, this message translates to:
  /// **'Csoport (opcionális)'**
  String get groupOptionalLabel;

  /// No description provided for @transactionsTitle.
  ///
  /// In hu, this message translates to:
  /// **'Tranzakciók'**
  String get transactionsTitle;

  /// No description provided for @accountLabel.
  ///
  /// In hu, this message translates to:
  /// **'Fiók'**
  String get accountLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In hu, this message translates to:
  /// **'Kategória'**
  String get categoryLabel;

  /// No description provided for @allAccounts.
  ///
  /// In hu, this message translates to:
  /// **'Minden fiók'**
  String get allAccounts;

  /// No description provided for @allCategories.
  ///
  /// In hu, this message translates to:
  /// **'Minden kategória'**
  String get allCategories;

  /// No description provided for @uncategorized.
  ///
  /// In hu, this message translates to:
  /// **'Kategorizálatlan'**
  String get uncategorized;

  /// No description provided for @searchLabel.
  ///
  /// In hu, this message translates to:
  /// **'Keresés (kedvezményezett, megjegyzés)'**
  String get searchLabel;

  /// No description provided for @transactionsEmpty.
  ///
  /// In hu, this message translates to:
  /// **'Még nincs tranzakciód, rögzíts egyet'**
  String get transactionsEmpty;

  /// No description provided for @unknownAccount.
  ///
  /// In hu, this message translates to:
  /// **'Ismeretlen fiók'**
  String get unknownAccount;

  /// No description provided for @unknownCategory.
  ///
  /// In hu, this message translates to:
  /// **'Ismeretlen kategória'**
  String get unknownCategory;

  /// No description provided for @noPayee.
  ///
  /// In hu, this message translates to:
  /// **'(nincs kedvezményezett)'**
  String get noPayee;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In hu, this message translates to:
  /// **'Tranzakció törlése'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransactionConfirm.
  ///
  /// In hu, this message translates to:
  /// **'Biztosan törlöd ezt a tranzakciót?'**
  String get deleteTransactionConfirm;

  /// No description provided for @expense.
  ///
  /// In hu, this message translates to:
  /// **'Kiadás'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In hu, this message translates to:
  /// **'Bevétel'**
  String get income;

  /// No description provided for @amountLabel.
  ///
  /// In hu, this message translates to:
  /// **'Összeg (Ft)'**
  String get amountLabel;

  /// No description provided for @accountRequired.
  ///
  /// In hu, this message translates to:
  /// **'A fiók kiválasztása kötelező'**
  String get accountRequired;

  /// No description provided for @amountRequired.
  ///
  /// In hu, this message translates to:
  /// **'Az összeg megadása kötelező'**
  String get amountRequired;

  /// No description provided for @amountMustBePositive.
  ///
  /// In hu, this message translates to:
  /// **'Adj meg egy pozitív egész összeget'**
  String get amountMustBePositive;

  /// No description provided for @dateLabel.
  ///
  /// In hu, this message translates to:
  /// **'Dátum'**
  String get dateLabel;

  /// No description provided for @payeeLabel.
  ///
  /// In hu, this message translates to:
  /// **'Kedvezményezett'**
  String get payeeLabel;

  /// No description provided for @memoOptionalLabel.
  ///
  /// In hu, this message translates to:
  /// **'Megjegyzés (opcionális)'**
  String get memoOptionalLabel;

  /// No description provided for @record.
  ///
  /// In hu, this message translates to:
  /// **'Rögzítés'**
  String get record;

  /// No description provided for @editTransaction.
  ///
  /// In hu, this message translates to:
  /// **'Tranzakció szerkesztése'**
  String get editTransaction;

  /// No description provided for @newTransaction.
  ///
  /// In hu, this message translates to:
  /// **'Új tranzakció'**
  String get newTransaction;

  /// No description provided for @reportsTitle.
  ///
  /// In hu, this message translates to:
  /// **'Riportok'**
  String get reportsTitle;

  /// No description provided for @spendingByCategory.
  ///
  /// In hu, this message translates to:
  /// **'Költés kategóriánként'**
  String get spendingByCategory;

  /// No description provided for @spendingLastMonths.
  ///
  /// In hu, this message translates to:
  /// **'Költés az elmúlt {count} hónapban'**
  String spendingLastMonths(int count);

  /// No description provided for @noSpendingThisMonth.
  ///
  /// In hu, this message translates to:
  /// **'Nincs kiadás ebben a hónapban.'**
  String get noSpendingThisMonth;

  /// No description provided for @noSpendingRecentMonths.
  ///
  /// In hu, this message translates to:
  /// **'Nincs kiadás az elmúlt hónapokban.'**
  String get noSpendingRecentMonths;

  /// No description provided for @settingsTitle.
  ///
  /// In hu, this message translates to:
  /// **'Beállítások'**
  String get settingsTitle;

  /// No description provided for @appLockToggle.
  ///
  /// In hu, this message translates to:
  /// **'Alkalmazászár'**
  String get appLockToggle;

  /// No description provided for @appLockToggleSubtitle.
  ///
  /// In hu, this message translates to:
  /// **'PIN-kód és biometrikus azonosítás az app megnyitásához'**
  String get appLockToggleSubtitle;

  /// No description provided for @changePin.
  ///
  /// In hu, this message translates to:
  /// **'PIN-kód módosítása'**
  String get changePin;

  /// No description provided for @setPinTitle.
  ///
  /// In hu, this message translates to:
  /// **'PIN-kód beállítása'**
  String get setPinTitle;

  /// No description provided for @currentPinLabel.
  ///
  /// In hu, this message translates to:
  /// **'Jelenlegi PIN-kód'**
  String get currentPinLabel;

  /// No description provided for @newPinLabel.
  ///
  /// In hu, this message translates to:
  /// **'Új PIN-kód (4-6 számjegy)'**
  String get newPinLabel;

  /// No description provided for @confirmPinLabel.
  ///
  /// In hu, this message translates to:
  /// **'Új PIN-kód megerősítése'**
  String get confirmPinLabel;

  /// No description provided for @pinInvalidFormat.
  ///
  /// In hu, this message translates to:
  /// **'A PIN-kód 4-6 számjegy legyen'**
  String get pinInvalidFormat;

  /// No description provided for @pinMismatch.
  ///
  /// In hu, this message translates to:
  /// **'A két PIN-kód nem egyezik'**
  String get pinMismatch;

  /// No description provided for @pinIncorrect.
  ///
  /// In hu, this message translates to:
  /// **'Hibás PIN-kód'**
  String get pinIncorrect;

  /// No description provided for @pinSaved.
  ///
  /// In hu, this message translates to:
  /// **'PIN-kód elmentve'**
  String get pinSaved;

  /// No description provided for @lockScreenTitle.
  ///
  /// In hu, this message translates to:
  /// **'Az alkalmazás zárolva van'**
  String get lockScreenTitle;

  /// No description provided for @pinLabel.
  ///
  /// In hu, this message translates to:
  /// **'PIN-kód'**
  String get pinLabel;

  /// No description provided for @unlock.
  ///
  /// In hu, this message translates to:
  /// **'Feloldás'**
  String get unlock;

  /// No description provided for @unlockWithBiometrics.
  ///
  /// In hu, this message translates to:
  /// **'Feloldás biometrikus azonosítással'**
  String get unlockWithBiometrics;

  /// No description provided for @biometricReason.
  ///
  /// In hu, this message translates to:
  /// **'Oldd fel a költségvetés alkalmazást'**
  String get biometricReason;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In hu, this message translates to:
  /// **'Üdvözöl a borítékos költségvetés!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In hu, this message translates to:
  /// **'Minden forintnak adj feladatot: oszd be a pénzed kategóriákba (borítékokba), így mindig látod, mire mennyit költhetsz.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingBudgetTitle.
  ///
  /// In hu, this message translates to:
  /// **'Büdzsé és kategóriák'**
  String get onboardingBudgetTitle;

  /// No description provided for @onboardingBudgetBody.
  ///
  /// In hu, this message translates to:
  /// **'A Büdzsé képernyőn rendelsz pénzt a kategóriákhoz. A Beosztható pénz mutatja, mennyit oszthatsz még be.'**
  String get onboardingBudgetBody;

  /// No description provided for @onboardingTrackTitle.
  ///
  /// In hu, this message translates to:
  /// **'Fiókok és tranzakciók'**
  String get onboardingTrackTitle;

  /// No description provided for @onboardingTrackBody.
  ///
  /// In hu, this message translates to:
  /// **'Rögzítsd a kiadásaid és bevételeid — a fiókegyenlegek és a kategóriák azonnal frissülnek, a riportokon pedig követheted a költéseid.'**
  String get onboardingTrackBody;

  /// No description provided for @onboardingAccountStepTitle.
  ///
  /// In hu, this message translates to:
  /// **'Hozd létre az első fiókod'**
  String get onboardingAccountStepTitle;

  /// No description provided for @onboardingAccountStepBody.
  ///
  /// In hu, this message translates to:
  /// **'Add meg a fiók nevét, típusát és jelenlegi egyenlegét — ez lesz a kezdő beosztható pénzed.'**
  String get onboardingAccountStepBody;

  /// No description provided for @onboardingCategoriesStepTitle.
  ///
  /// In hu, this message translates to:
  /// **'Válassz kezdő kategóriákat'**
  String get onboardingCategoriesStepTitle;

  /// No description provided for @onboardingCategoriesStepBody.
  ///
  /// In hu, this message translates to:
  /// **'Ezeket később bármikor módosíthatod vagy bővítheted.'**
  String get onboardingCategoriesStepBody;

  /// No description provided for @next.
  ///
  /// In hu, this message translates to:
  /// **'Tovább'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In hu, this message translates to:
  /// **'Kezdés'**
  String get getStarted;

  /// No description provided for @templateHousing.
  ///
  /// In hu, this message translates to:
  /// **'Lakhatás'**
  String get templateHousing;

  /// No description provided for @templateGroceries.
  ///
  /// In hu, this message translates to:
  /// **'Élelmiszer'**
  String get templateGroceries;

  /// No description provided for @templateTransport.
  ///
  /// In hu, this message translates to:
  /// **'Közlekedés'**
  String get templateTransport;

  /// No description provided for @templateHealth.
  ///
  /// In hu, this message translates to:
  /// **'Egészség'**
  String get templateHealth;

  /// No description provided for @templateEntertainment.
  ///
  /// In hu, this message translates to:
  /// **'Szórakozás'**
  String get templateEntertainment;

  /// No description provided for @templateSavings.
  ///
  /// In hu, this message translates to:
  /// **'Megtakarítás'**
  String get templateSavings;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hu'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hu':
      return AppLocalizationsHu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
