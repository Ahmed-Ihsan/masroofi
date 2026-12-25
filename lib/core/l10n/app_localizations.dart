import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// اسم التطبيق
  ///
  /// In ar, this message translates to:
  /// **'مصروفي'**
  String get appName;

  /// No description provided for @categoryGroceries.
  ///
  /// In ar, this message translates to:
  /// **'بقالة'**
  String get categoryGroceries;

  /// No description provided for @categoryDining.
  ///
  /// In ar, this message translates to:
  /// **'مطاعم وقهوة'**
  String get categoryDining;

  /// No description provided for @categoryTransport.
  ///
  /// In ar, this message translates to:
  /// **'مواصلات'**
  String get categoryTransport;

  /// No description provided for @categoryHousing.
  ///
  /// In ar, this message translates to:
  /// **'سكن'**
  String get categoryHousing;

  /// No description provided for @categoryBills.
  ///
  /// In ar, this message translates to:
  /// **'فواتير واتصالات'**
  String get categoryBills;

  /// No description provided for @categoryHealth.
  ///
  /// In ar, this message translates to:
  /// **'صحة'**
  String get categoryHealth;

  /// No description provided for @categoryShopping.
  ///
  /// In ar, this message translates to:
  /// **'تسوق'**
  String get categoryShopping;

  /// No description provided for @categoryEducation.
  ///
  /// In ar, this message translates to:
  /// **'تعليم'**
  String get categoryEducation;

  /// No description provided for @categoryFun.
  ///
  /// In ar, this message translates to:
  /// **'ترفيه'**
  String get categoryFun;

  /// No description provided for @categoryFamily.
  ///
  /// In ar, this message translates to:
  /// **'عائلة وهدايا'**
  String get categoryFamily;

  /// No description provided for @categorySubscriptions.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكات'**
  String get categorySubscriptions;

  /// No description provided for @categoryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get categoryOther;

  /// No description provided for @categorySalary.
  ///
  /// In ar, this message translates to:
  /// **'راتب'**
  String get categorySalary;

  /// No description provided for @categoryFreelance.
  ///
  /// In ar, this message translates to:
  /// **'عمل حر'**
  String get categoryFreelance;

  /// No description provided for @categoryGiftIncome.
  ///
  /// In ar, this message translates to:
  /// **'هدية'**
  String get categoryGiftIncome;

  /// No description provided for @categoryRefund.
  ///
  /// In ar, this message translates to:
  /// **'استرداد'**
  String get categoryRefund;

  /// No description provided for @categoryOtherIncome.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get categoryOtherIncome;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// فترة بين يومين
  ///
  /// In ar, this message translates to:
  /// **'من {start} إلى {end}'**
  String dateRange(String start, String end);

  /// زر الرجوع، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// زر الإغلاق، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// وصف الشعار لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'شعار مصروفي'**
  String get logoLabel;

  /// نوع الحركة
  ///
  /// In ar, this message translates to:
  /// **'تحويل'**
  String get transfer;

  /// محفظتا التحويل
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String transferRoute(String from, String to);

  /// مبلغ مصروف لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'مصروف {amount}'**
  String spokenExpense(String amount);

  /// مبلغ دخل لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'دخل {amount}'**
  String spokenIncome(String amount);

  /// رصيد سالب لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'سالب {amount}'**
  String spokenNegative(String amount);

  /// خطأ تحت حقل المبلغ
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغًا صحيحًا'**
  String get invalidAmount;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabActivity.
  ///
  /// In ar, this message translates to:
  /// **'الحركات'**
  String get tabActivity;

  /// No description provided for @tabStats.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get tabStats;

  /// No description provided for @tabWallets.
  ///
  /// In ar, this message translates to:
  /// **'المحافظ'**
  String get tabWallets;

  /// الشريط السفلي، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'التنقل'**
  String get navigation;

  /// زر + في الشريط السفلي، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'إضافة حركة'**
  String get addTxn;

  /// عند فشل فتح قاعدة البيانات
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح بياناتك'**
  String get openFailedTitle;

  /// No description provided for @openFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحذف شيء. تأكد من وجود مساحة فارغة في هاتفك، ثم أعد المحاولة.'**
  String get openFailedBody;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
