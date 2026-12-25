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
}
