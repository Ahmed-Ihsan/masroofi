// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'مصروفي';

  @override
  String get categoryGroceries => 'بقالة';

  @override
  String get categoryDining => 'مطاعم وقهوة';

  @override
  String get categoryTransport => 'مواصلات';

  @override
  String get categoryHousing => 'سكن';

  @override
  String get categoryBills => 'فواتير واتصالات';

  @override
  String get categoryHealth => 'صحة';

  @override
  String get categoryShopping => 'تسوق';

  @override
  String get categoryEducation => 'تعليم';

  @override
  String get categoryFun => 'ترفيه';

  @override
  String get categoryFamily => 'عائلة وهدايا';

  @override
  String get categorySubscriptions => 'اشتراكات';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get categorySalary => 'راتب';

  @override
  String get categoryFreelance => 'عمل حر';

  @override
  String get categoryGiftIncome => 'هدية';

  @override
  String get categoryRefund => 'استرداد';

  @override
  String get categoryOtherIncome => 'أخرى';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String dateRange(String start, String end) {
    return 'من $start إلى $end';
  }

  @override
  String get back => 'رجوع';

  @override
  String get close => 'إغلاق';

  @override
  String get logoLabel => 'شعار مصروفي';

  @override
  String get transfer => 'تحويل';

  @override
  String transferRoute(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String spokenExpense(String amount) {
    return 'مصروف $amount';
  }

  @override
  String spokenIncome(String amount) {
    return 'دخل $amount';
  }

  @override
  String spokenNegative(String amount) {
    return 'سالب $amount';
  }

  @override
  String get invalidAmount => 'اكتب مبلغًا صحيحًا';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabActivity => 'الحركات';

  @override
  String get tabStats => 'الإحصائيات';

  @override
  String get tabWallets => 'المحافظ';

  @override
  String get navigation => 'التنقل';

  @override
  String get addTxn => 'إضافة حركة';

  @override
  String get openFailedTitle => 'تعذّر فتح بياناتك';

  @override
  String get openFailedBody =>
      'لم يُحذف شيء. تأكد من وجود مساحة فارغة في هاتفك، ثم أعد المحاولة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get languageGroup => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get welcomeTitle => 'اعرف أين يذهب مصروفك';

  @override
  String get welcomeBody => 'سجّل ما تصرفه في ثوانٍ، واعرف كم تقدر تصرف اليوم.';

  @override
  String get welcomeStart => 'ابدأ';

  @override
  String get welcomePrivacy => 'بدون تسجيل دخول. بياناتك على هاتفك.';

  @override
  String onboardingStep(int step, int count) {
    return 'الخطوة $step من $count';
  }

  @override
  String get next => 'التالي';

  @override
  String get currencyTitle => 'ما عملتك؟';

  @override
  String get currencySearch => 'ابحث بالاسم أو الرمز';

  @override
  String get currencySuggested => 'مقترحة لك';

  @override
  String get currencyArab => 'العملات العربية';

  @override
  String get currencyOthers => 'بقية العملات';

  @override
  String get currencyNoMatch => 'لا توجد عملة مطابقة';

  @override
  String get currencyLockNote => 'لا يمكن تغييرها بعد تسجيل بيانات';

  @override
  String get firstWalletTitle => 'أضف أول محفظة';

  @override
  String get walletDefaultName => 'كاش';

  @override
  String get walletCurrentBalance => 'رصيدك الحالي';

  @override
  String get walletName => 'اسم المحفظة';

  @override
  String get walletBalanceNow => 'كم فيها الآن؟';

  @override
  String get color => 'اللون';

  @override
  String get walletColorGroup => 'لون البطاقة';

  @override
  String get walletColorLime => 'ليموني';

  @override
  String get walletColorSky => 'سماوي';

  @override
  String get walletColorCoal => 'فحمي';

  @override
  String get walletColorCoral => 'مرجاني';

  @override
  String get walletColorViolet => 'بنفسجي';

  @override
  String get walletColorSand => 'رملي';

  @override
  String get firstBudgetTitle => 'كم تريد أن تصرف في الشهر؟';

  @override
  String get firstBudgetBody =>
      'نقسم المبلغ على الأيام، ونعرض لك كم تقدر تصرف كل يوم.';

  @override
  String get monthBudget => 'ميزانية الشهر';

  @override
  String budgetPerDay(String amount) {
    return 'يعني تقريبًا $amount في اليوم';
  }

  @override
  String get startUsing => 'ابدأ الاستخدام';

  @override
  String get skipNow => 'تخطَّ الآن';

  @override
  String get saveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get deleteDigit => 'مسح رقم';

  @override
  String get decimalPoint => 'فاصلة عشرية';

  @override
  String get newTxn => 'حركة جديدة';

  @override
  String get editTxn => 'تعديل الحركة';

  @override
  String get deleteTxn => 'حذف الحركة';

  @override
  String get txnNotFound => 'لم نجد هذه الحركة';

  @override
  String get txnType => 'نوع الحركة';

  @override
  String get expense => 'مصروف';

  @override
  String get income => 'دخل';

  @override
  String get category => 'الفئة';

  @override
  String get allShort => 'الكل';

  @override
  String get allCategories => 'كل الفئات';

  @override
  String get wallet => 'المحفظة';

  @override
  String get date => 'التاريخ';

  @override
  String get note => 'ملاحظة';

  @override
  String get fromWallet => 'من محفظة';

  @override
  String get toWallet => 'إلى محفظة';

  @override
  String get swapWallets => 'اعكس المحفظتين';

  @override
  String get needSecondWallet => 'التحويل يحتاج محفظتين.';

  @override
  String get addSecondWallet => 'أضف محفظة ثانية';

  @override
  String get save => 'حفظ';

  @override
  String get saveChanges => 'حفظ التعديل';

  @override
  String get saveTransfer => 'حفظ التحويل';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get deleteFailed => 'تعذّر الحذف. حاول مرة أخرى.';

  @override
  String get undoFailed => 'تعذّر التراجع عن الحذف.';

  @override
  String get txnDeleted => 'تم حذف الحركة';

  @override
  String get undo => 'تراجع';

  @override
  String get discardTitle => 'تجاهل التعديلات؟';

  @override
  String get discardBody => 'لن يُحفظ ما غيّرته في هذه الصفحة.';

  @override
  String get discard => 'تجاهل';

  @override
  String get keepEditing => 'متابعة التعديل';

  @override
  String budgetOfCategory(String category) {
    return 'ميزانية $category';
  }

  @override
  String get budgetOfMonth => 'الميزانية العامة';

  @override
  String budgetNear(String percent, String budget) {
    return 'صرفت $percent من $budget';
  }

  @override
  String budgetReached(String budget) {
    return 'وصلت إلى حد $budget';
  }

  @override
  String budgetOver(String budget, String amount) {
    return 'تجاوزت $budget بـ $amount';
  }

  @override
  String get budgetLink => 'الميزانية';

  @override
  String get newCategory => 'فئة جديدة';

  @override
  String get editCategory => 'تعديل الفئة';

  @override
  String get name => 'الاسم';

  @override
  String get icon => 'الأيقونة';

  @override
  String get saveCategory => 'حفظ الفئة';

  @override
  String get iconCoffee => 'قهوة';

  @override
  String get iconFood => 'مطعم';

  @override
  String get iconCart => 'سلة';

  @override
  String get iconBag => 'حقيبة';

  @override
  String get iconCar => 'سيارة';

  @override
  String get iconBuilding => 'مبنى';

  @override
  String get iconEducation => 'تعليم';

  @override
  String get iconGames => 'ألعاب';

  @override
  String get iconGift => 'هدية';

  @override
  String get iconHealth => 'صحة';

  @override
  String get iconPhone => 'هاتف';

  @override
  String get iconLaptop => 'حاسوب';

  @override
  String get iconCurrent => 'الأيقونة الحالية';

  @override
  String get colorBlue => 'أزرق';

  @override
  String get colorOrange => 'برتقالي';

  @override
  String get colorAqua => 'فيروزي';

  @override
  String get colorYellow => 'أصفر';

  @override
  String get colorPink => 'وردي';

  @override
  String get colorGreen => 'أخضر';

  @override
  String get colorViolet => 'بنفسجي';

  @override
  String get colorRed => 'أحمر';

  @override
  String get colorGray => 'رمادي';

  @override
  String get noteLabel => 'اكتب ما يذكّرك بهذه الحركة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get canSpendToday => 'تقدر تصرف اليوم';

  @override
  String get overDayBy => 'تجاوزت حصة اليوم بـ';

  @override
  String get overMonthBy => 'تجاوزت ميزانيتك بـ';

  @override
  String spentOfShare(String spent, String share) {
    return 'صرفت $spent من حصة اليوم $share';
  }

  @override
  String spentOf(String spent, String limit) {
    return 'صرفت $spent من $limit';
  }

  @override
  String firstBudgetRange(String range) {
    return 'أول ميزانية لك: $range';
  }

  @override
  String leftThisMonth(String amount, String date) {
    return 'باقي $amount من ميزانيتك حتى $date';
  }

  @override
  String tomorrowShare(String amount) {
    return 'حصة الغد $amount';
  }

  @override
  String get nothingLeft => 'لم يبقَ شيء من ميزانيتك';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count يوم',
      many: 'بقي $count يومًا',
      few: 'بقي $count أيام',
      two: 'بقي يومان',
      one: 'بقي يوم واحد',
      zero: 'لم يبقَ أي يوم',
    );
    return '$_temp0';
  }

  @override
  String get dailySpending => 'مصروف كل يوم من فترة الميزانية';

  @override
  String get setBudgetPrompt => 'حدد ميزانيتك لتعرف كم تقدر تصرف كل يوم';

  @override
  String get setBudget => 'حدد الميزانية';

  @override
  String incomeOfMonth(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'دخل الفترة',
      'other': 'دخل الشهر',
    });
    return '$_temp0';
  }

  @override
  String expenseOfMonth(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'مصروف الفترة',
      'other': 'مصروف الشهر',
    });
    return '$_temp0';
  }

  @override
  String get nearBudgets => 'ميزانيات قريبة من الحد';

  @override
  String budgetLeft(String amount) {
    return 'باقي $amount';
  }

  @override
  String budgetOverBy(String amount) {
    return 'تجاوزت $amount';
  }

  @override
  String get recentTxns => 'آخر الحركات';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get firstTxnTitle => 'سجّل أول مصروف';

  @override
  String get firstTxnBody => 'اضغط زر + واكتب المبلغ واختر الفئة.';

  @override
  String detailWithDay(String detail, String day) {
    return '$detail، $day';
  }

  @override
  String get activitySubtitle => 'كل مصاريفك في مكان واحد';

  @override
  String get searchTxns => 'ابحث في الملاحظات والفئات';

  @override
  String get groupBy => 'تجميع الحركات';

  @override
  String get daily => 'يومي';

  @override
  String get weekly => 'أسبوعي';

  @override
  String get monthly => 'شهري';

  @override
  String groupSpent(String amount) {
    return 'مصروف $amount';
  }

  @override
  String get filter => 'فلترة';

  @override
  String get filterOn => 'فلترة، مفعّلة';

  @override
  String get filterTitle => 'فلترة الحركات';

  @override
  String get filterType => 'النوع';

  @override
  String get allTypes => 'الكل';

  @override
  String get period => 'الفترة';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get lastMonth => 'الشهر السابق';

  @override
  String get pickDates => 'اختر التاريخ';

  @override
  String get clear => 'مسح';

  @override
  String get apply => 'تطبيق';

  @override
  String get noTxns => 'لا توجد حركات بعد';

  @override
  String get noResults => 'لا نتائج مطابقة';

  @override
  String get clearFilter => 'مسح الفلترة';

  @override
  String get statsSubtitle => 'أين ذهب مصروفك';

  @override
  String get week => 'أسبوع';

  @override
  String get month => 'شهر';

  @override
  String get year => 'سنة';

  @override
  String get previousPeriod => 'الفترة السابقة';

  @override
  String get nextPeriod => 'الفترة التالية';

  @override
  String get totalSpent => 'إجمالي المصروف';

  @override
  String spentLess(String percent) {
    return 'أقل بـ $percent';
  }

  @override
  String spentMore(String percent) {
    return 'أكثر بـ $percent';
  }

  @override
  String get spentSame => 'مثل';

  @override
  String thanPeriod(String period) {
    return 'من $period';
  }

  @override
  String asPeriod(String period) {
    return '$period';
  }

  @override
  String firstDaysOf(int count, String period) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أول $count يوم في $period',
      many: 'أول $count يومًا في $period',
      few: 'أول $count أيام في $period',
      two: 'أول يومين في $period',
      one: 'أول يوم في $period',
      zero: '$period',
    );
    return '$_temp0';
  }

  @override
  String get previousWeek => 'الأسبوع السابق';

  @override
  String yearNamed(String year) {
    return 'سنة $year';
  }

  @override
  String get nothingToCompare => 'لا يوجد مصروف سابق للمقارنة';

  @override
  String get averagePerDay => 'متوسط الصرف في اليوم';

  @override
  String get spendingBreakdown => 'توزيع المصروف';

  @override
  String get otherCategories => 'أخرى';

  @override
  String get listSeparator => '، ';

  @override
  String get noSpendingTitle => 'لا مصروف في هذه الفترة';

  @override
  String get noSpendingBody => 'اختر فترة أخرى، أو سجّل مصروفًا بزر +.';

  @override
  String get walletsSubtitle => 'كل أموالك في مكان واحد';

  @override
  String get addWallet => 'إضافة محفظة';

  @override
  String get totalBalance => 'إجمالي الرصيد';

  @override
  String walletSpent(String period, String amount) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'مصروف الفترة $amount',
      'other': 'مصروف الشهر $amount',
    });
    return '$_temp0';
  }

  @override
  String walletNotSpent(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'لا مصروف في هذه الفترة',
      'other': 'لا مصروف هذا الشهر',
    });
    return '$_temp0';
  }

  @override
  String get transferBetween => 'تحويل بين محفظتين';

  @override
  String get archivedItems => 'المؤرشفة';

  @override
  String get restoreItem => 'استرجاع';

  @override
  String get restoreFailed => 'تعذّر الاسترجاع. حاول مرة أخرى.';

  @override
  String get currentBalance => 'الرصيد الحالي';

  @override
  String walletIn(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'دخل إليها في هذه الفترة',
      'other': 'دخل إليها هذا الشهر',
    });
    return '$_temp0';
  }

  @override
  String walletOut(String period) {
    String _temp0 = intl.Intl.selectLogic(period, {
      'custom': 'خرج منها في هذه الفترة',
      'other': 'خرج منها هذا الشهر',
    });
    return '$_temp0';
  }

  @override
  String get transferFromThis => 'تحويل من هذه المحفظة';

  @override
  String transferTo(String wallet) {
    return 'إلى $wallet';
  }

  @override
  String transferFrom(String wallet) {
    return 'من $wallet';
  }

  @override
  String get walletNoTxns => 'لا توجد حركات في هذه المحفظة';

  @override
  String get walletNotFound => 'لم نجد هذه المحفظة';

  @override
  String get newWallet => 'محفظة جديدة';

  @override
  String get editWallet => 'تعديل المحفظة';

  @override
  String get openingBalance => 'الرصيد الافتتاحي';

  @override
  String get openingBalanceHelp => 'رصيدها قبل أول حركة سجلتها';

  @override
  String get archiveWallet => 'أرشفة المحفظة';

  @override
  String archiveTitle(String wallet) {
    return 'أرشفة «$wallet»؟';
  }

  @override
  String archiveBody(String amount) {
    return 'رصيدها $amount سيخرج من إجمالي الرصيد. يمكنك استرجاعها في أي وقت.';
  }

  @override
  String get archive => 'أرشفة';

  @override
  String get archiveFailed => 'تعذّرت الأرشفة. حاول مرة أخرى.';

  @override
  String get walletArchived => 'تمت أرشفة المحفظة';

  @override
  String get deleteWallet => 'حذف المحفظة';

  @override
  String deleteWalletTitle(String wallet) {
    return 'حذف «$wallet»؟';
  }

  @override
  String get deleteWalletBody => 'لا يمكن التراجع عن حذفها.';

  @override
  String get delete => 'حذف';

  @override
  String get walletDeleted => 'تم حذف المحفظة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get onlyActiveWallet =>
      'هذه محفظتك الوحيدة المستخدمة، فلا يمكن أرشفتها أو حذفها.';

  @override
  String get budgets => 'الميزانيات';

  @override
  String budgetOfNamedMonth(String month) {
    return 'ميزانية $month';
  }

  @override
  String get editMonthBudget => 'تعديل الميزانية العامة';

  @override
  String get leftOfBudget => 'باقي';

  @override
  String get aboveBudget => 'فوق الميزانية';

  @override
  String fullBudgetStarts(String date) {
    return 'الميزانية الكاملة تبدأ في $date';
  }

  @override
  String get categoryBudgets => 'ميزانيات الفئات';

  @override
  String amountOf(String spent, String limit) {
    return '$spent من $limit';
  }

  @override
  String get addCategoryBudget => 'أضف ميزانية لفئة';

  @override
  String get chooseCategory => 'اختر فئة';

  @override
  String categoriesAboveMonth(String sum, String total) {
    return 'مجموع ميزانيات الفئات $sum، وهو أكبر من الميزانية العامة $total';
  }

  @override
  String get amountPerMonth => 'المبلغ للفترة كلها';

  @override
  String spentThisMonth(String spent) {
    return 'صرفت $spent في هذه الفترة';
  }

  @override
  String budgetWillLeave(String spent, String left) {
    return 'صرفت $spent في هذه الفترة، وسيبقى لك $left';
  }

  @override
  String budgetWillPass(String spent, String over) {
    return 'صرفت $spent في هذه الفترة، وستتجاوزها بـ $over';
  }

  @override
  String firstMonthWillLeave(String range, String budget, String left) {
    return '$range: ميزانيتك $budget، وسيبقى لك $left';
  }

  @override
  String firstMonthWillPass(String range, String budget, String over) {
    return '$range: ميزانيتك $budget، وستتجاوزها بـ $over';
  }

  @override
  String get deleteBudget => 'حذف هذه الميزانية';

  @override
  String deleteBudgetTitle(String budget) {
    return 'حذف «$budget»؟';
  }

  @override
  String get deleteBudgetBody =>
      'حركاتك تبقى كما هي. لا يمكن التراجع عن حذف الميزانية.';

  @override
  String get budgetDeleted => 'تم حذف الميزانية';

  @override
  String get categories => 'الفئات';

  @override
  String get categoryTypes => 'نوع الفئات';

  @override
  String get archiveCategory => 'أرشفة الفئة';

  @override
  String get categoryArchived => 'تمت أرشفة الفئة';

  @override
  String get onlyActiveCategory =>
      'هذه فئتك الوحيدة المستخدمة من هذا النوع، فلا يمكن أرشفتها.';

  @override
  String get money => 'المال';

  @override
  String get appearance => 'المظهر واللغة';

  @override
  String get security => 'الأمان';

  @override
  String get data => 'البيانات';

  @override
  String get about => 'عن التطبيق';

  @override
  String get currency => 'العملة';

  @override
  String get currencyLocked => 'ثابتة بعد تسجيل البيانات';

  @override
  String get theme => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get weekStart => 'بداية الأسبوع';

  @override
  String get saturday => 'السبت';

  @override
  String get sunday => 'الأحد';

  @override
  String get monday => 'الاثنين';

  @override
  String get appLock => 'قفل التطبيق';

  @override
  String get appLockHint => 'بالبصمة أو رمز الجهاز';

  @override
  String get appLockUnavailable => 'فعّل قفل شاشة الهاتف أولًا';

  @override
  String get appLockStopped => 'أُوقف قفل التطبيق لأن الهاتف بلا قفل شاشة';

  @override
  String get lockTitle => 'مصروفي مقفل';

  @override
  String get lockHint => 'استخدم بصمتك أو رمز الجهاز';

  @override
  String get lockPromptTitle => 'تأكيد هويتك';

  @override
  String get unlock => 'فتح';

  @override
  String get version => 'الإصدار';

  @override
  String get deleteAll => 'حذف كل البيانات';

  @override
  String get deleteAllTitle => 'حذف كل البيانات؟';

  @override
  String deleteAllBody(String items) {
    return 'سيُحذف من هذا الهاتف: $items. لا يمكن التراجع.';
  }

  @override
  String get deleteAllBodyEmpty =>
      'سيُحذف كل ما سجّلته على هذا الهاتف. لا يمكن التراجع.';

  @override
  String walletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفظة',
      many: '$count محفظة',
      few: '$count محافظ',
      two: 'محفظتان',
      one: 'محفظة واحدة',
      zero: 'لا محافظ',
    );
    return '$_temp0';
  }

  @override
  String txnCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حركة',
      many: '$count حركة',
      few: '$count حركات',
      two: 'حركتان',
      one: 'حركة واحدة',
      zero: 'لا حركات',
    );
    return '$_temp0';
  }

  @override
  String budgetCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ميزانية',
      many: '$count ميزانية',
      few: '$count ميزانيات',
      two: 'ميزانيتان',
      one: 'ميزانية واحدة',
      zero: 'لا ميزانيات',
    );
    return '$_temp0';
  }

  @override
  String listAnd(String items, String item) {
    return '$items، و$item';
  }

  @override
  String listLast(String items, String item) {
    return '$items، و$item';
  }

  @override
  String get deleteWord => 'حذف';

  @override
  String deleteWordLabel(String word) {
    return 'اكتب كلمة «$word» للتأكيد';
  }

  @override
  String get privacy => 'سياسة الخصوصية';

  @override
  String get privacyTitle => 'بياناتك على هاتفك فقط.';

  @override
  String get privacyKept => 'ما نحفظه';

  @override
  String get privacyKeptBody =>
      'المحافظ والحركات والميزانيات التي تكتبها أنت، داخل ذاكرة التطبيق على هاتفك.';

  @override
  String get privacyNever => 'ما لا نفعله';

  @override
  String get privacyNeverBody =>
      'لا إعلانات، ولا تتبع، ولا سيرفر يستقبل بياناتك.';

  @override
  String get privacyDelete => 'حذف بياناتك';

  @override
  String get privacyDeleteBody => 'من الإعدادات، اختر «حذف كل البيانات».';

  @override
  String get generalBudget => 'الميزانية العامة';

  @override
  String get budgetPeriod => 'فترة الميزانية';

  @override
  String get calendarMonth => 'الشهر الميلادي';

  @override
  String periodDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get periodAbout =>
      'اختر الأيام من نزول راتبك إلى الراتب القادم، 40 يومًا كحد أقصى. ثم تبدأ فترة جديدة تلقائيًا بعدد الأيام نفسه.';

  @override
  String get choosePeriod => 'اختيار التاريخ';

  @override
  String get useCalendarMonth => 'العودة إلى الشهر الميلادي';

  @override
  String get periodTooLong => 'الفترة أطول من 40 يومًا. اختر تاريخًا أقرب.';

  @override
  String get periodWithoutToday => 'يجب أن يكون اليوم ضمن الفترة.';
}
