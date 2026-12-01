// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Manager';

  @override
  String get welcome => 'Welcome To Manager!';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get enterUsername => 'Enter your username';

  @override
  String get enterPassword => 'Enter your password';

  @override
  String get logIn => 'Log in';

  @override
  String get logOut => 'Log out';

  @override
  String get demoAccount => 'Demo account: demo / demo123';

  @override
  String get errorWrongCredentials => 'Wrong username or password.';

  @override
  String get errorServerUnreachable =>
      'Can\'t reach the server. Is it running?';

  @override
  String get errorLoginFailed => 'Could not log in. Try again.';

  @override
  String get errorSessionExpired => 'Your session has expired. Log in again.';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get totalBalance => 'Total Balance';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get expense => 'Expense';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String transactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get noTransactions => 'No transactions yet.';

  @override
  String get noTransactionsHint => 'No transactions yet. Tap + to add one.';

  @override
  String get addTransaction => 'Add transaction';

  @override
  String get errorLoadTransactions => 'Could not load transactions.';

  @override
  String get errorLoadBudgets => 'Could not load budgets.';

  @override
  String get retry => 'Retry';

  @override
  String get offlineBanner =>
      'You\'re offline. Showing saved data, pull down to try again.';

  @override
  String get transactionTitle => 'Transaction';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteQuestion => 'Delete this transaction?';

  @override
  String get errorDelete => 'Could not delete the transaction.';

  @override
  String get transactionGone => 'This transaction no longer exists.';

  @override
  String get category => 'Category';

  @override
  String get date => 'Date';

  @override
  String get type => 'Type';

  @override
  String get note => 'Note';

  @override
  String get newTransaction => 'New transaction';

  @override
  String get editTransaction => 'Edit transaction';

  @override
  String get title => 'Title';

  @override
  String get amount => 'Amount';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get save => 'Save';

  @override
  String get errorSave => 'Could not save. Try again.';

  @override
  String get titleRequired => 'Enter a title';

  @override
  String titleTooLong(int max) {
    return 'Use at most $max characters';
  }

  @override
  String get amountRequired => 'Enter an amount';

  @override
  String get amountFormat => 'Enter a number such as 12.50';

  @override
  String get amountNotPositive => 'The amount must be greater than 0';

  @override
  String get amountTooLarge => 'The amount is too large';

  @override
  String get noBudgets => 'No budgets yet.';

  @override
  String spentOfLimit(String spent, String limit) {
    return '$spent / $limit';
  }

  @override
  String overBy(String amount) {
    return 'Over by $amount';
  }

  @override
  String signedInAs(String username) {
    return 'Signed in as $username';
  }

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get savedOnDevice => 'Saved on this device only.';

  @override
  String get receipt => 'Receipt';

  @override
  String get noReceipt => 'No receipt yet.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get receiptSaved => 'Receipt saved.';

  @override
  String get receiptUploadFailed => 'Could not upload the receipt. Try again.';

  @override
  String get receiptLoadFailed => 'Could not load the receipt.';

  @override
  String get photoDenied =>
      'No access to the camera or photos. You can allow it in the system settings.';

  @override
  String get photoUnavailable =>
      'The camera or gallery is not available on this device.';

  @override
  String receiptPhotoLabel(String title) {
    return 'Photo of the receipt for $title';
  }

  @override
  String get categorySalary => 'Salary';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryEatingOut => 'Eating out';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categorySubscriptions => 'Subscriptions';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryPets => 'Pets';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryOther => 'Other';

  @override
  String get language => 'Language';
}
