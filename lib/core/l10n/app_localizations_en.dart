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

  @override
  String get languageGroup => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get welcomeTitle => 'Know where your money goes';

  @override
  String get welcomeBody =>
      'Log what you spend in seconds, and see how much you can spend today.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomePrivacy => 'No sign-in. Your data stays on your phone.';

  @override
  String onboardingStep(int step, int count) {
    return 'Step $step of $count';
  }

  @override
  String get next => 'Next';

  @override
  String get currencyTitle => 'What\'s your currency?';

  @override
  String get currencySearch => 'Search by name or code';

  @override
  String get currencySuggested => 'Suggested for you';

  @override
  String get currencyArab => 'Arab currencies';

  @override
  String get currencyOthers => 'Other currencies';

  @override
  String get currencyNoMatch => 'No matching currency';

  @override
  String get currencyLockNote => 'It can\'t be changed once you\'ve added data';

  @override
  String get firstWalletTitle => 'Add your first wallet';

  @override
  String get walletDefaultName => 'Cash';

  @override
  String get walletCurrentBalance => 'Current balance';

  @override
  String get walletName => 'Wallet name';

  @override
  String get walletBalanceNow => 'How much is in it now?';

  @override
  String get color => 'Color';

  @override
  String get walletColorGroup => 'Card color';

  @override
  String get walletColorLime => 'Lime';

  @override
  String get walletColorSky => 'Sky';

  @override
  String get walletColorCoal => 'Charcoal';

  @override
  String get walletColorCoral => 'Coral';

  @override
  String get walletColorViolet => 'Violet';

  @override
  String get walletColorSand => 'Sand';

  @override
  String get firstBudgetTitle => 'How much do you want to spend a month?';

  @override
  String get firstBudgetBody =>
      'We split it over the days, and show how much you can spend each day.';

  @override
  String get monthBudget => 'Monthly budget';

  @override
  String budgetPerDay(String amount) {
    return 'That\'s about $amount a day';
  }

  @override
  String get startUsing => 'Start using Msrofy';

  @override
  String get skipNow => 'Skip for now';

  @override
  String get saveFailed => 'Couldn\'t save. Try again.';
}
