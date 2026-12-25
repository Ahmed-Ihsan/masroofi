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
}
