// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Msrofy';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryDining => 'Dining & Coffee';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryBills => 'Bills & Phone';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryFun => 'Entertainment';

  @override
  String get categoryFamily => 'Family & Gifts';

  @override
  String get categorySubscriptions => 'Subscriptions';

  @override
  String get categoryOther => 'Other';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categoryFreelance => 'Freelance';

  @override
  String get categoryGiftIncome => 'Gift';

  @override
  String get categoryRefund => 'Refund';

  @override
  String get categoryOtherIncome => 'Other';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String dateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get logoLabel => 'Msrofy logo';

  @override
  String get transfer => 'Transfer';

  @override
  String transferRoute(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String spokenExpense(String amount) {
    return 'Expense $amount';
  }

  @override
  String spokenIncome(String amount) {
    return 'Income $amount';
  }

  @override
  String spokenNegative(String amount) {
    return 'Minus $amount';
  }

  @override
  String get invalidAmount => 'Enter a valid amount';

  @override
  String get tabHome => 'Home';

  @override
  String get tabActivity => 'Activity';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabWallets => 'Wallets';

  @override
  String get navigation => 'Navigation';

  @override
  String get addTxn => 'Add transaction';

  @override
  String get openFailedTitle => 'Couldn\'t open your data';

  @override
  String get openFailedBody =>
      'Nothing was deleted. Make sure your phone has free space, then try again.';

  @override
  String get retry => 'Try again';
}
