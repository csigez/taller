// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Budget app';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get create => 'Create';

  @override
  String errorWithMessage(String message) {
    return 'An error occurred: $message';
  }

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get tabDashboard => 'Home';

  @override
  String get tabAccounts => 'Accounts';

  @override
  String get tabBudget => 'Budget';

  @override
  String get tabTransactions => 'Transactions';

  @override
  String get tabReports => 'Reports';

  @override
  String get dashboardTitle => 'Home';

  @override
  String get readyToAssign => 'Ready to assign';

  @override
  String get overspentCategoriesTitle => 'Most overspent categories';

  @override
  String get noOverspentCategories => 'No overspent categories this month.';

  @override
  String get createAccountFirst =>
      'Create an account on the Accounts screen first';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get accountsEmpty => 'No accounts yet, add one';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String deleteAccountConfirm(String name) {
    return 'Delete the account \"$name\"? This cannot be undone.';
  }

  @override
  String get newAccount => 'New account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get accountTypeLabel => 'Type';

  @override
  String get openingBalanceLabel => 'Opening balance (Ft)';

  @override
  String get invalidAmount => 'Invalid amount';

  @override
  String get accountTypeChecking => 'Checking';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeCreditCard => 'Credit card';

  @override
  String get accountTypeSavings => 'Savings';

  @override
  String get budgetTitle => 'Budget';

  @override
  String get assignedColumn => 'Assigned';

  @override
  String get activityColumn => 'Activity';

  @override
  String get availableColumn => 'Available';

  @override
  String get otherCategories => 'Other categories';

  @override
  String get categoriesEmpty => 'No categories yet, add one';

  @override
  String get deleteCategoryTitle => 'Delete category';

  @override
  String deleteCategoryConfirm(String name) {
    return 'Delete the category \"$name\"? Its transactions are kept, but become uncategorized.';
  }

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get groupOptionalLabel => 'Group (optional)';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get accountLabel => 'Account';

  @override
  String get categoryLabel => 'Category';

  @override
  String get allAccounts => 'All accounts';

  @override
  String get allCategories => 'All categories';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get searchLabel => 'Search (payee, memo)';

  @override
  String get transactionsEmpty => 'No transactions yet, record one';

  @override
  String get unknownAccount => 'Unknown account';

  @override
  String get unknownCategory => 'Unknown category';

  @override
  String get noPayee => '(no payee)';

  @override
  String get deleteTransactionTitle => 'Delete transaction';

  @override
  String get deleteTransactionConfirm => 'Delete this transaction?';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get amountLabel => 'Amount (Ft)';

  @override
  String get accountRequired => 'Account is required';

  @override
  String get amountRequired => 'Amount is required';

  @override
  String get amountMustBePositive => 'Enter a positive whole amount';

  @override
  String get dateLabel => 'Date';

  @override
  String get payeeLabel => 'Payee';

  @override
  String get memoOptionalLabel => 'Memo (optional)';

  @override
  String get record => 'Record';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get spendingByCategory => 'Spending by category';

  @override
  String spendingLastMonths(int count) {
    return 'Spending in the last $count months';
  }

  @override
  String get noSpendingThisMonth => 'No spending this month.';

  @override
  String get noSpendingRecentMonths => 'No spending in recent months.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appLockToggle => 'App lock';

  @override
  String get appLockToggleSubtitle =>
      'PIN code and biometric authentication to open the app';

  @override
  String get changePin => 'Change PIN';

  @override
  String get setPinTitle => 'Set PIN';

  @override
  String get currentPinLabel => 'Current PIN';

  @override
  String get newPinLabel => 'New PIN (4-6 digits)';

  @override
  String get confirmPinLabel => 'Confirm new PIN';

  @override
  String get pinInvalidFormat => 'The PIN must be 4-6 digits';

  @override
  String get pinMismatch => 'The two PINs do not match';

  @override
  String get pinIncorrect => 'Incorrect PIN';

  @override
  String get pinSaved => 'PIN saved';

  @override
  String get lockScreenTitle => 'The app is locked';

  @override
  String get pinLabel => 'PIN';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockWithBiometrics => 'Unlock with biometrics';

  @override
  String get biometricReason => 'Unlock the budget app';

  @override
  String get onboardingWelcomeTitle => 'Welcome to envelope budgeting!';

  @override
  String get onboardingWelcomeBody =>
      'Give every forint a job: assign your money to categories (envelopes), so you always know what you can spend on.';

  @override
  String get onboardingBudgetTitle => 'Budget and categories';

  @override
  String get onboardingBudgetBody =>
      'On the Budget screen you assign money to categories. Ready to assign shows how much is still unassigned.';

  @override
  String get onboardingTrackTitle => 'Accounts and transactions';

  @override
  String get onboardingTrackBody =>
      'Record your expenses and income — account balances and categories update instantly, and reports show your spending.';

  @override
  String get onboardingAccountStepTitle => 'Create your first account';

  @override
  String get onboardingAccountStepBody =>
      'Enter the account\'s name, type and current balance — this becomes your initial ready-to-assign money.';

  @override
  String get onboardingCategoriesStepTitle => 'Pick starter categories';

  @override
  String get onboardingCategoriesStepBody =>
      'You can change or extend these at any time.';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get templateHousing => 'Housing';

  @override
  String get templateGroceries => 'Groceries';

  @override
  String get templateTransport => 'Transport';

  @override
  String get templateHealth => 'Health';

  @override
  String get templateEntertainment => 'Entertainment';

  @override
  String get templateSavings => 'Savings';
}
