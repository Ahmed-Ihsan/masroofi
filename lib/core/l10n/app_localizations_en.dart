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

  @override
  String get deleteDigit => 'Delete digit';

  @override
  String get decimalPoint => 'Decimal point';

  @override
  String get newTxn => 'New transaction';

  @override
  String get editTxn => 'Edit transaction';

  @override
  String get deleteTxn => 'Delete transaction';

  @override
  String get txnNotFound => 'This transaction no longer exists';

  @override
  String get txnType => 'Transaction type';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get category => 'Category';

  @override
  String get allShort => 'All';

  @override
  String get allCategories => 'All categories';

  @override
  String get wallet => 'Wallet';

  @override
  String get date => 'Date';

  @override
  String get note => 'Note';

  @override
  String get fromWallet => 'From wallet';

  @override
  String get toWallet => 'To wallet';

  @override
  String get swapWallets => 'Swap wallets';

  @override
  String get needSecondWallet => 'A transfer needs two wallets.';

  @override
  String get addSecondWallet => 'Add a second wallet';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saveTransfer => 'Save transfer';

  @override
  String get saved => 'Saved';

  @override
  String get deleteFailed => 'Couldn\'t delete. Try again.';

  @override
  String get undoFailed => 'Couldn\'t undo the deletion.';

  @override
  String get txnDeleted => 'Transaction deleted';

  @override
  String get undo => 'Undo';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'What you changed on this page won\'t be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String budgetOfCategory(String category) {
    return '$category budget';
  }

  @override
  String get budgetOfMonth => 'overall budget';

  @override
  String budgetNear(String percent, String budget) {
    return 'You\'ve spent $percent of your $budget';
  }

  @override
  String budgetReached(String budget) {
    return 'You\'ve reached the limit of your $budget';
  }

  @override
  String budgetOver(String budget, String amount) {
    return 'You\'re $amount over your $budget';
  }

  @override
  String get budgetLink => 'Budget';

  @override
  String get newCategory => 'New category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get name => 'Name';

  @override
  String get icon => 'Icon';

  @override
  String get saveCategory => 'Save category';

  @override
  String get iconCoffee => 'Coffee';

  @override
  String get iconFood => 'Restaurant';

  @override
  String get iconCart => 'Basket';

  @override
  String get iconBag => 'Bag';

  @override
  String get iconCar => 'Car';

  @override
  String get iconBuilding => 'Building';

  @override
  String get iconEducation => 'Education';

  @override
  String get iconGames => 'Games';

  @override
  String get iconGift => 'Gift';

  @override
  String get iconHealth => 'Health';

  @override
  String get iconPhone => 'Phone';

  @override
  String get iconLaptop => 'Laptop';

  @override
  String get iconCurrent => 'Current icon';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorAqua => 'Turquoise';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorViolet => 'Violet';

  @override
  String get colorRed => 'Red';

  @override
  String get colorGray => 'Gray';

  @override
  String get noteLabel => 'Something to remember it by';

  @override
  String get settings => 'Settings';

  @override
  String get canSpendToday => 'You can spend today';

  @override
  String get overDayBy => 'Over today\'s share by';

  @override
  String get overMonthBy => 'Over your budget by';

  @override
  String spentOfShare(String spent, String share) {
    return 'Spent $spent of today\'s $share';
  }

  @override
  String spentOf(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String firstBudgetRange(String range) {
    return 'Your first budget: $range';
  }

  @override
  String leftThisMonth(String amount, String date) {
    return '$amount left of your budget until $date';
  }

  @override
  String tomorrowShare(String amount) {
    return 'Tomorrow\'s share: $amount';
  }

  @override
  String get nothingLeft => 'Nothing left of your budget';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get dailySpending => 'Spending on each day of the budget period';

  @override
  String get setBudgetPrompt =>
      'Set your budget to see how much you can spend each day';

  @override
  String get setBudget => 'Set budget';

  @override
  String incomeOfMonth(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'Period\'s income',
      'other': 'Month\'s income',
    });
    return '$_temp0';
  }

  @override
  String expenseOfMonth(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'Period\'s spending',
      'other': 'Month\'s spending',
    });
    return '$_temp0';
  }

  @override
  String get nearBudgets => 'Budgets near their limit';

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOverBy(String amount) {
    return '$amount over';
  }

  @override
  String get recentTxns => 'Recent transactions';

  @override
  String get seeAll => 'See all';

  @override
  String get firstTxnTitle => 'Record your first expense';

  @override
  String get firstTxnBody => 'Tap +, type the amount and pick a category.';

  @override
  String detailWithDay(String detail, String day) {
    return '$detail, $day';
  }

  @override
  String get activitySubtitle => 'All your spending in one place';

  @override
  String get searchTxns => 'Search notes and categories';

  @override
  String get groupBy => 'Group transactions';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String groupSpent(String amount) {
    return 'Spent $amount';
  }

  @override
  String get filter => 'Filter';

  @override
  String get filterOn => 'Filter, on';

  @override
  String get filterTitle => 'Filter transactions';

  @override
  String get filterType => 'Type';

  @override
  String get allTypes => 'All';

  @override
  String get period => 'Period';

  @override
  String get thisMonth => 'This month';

  @override
  String get lastMonth => 'Last month';

  @override
  String get pickDates => 'Choose dates';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get noTxns => 'No transactions yet';

  @override
  String get noResults => 'No matching results';

  @override
  String get clearFilter => 'Clear filters';

  @override
  String get statsSubtitle => 'Where your money went';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get totalSpent => 'Total spent';

  @override
  String spentLess(String percent) {
    return '$percent less';
  }

  @override
  String spentMore(String percent) {
    return '$percent more';
  }

  @override
  String get spentSame => 'The same';

  @override
  String thanPeriod(String period) {
    return 'than $period';
  }

  @override
  String asPeriod(String period) {
    return 'as $period';
  }

  @override
  String firstDaysOf(int count, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the first $count days of $period',
      one: 'the first day of $period',
    );
    return '$_temp0';
  }

  @override
  String get previousWeek => 'the previous week';

  @override
  String yearNamed(String year) {
    return '$year';
  }

  @override
  String get nothingToCompare => 'No earlier spending to compare with';

  @override
  String get averagePerDay => 'Average per day';

  @override
  String get spendingBreakdown => 'Spending breakdown';

  @override
  String get otherCategories => 'Other';

  @override
  String get listSeparator => ', ';

  @override
  String get noSpendingTitle => 'No spending in this period';

  @override
  String get noSpendingBody =>
      'Choose another period, or tap + to add an expense.';

  @override
  String get walletsSubtitle => 'All your money in one place';

  @override
  String get addWallet => 'Add wallet';

  @override
  String get totalBalance => 'Total balance';

  @override
  String walletSpent(String period, String amount) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'Spent this period $amount',
      'other': 'Spent this month $amount',
    });
    return '$_temp0';
  }

  @override
  String walletNotSpent(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'No spending this period',
      'other': 'No spending this month',
    });
    return '$_temp0';
  }

  @override
  String get transferBetween => 'Transfer between wallets';

  @override
  String get archivedItems => 'Archived';

  @override
  String get restoreItem => 'Restore';

  @override
  String get restoreFailed => 'Could not restore it. Try again.';

  @override
  String get currentBalance => 'Current balance';

  @override
  String walletIn(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'In this period',
      'other': 'In this month',
    });
    return '$_temp0';
  }

  @override
  String walletOut(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'Out this period',
      'other': 'Out this month',
    });
    return '$_temp0';
  }

  @override
  String get transferFromThis => 'Transfer from this wallet';

  @override
  String transferTo(String wallet) {
    return 'To $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'From $wallet';
  }

  @override
  String get walletNoTxns => 'No transactions in this wallet';

  @override
  String get walletNotFound => 'This wallet no longer exists';

  @override
  String get newWallet => 'New wallet';

  @override
  String get editWallet => 'Edit wallet';

  @override
  String get openingBalance => 'Opening balance';

  @override
  String get openingBalanceHelp =>
      'What it held before the first transaction you added';

  @override
  String get archiveWallet => 'Archive wallet';

  @override
  String archiveTitle(String wallet) {
    return 'Archive “$wallet”?';
  }

  @override
  String archiveBody(String amount) {
    return 'Its balance of $amount will leave your total balance. You can restore it at any time.';
  }

  @override
  String get archive => 'Archive';

  @override
  String get archiveFailed => 'Could not archive it. Try again.';

  @override
  String get walletArchived => 'Wallet archived';

  @override
  String get deleteWallet => 'Delete wallet';

  @override
  String deleteWalletTitle(String wallet) {
    return 'Delete “$wallet”?';
  }

  @override
  String get deleteWalletBody => 'This cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get walletDeleted => 'Wallet deleted';

  @override
  String get cancel => 'Cancel';

  @override
  String get onlyActiveWallet =>
      'This is your only active wallet, so it cannot be archived or deleted.';

  @override
  String get budgets => 'Budgets';

  @override
  String budgetOfNamedMonth(String month) {
    return '$month budget';
  }

  @override
  String get editMonthBudget => 'Edit overall budget';

  @override
  String get leftOfBudget => 'left';

  @override
  String get aboveBudget => 'over budget';

  @override
  String fullBudgetStarts(String date) {
    return 'The full budget starts on $date';
  }

  @override
  String get categoryBudgets => 'Category budgets';

  @override
  String amountOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String get addCategoryBudget => 'Add a category budget';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String categoriesAboveMonth(String sum, String total) {
    return 'Category budgets add up to $sum, more than the overall budget of $total';
  }

  @override
  String get amountPerMonth => 'Amount for the whole period';

  @override
  String spentThisMonth(String spent) {
    return 'Spent $spent this period';
  }

  @override
  String budgetWillLeave(String spent, String left) {
    return 'Spent $spent this period, which leaves $left';
  }

  @override
  String budgetWillPass(String spent, String over) {
    return 'Spent $spent this period, which is $over over';
  }

  @override
  String firstMonthWillLeave(String range, String budget, String left) {
    return '$range: your budget is $budget, with $left left';
  }

  @override
  String firstMonthWillPass(String range, String budget, String over) {
    return '$range: your budget is $budget, and you\'re $over over';
  }

  @override
  String get deleteBudget => 'Delete this budget';

  @override
  String deleteBudgetTitle(String budget) {
    return 'Delete “$budget”?';
  }

  @override
  String get deleteBudgetBody =>
      'Your transactions stay. This cannot be undone.';

  @override
  String get budgetDeleted => 'Budget deleted';

  @override
  String get categories => 'Categories';

  @override
  String get categoryTypes => 'Category type';

  @override
  String get archiveCategory => 'Archive category';

  @override
  String get categoryArchived => 'Category archived';

  @override
  String get onlyActiveCategory =>
      'This is your only active category of this type, so it cannot be archived.';

  @override
  String get money => 'Money';

  @override
  String get appearance => 'Appearance and language';

  @override
  String get security => 'Security';

  @override
  String get data => 'Data';

  @override
  String get about => 'About';

  @override
  String get currency => 'Currency';

  @override
  String get currencyLocked => 'Fixed once you\'ve added data';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get weekStart => 'Week starts on';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get monday => 'Monday';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockHint => 'With your fingerprint or device PIN';

  @override
  String get appLockUnavailable => 'Set up a screen lock on your phone first';

  @override
  String get appLockStopped =>
      'App lock was turned off because your phone has no screen lock';

  @override
  String get lockTitle => 'Msrofy is locked';

  @override
  String get lockHint => 'Use your fingerprint or device PIN';

  @override
  String get lockPromptTitle => 'Confirm it\'s you';

  @override
  String get unlock => 'Unlock';

  @override
  String get version => 'Version';

  @override
  String get deleteAll => 'Delete all data';

  @override
  String get deleteAllTitle => 'Delete all data?';

  @override
  String deleteAllBody(String items) {
    return 'This will be deleted from this phone: $items. This cannot be undone.';
  }

  @override
  String get deleteAllBodyEmpty =>
      'Everything you\'ve added on this phone will be deleted. This cannot be undone.';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wallets',
      one: '1 wallet',
    );
    return '$_temp0';
  }

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count budgets',
      one: '1 budget',
    );
    return '$_temp0';
  }

  @override
  String listAnd(String items, String item) {
    return '$items, $item';
  }

  @override
  String listLast(String items, String item) {
    return '$items and $item';
  }

  @override
  String get deleteWord => 'delete';

  @override
  String deleteWordLabel(String word) {
    return 'Type “$word” to confirm';
  }

  @override
  String get privacy => 'Privacy policy';

  @override
  String get privacyTitle => 'Your data is on your phone only.';

  @override
  String get privacyKept => 'What we keep';

  @override
  String get privacyKeptBody =>
      'The wallets, transactions and budgets you enter, in the app\'s storage on your phone.';

  @override
  String get privacyNever => 'What we never do';

  @override
  String get privacyNeverBody =>
      'No ads, no tracking, and no server that receives your data.';

  @override
  String get privacyDelete => 'Deleting your data';

  @override
  String get privacyDeleteBody => 'In Settings, choose “Delete all data”.';

  @override
  String get generalBudget => 'Overall budget';

  @override
  String get budgetPeriod => 'Budget period';

  @override
  String get calendarMonth => 'Calendar month';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get periodAbout =>
      'Pick the days from your salary to the next one, 40 days at most. A new period of the same length then starts by itself.';

  @override
  String get choosePeriod => 'Choose dates';

  @override
  String get useCalendarMonth => 'Go back to the calendar month';

  @override
  String get periodTooLong =>
      'The period is longer than 40 days. Choose a closer date.';

  @override
  String get periodWithoutToday => 'The period must include today.';
}
