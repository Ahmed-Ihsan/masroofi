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

  /// مجموعة اختيار اللغة، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageGroup;

  /// اسم اللغة بلغتها، لا يُترجم
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// اسم اللغة بلغتها، لا يُترجم
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @welcomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعرف أين يذهب مصروفك'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل ما تصرفه في ثوانٍ، واعرف كم تقدر تصرف اليوم.'**
  String get welcomeBody;

  /// No description provided for @welcomeStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get welcomeStart;

  /// No description provided for @welcomePrivacy.
  ///
  /// In ar, this message translates to:
  /// **'بدون تسجيل دخول. بياناتك على هاتفك.'**
  String get welcomePrivacy;

  /// نقاط التقدم، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {count}'**
  String onboardingStep(int step, int count);

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @currencyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما عملتك؟'**
  String get currencyTitle;

  /// No description provided for @currencySearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الرمز'**
  String get currencySearch;

  /// No description provided for @currencySuggested.
  ///
  /// In ar, this message translates to:
  /// **'مقترحة لك'**
  String get currencySuggested;

  /// No description provided for @currencyArab.
  ///
  /// In ar, this message translates to:
  /// **'العملات العربية'**
  String get currencyArab;

  /// No description provided for @currencyOthers.
  ///
  /// In ar, this message translates to:
  /// **'بقية العملات'**
  String get currencyOthers;

  /// No description provided for @currencyNoMatch.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عملة مطابقة'**
  String get currencyNoMatch;

  /// No description provided for @currencyLockNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغييرها بعد تسجيل بيانات'**
  String get currencyLockNote;

  /// No description provided for @firstWalletTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول محفظة'**
  String get firstWalletTitle;

  /// اسم أول محفظة المقترح
  ///
  /// In ar, this message translates to:
  /// **'كاش'**
  String get walletDefaultName;

  /// تحت الرصيد على بطاقة المحفظة
  ///
  /// In ar, this message translates to:
  /// **'رصيدك الحالي'**
  String get walletCurrentBalance;

  /// No description provided for @walletName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المحفظة'**
  String get walletName;

  /// No description provided for @walletBalanceNow.
  ///
  /// In ar, this message translates to:
  /// **'كم فيها الآن؟'**
  String get walletBalanceNow;

  /// No description provided for @color.
  ///
  /// In ar, this message translates to:
  /// **'اللون'**
  String get color;

  /// مجموعة الألوان، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'لون البطاقة'**
  String get walletColorGroup;

  /// No description provided for @walletColorLime.
  ///
  /// In ar, this message translates to:
  /// **'ليموني'**
  String get walletColorLime;

  /// No description provided for @walletColorSky.
  ///
  /// In ar, this message translates to:
  /// **'سماوي'**
  String get walletColorSky;

  /// No description provided for @walletColorCoal.
  ///
  /// In ar, this message translates to:
  /// **'فحمي'**
  String get walletColorCoal;

  /// No description provided for @walletColorCoral.
  ///
  /// In ar, this message translates to:
  /// **'مرجاني'**
  String get walletColorCoral;

  /// No description provided for @walletColorViolet.
  ///
  /// In ar, this message translates to:
  /// **'بنفسجي'**
  String get walletColorViolet;

  /// No description provided for @walletColorSand.
  ///
  /// In ar, this message translates to:
  /// **'رملي'**
  String get walletColorSand;

  /// No description provided for @firstBudgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'كم تريد أن تصرف في الشهر؟'**
  String get firstBudgetTitle;

  /// No description provided for @firstBudgetBody.
  ///
  /// In ar, this message translates to:
  /// **'نقسم المبلغ على الأيام، ونعرض لك كم تقدر تصرف كل يوم.'**
  String get firstBudgetBody;

  /// No description provided for @monthBudget.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية الشهر'**
  String get monthBudget;

  /// No description provided for @budgetPerDay.
  ///
  /// In ar, this message translates to:
  /// **'يعني تقريبًا {amount} في اليوم'**
  String budgetPerDay(String amount);

  /// No description provided for @startUsing.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاستخدام'**
  String get startUsing;

  /// No description provided for @skipNow.
  ///
  /// In ar, this message translates to:
  /// **'تخطَّ الآن'**
  String get skipNow;

  /// No description provided for @saveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحفظ. حاول مرة أخرى.'**
  String get saveFailed;

  /// زر في لوحة الأرقام، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'مسح رقم'**
  String get deleteDigit;

  /// زر في لوحة الأرقام، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'فاصلة عشرية'**
  String get decimalPoint;

  /// No description provided for @newTxn.
  ///
  /// In ar, this message translates to:
  /// **'حركة جديدة'**
  String get newTxn;

  /// No description provided for @editTxn.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحركة'**
  String get editTxn;

  /// زر الحذف، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'حذف الحركة'**
  String get deleteTxn;

  /// No description provided for @txnNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد هذه الحركة'**
  String get txnNotFound;

  /// مجموعة النوع، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'نوع الحركة'**
  String get txnType;

  /// نوع الحركة
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get expense;

  /// نوع الحركة
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get income;

  /// No description provided for @category.
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get category;

  /// يفتح كل الفئات
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allShort;

  /// No description provided for @allCategories.
  ///
  /// In ar, this message translates to:
  /// **'كل الفئات'**
  String get allCategories;

  /// No description provided for @wallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get wallet;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @note.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get note;

  /// No description provided for @fromWallet.
  ///
  /// In ar, this message translates to:
  /// **'من محفظة'**
  String get fromWallet;

  /// No description provided for @toWallet.
  ///
  /// In ar, this message translates to:
  /// **'إلى محفظة'**
  String get toWallet;

  /// زر في التحويل، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'اعكس المحفظتين'**
  String get swapWallets;

  /// No description provided for @needSecondWallet.
  ///
  /// In ar, this message translates to:
  /// **'التحويل يحتاج محفظتين.'**
  String get needSecondWallet;

  /// No description provided for @addSecondWallet.
  ///
  /// In ar, this message translates to:
  /// **'أضف محفظة ثانية'**
  String get addSecondWallet;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديل'**
  String get saveChanges;

  /// No description provided for @saveTransfer.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التحويل'**
  String get saveTransfer;

  /// No description provided for @saved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get saved;

  /// No description provided for @deleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الحذف. حاول مرة أخرى.'**
  String get deleteFailed;

  /// No description provided for @undoFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التراجع عن الحذف.'**
  String get undoFailed;

  /// No description provided for @txnDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الحركة'**
  String get txnDeleted;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @discardTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التعديلات؟'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يُحفظ ما غيّرته في هذه الصفحة.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التعديل'**
  String get keepEditing;

  /// اسم ميزانية فئة داخل التنبيه
  ///
  /// In ar, this message translates to:
  /// **'ميزانية {category}'**
  String budgetOfCategory(String category);

  /// اسم الميزانية العامة داخل التنبيه
  ///
  /// In ar, this message translates to:
  /// **'الميزانية العامة'**
  String get budgetOfMonth;

  /// No description provided for @budgetNear.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {percent} من {budget}'**
  String budgetNear(String percent, String budget);

  /// No description provided for @budgetReached.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى حد {budget}'**
  String budgetReached(String budget);

  /// No description provided for @budgetOver.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت {budget} بـ {amount}'**
  String budgetOver(String budget, String amount);

  /// زر في تنبيه الميزانية يفتح الميزانيات
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get budgetLink;

  /// No description provided for @newCategory.
  ///
  /// In ar, this message translates to:
  /// **'فئة جديدة'**
  String get newCategory;

  /// No description provided for @editCategory.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفئة'**
  String get editCategory;

  /// No description provided for @name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get name;

  /// No description provided for @icon.
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة'**
  String get icon;

  /// No description provided for @saveCategory.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الفئة'**
  String get saveCategory;

  /// No description provided for @iconCoffee.
  ///
  /// In ar, this message translates to:
  /// **'قهوة'**
  String get iconCoffee;

  /// No description provided for @iconFood.
  ///
  /// In ar, this message translates to:
  /// **'مطعم'**
  String get iconFood;

  /// No description provided for @iconCart.
  ///
  /// In ar, this message translates to:
  /// **'سلة'**
  String get iconCart;

  /// No description provided for @iconBag.
  ///
  /// In ar, this message translates to:
  /// **'حقيبة'**
  String get iconBag;

  /// No description provided for @iconCar.
  ///
  /// In ar, this message translates to:
  /// **'سيارة'**
  String get iconCar;

  /// No description provided for @iconBuilding.
  ///
  /// In ar, this message translates to:
  /// **'مبنى'**
  String get iconBuilding;

  /// No description provided for @iconEducation.
  ///
  /// In ar, this message translates to:
  /// **'تعليم'**
  String get iconEducation;

  /// No description provided for @iconGames.
  ///
  /// In ar, this message translates to:
  /// **'ألعاب'**
  String get iconGames;

  /// No description provided for @iconGift.
  ///
  /// In ar, this message translates to:
  /// **'هدية'**
  String get iconGift;

  /// No description provided for @iconHealth.
  ///
  /// In ar, this message translates to:
  /// **'صحة'**
  String get iconHealth;

  /// No description provided for @iconPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف'**
  String get iconPhone;

  /// No description provided for @iconLaptop.
  ///
  /// In ar, this message translates to:
  /// **'حاسوب'**
  String get iconLaptop;

  /// أيقونة فئة جاهزة ليست بين الخيارات
  ///
  /// In ar, this message translates to:
  /// **'الأيقونة الحالية'**
  String get iconCurrent;

  /// No description provided for @colorBlue.
  ///
  /// In ar, this message translates to:
  /// **'أزرق'**
  String get colorBlue;

  /// No description provided for @colorOrange.
  ///
  /// In ar, this message translates to:
  /// **'برتقالي'**
  String get colorOrange;

  /// No description provided for @colorAqua.
  ///
  /// In ar, this message translates to:
  /// **'فيروزي'**
  String get colorAqua;

  /// No description provided for @colorYellow.
  ///
  /// In ar, this message translates to:
  /// **'أصفر'**
  String get colorYellow;

  /// No description provided for @colorPink.
  ///
  /// In ar, this message translates to:
  /// **'وردي'**
  String get colorPink;

  /// No description provided for @colorGreen.
  ///
  /// In ar, this message translates to:
  /// **'أخضر'**
  String get colorGreen;

  /// No description provided for @colorViolet.
  ///
  /// In ar, this message translates to:
  /// **'بنفسجي'**
  String get colorViolet;

  /// No description provided for @colorRed.
  ///
  /// In ar, this message translates to:
  /// **'أحمر'**
  String get colorRed;

  /// No description provided for @colorGray.
  ///
  /// In ar, this message translates to:
  /// **'رمادي'**
  String get colorGray;

  /// No description provided for @noteLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ما يذكّرك بهذه الحركة'**
  String get noteLabel;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// فوق المبلغ الكبير في بطاقة اليوم
  ///
  /// In ar, this message translates to:
  /// **'تقدر تصرف اليوم'**
  String get canSpendToday;

  /// فوق المبلغ الكبير في بطاقة اليوم
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت حصة اليوم بـ'**
  String get overDayBy;

  /// فوق المبلغ الكبير في بطاقة اليوم
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت ميزانيتك بـ'**
  String get overMonthBy;

  /// No description provided for @spentOfShare.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} من حصة اليوم {share}'**
  String spentOfShare(String spent, String share);

  /// No description provided for @spentOf.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} من {limit}'**
  String spentOf(String spent, String limit);

  /// في الشهر الذي بدأت فيه الميزانية
  ///
  /// In ar, this message translates to:
  /// **'أول ميزانية لك: {range}'**
  String firstBudgetRange(String range);

  /// المتبقي من الميزانية، لا من رصيد المحافظ
  ///
  /// In ar, this message translates to:
  /// **'باقي {amount} من ميزانيتك حتى {date}'**
  String leftThisMonth(String amount, String date);

  /// No description provided for @tomorrowShare.
  ///
  /// In ar, this message translates to:
  /// **'حصة الغد {amount}'**
  String tomorrowShare(String amount);

  /// No description provided for @nothingLeft.
  ///
  /// In ar, this message translates to:
  /// **'لم يبقَ شيء من ميزانيتك'**
  String get nothingLeft;

  /// الأيام المتبقية من الشهر، مع اليوم
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لم يبقَ أي يوم} one{بقي يوم واحد} two{بقي يومان} few{بقي {count} أيام} many{بقي {count} يومًا} other{بقي {count} يوم}}'**
  String daysLeft(int count);

  /// الشريط الشهري، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'مصروف كل يوم من فترة الميزانية'**
  String get dailySpending;

  /// No description provided for @setBudgetPrompt.
  ///
  /// In ar, this message translates to:
  /// **'حدد ميزانيتك لتعرف كم تقدر تصرف كل يوم'**
  String get setBudgetPrompt;

  /// No description provided for @setBudget.
  ///
  /// In ar, this message translates to:
  /// **'حدد الميزانية'**
  String get setBudget;

  /// No description provided for @incomeOfMonth.
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{دخل الفترة} other{دخل الشهر}}'**
  String incomeOfMonth(String period);

  /// No description provided for @expenseOfMonth.
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{مصروف الفترة} other{مصروف الشهر}}'**
  String expenseOfMonth(String period);

  /// No description provided for @nearBudgets.
  ///
  /// In ar, this message translates to:
  /// **'ميزانيات قريبة من الحد'**
  String get nearBudgets;

  /// تحت اسم الفئة
  ///
  /// In ar, this message translates to:
  /// **'باقي {amount}'**
  String budgetLeft(String amount);

  /// تحت اسم الفئة
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت {amount}'**
  String budgetOverBy(String amount);

  /// No description provided for @recentTxns.
  ///
  /// In ar, this message translates to:
  /// **'آخر الحركات'**
  String get recentTxns;

  /// يفتح كل الحركات
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get seeAll;

  /// No description provided for @firstTxnTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول مصروف'**
  String get firstTxnTitle;

  /// No description provided for @firstTxnBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط زر + واكتب المبلغ واختر الفئة.'**
  String get firstTxnBody;

  /// الملاحظة أو المحفظة، ثم يوم الحركة
  ///
  /// In ar, this message translates to:
  /// **'{detail}، {day}'**
  String detailWithDay(String detail, String day);

  /// No description provided for @activitySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل مصاريفك في مكان واحد'**
  String get activitySubtitle;

  /// No description provided for @searchTxns.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في الملاحظات والفئات'**
  String get searchTxns;

  /// اختيار يومي أو أسبوعي أو شهري، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'تجميع الحركات'**
  String get groupBy;

  /// No description provided for @daily.
  ///
  /// In ar, this message translates to:
  /// **'يومي'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعي'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get monthly;

  /// مجموع مصروف اليوم أو الأسبوع أو الشهر
  ///
  /// In ar, this message translates to:
  /// **'مصروف {amount}'**
  String groupSpent(String amount);

  /// زر، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'فلترة'**
  String get filter;

  /// الزر نفسه عندما تكون الفلترة مفعّلة، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'فلترة، مفعّلة'**
  String get filterOn;

  /// No description provided for @filterTitle.
  ///
  /// In ar, this message translates to:
  /// **'فلترة الحركات'**
  String get filterTitle;

  /// نوع الحركة
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get filterType;

  /// كل أنواع الحركات
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allTypes;

  /// No description provided for @period.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get period;

  /// No description provided for @thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر السابق'**
  String get lastMonth;

  /// يفتح منتقي التاريخ
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get pickDates;

  /// يلغي الفلترة
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clear;

  /// No description provided for @apply.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق'**
  String get apply;

  /// No description provided for @noTxns.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات بعد'**
  String get noTxns;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج مطابقة'**
  String get noResults;

  /// يلغي البحث أيضًا
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلترة'**
  String get clearFilter;

  /// No description provided for @statsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أين ذهب مصروفك'**
  String get statsSubtitle;

  /// No description provided for @week.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع'**
  String get week;

  /// No description provided for @month.
  ///
  /// In ar, this message translates to:
  /// **'شهر'**
  String get month;

  /// No description provided for @year.
  ///
  /// In ar, this message translates to:
  /// **'سنة'**
  String get year;

  /// زر السهم، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'الفترة السابقة'**
  String get previousPeriod;

  /// زر السهم، لقارئ الشاشة
  ///
  /// In ar, this message translates to:
  /// **'الفترة التالية'**
  String get nextPeriod;

  /// No description provided for @totalSpent.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المصروف'**
  String get totalSpent;

  /// فوق thanPeriod
  ///
  /// In ar, this message translates to:
  /// **'أقل بـ {percent}'**
  String spentLess(String percent);

  /// فوق thanPeriod
  ///
  /// In ar, this message translates to:
  /// **'أكثر بـ {percent}'**
  String spentMore(String percent);

  /// فوق asPeriod
  ///
  /// In ar, this message translates to:
  /// **'مثل'**
  String get spentSame;

  /// تحت spentLess أو spentMore
  ///
  /// In ar, this message translates to:
  /// **'من {period}'**
  String thanPeriod(String period);

  /// تحت spentSame
  ///
  /// In ar, this message translates to:
  /// **'{period}'**
  String asPeriod(String period);

  /// جزء من الفترة السابقة، بعد thanPeriod أو asPeriod
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{{period}} one{أول يوم في {period}} two{أول يومين في {period}} few{أول {count} أيام في {period}} many{أول {count} يومًا في {period}} other{أول {count} يوم في {period}}}'**
  String firstDaysOf(int count, String period);

  /// داخل جملة المقارنة
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع السابق'**
  String get previousWeek;

  /// داخل جملة المقارنة
  ///
  /// In ar, this message translates to:
  /// **'سنة {year}'**
  String yearNamed(String year);

  /// No description provided for @nothingToCompare.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مصروف سابق للمقارنة'**
  String get nothingToCompare;

  /// No description provided for @averagePerDay.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الصرف في اليوم'**
  String get averagePerDay;

  /// No description provided for @spendingBreakdown.
  ///
  /// In ar, this message translates to:
  /// **'توزيع المصروف'**
  String get spendingBreakdown;

  /// بقية الفئات بعد أعلى خمس
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get otherCategories;

  /// بين أسماء الفئات
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// No description provided for @noSpendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا مصروف في هذه الفترة'**
  String get noSpendingTitle;

  /// No description provided for @noSpendingBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر فترة أخرى، أو سجّل مصروفًا بزر +.'**
  String get noSpendingBody;

  /// No description provided for @walletsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل أموالك في مكان واحد'**
  String get walletsSubtitle;

  /// No description provided for @addWallet.
  ///
  /// In ar, this message translates to:
  /// **'إضافة محفظة'**
  String get addWallet;

  /// No description provided for @totalBalance.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الرصيد'**
  String get totalBalance;

  /// تحت رصيد المحفظة
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{مصروف الفترة {amount}} other{مصروف الشهر {amount}}}'**
  String walletSpent(String period, String amount);

  /// No description provided for @walletNotSpent.
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{لا مصروف في هذه الفترة} other{لا مصروف هذا الشهر}}'**
  String walletNotSpent(String period);

  /// No description provided for @transferBetween.
  ///
  /// In ar, this message translates to:
  /// **'تحويل بين محفظتين'**
  String get transferBetween;

  /// رابط المحافظ أو الفئات المؤرشفة وعنوان ورقتها
  ///
  /// In ar, this message translates to:
  /// **'المؤرشفة'**
  String get archivedItems;

  /// No description provided for @restoreItem.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع'**
  String get restoreItem;

  /// No description provided for @restoreFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاسترجاع. حاول مرة أخرى.'**
  String get restoreFailed;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalance;

  /// No description provided for @walletIn.
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{دخل إليها في هذه الفترة} other{دخل إليها هذا الشهر}}'**
  String walletIn(String period);

  /// No description provided for @walletOut.
  ///
  /// In ar, this message translates to:
  /// **'{period, select, custom{خرج منها في هذه الفترة} other{خرج منها هذا الشهر}}'**
  String walletOut(String period);

  /// No description provided for @transferFromThis.
  ///
  /// In ar, this message translates to:
  /// **'تحويل من هذه المحفظة'**
  String get transferFromThis;

  /// تحويل خرج من المحفظة المعروضة
  ///
  /// In ar, this message translates to:
  /// **'إلى {wallet}'**
  String transferTo(String wallet);

  /// تحويل وصل إلى المحفظة المعروضة
  ///
  /// In ar, this message translates to:
  /// **'من {wallet}'**
  String transferFrom(String wallet);

  /// No description provided for @walletNoTxns.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حركات في هذه المحفظة'**
  String get walletNoTxns;

  /// No description provided for @walletNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد هذه المحفظة'**
  String get walletNotFound;

  /// No description provided for @newWallet.
  ///
  /// In ar, this message translates to:
  /// **'محفظة جديدة'**
  String get newWallet;

  /// No description provided for @editWallet.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المحفظة'**
  String get editWallet;

  /// No description provided for @openingBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الافتتاحي'**
  String get openingBalance;

  /// No description provided for @openingBalanceHelp.
  ///
  /// In ar, this message translates to:
  /// **'رصيدها قبل أول حركة سجلتها'**
  String get openingBalanceHelp;

  /// No description provided for @archiveWallet.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة المحفظة'**
  String get archiveWallet;

  /// No description provided for @archiveTitle.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة «{wallet}»؟'**
  String archiveTitle(String wallet);

  /// No description provided for @archiveBody.
  ///
  /// In ar, this message translates to:
  /// **'رصيدها {amount} سيخرج من إجمالي الرصيد. يمكنك استرجاعها في أي وقت.'**
  String archiveBody(String amount);

  /// No description provided for @archive.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get archive;

  /// No description provided for @archiveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت الأرشفة. حاول مرة أخرى.'**
  String get archiveFailed;

  /// No description provided for @walletArchived.
  ///
  /// In ar, this message translates to:
  /// **'تمت أرشفة المحفظة'**
  String get walletArchived;

  /// No description provided for @deleteWallet.
  ///
  /// In ar, this message translates to:
  /// **'حذف المحفظة'**
  String get deleteWallet;

  /// No description provided for @deleteWalletTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{wallet}»؟'**
  String deleteWalletTitle(String wallet);

  /// No description provided for @deleteWalletBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن التراجع عن حذفها.'**
  String get deleteWalletBody;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @walletDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المحفظة'**
  String get walletDeleted;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @onlyActiveWallet.
  ///
  /// In ar, this message translates to:
  /// **'هذه محفظتك الوحيدة المستخدمة، فلا يمكن أرشفتها أو حذفها.'**
  String get onlyActiveWallet;

  /// No description provided for @budgets.
  ///
  /// In ar, this message translates to:
  /// **'الميزانيات'**
  String get budgets;

  /// No description provided for @budgetOfNamedMonth.
  ///
  /// In ar, this message translates to:
  /// **'ميزانية {month}'**
  String budgetOfNamedMonth(String month);

  /// No description provided for @editMonthBudget.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الميزانية العامة'**
  String get editMonthBudget;

  /// بعد المبلغ المتبقي في بطاقة ميزانية الشهر
  ///
  /// In ar, this message translates to:
  /// **'باقي'**
  String get leftOfBudget;

  /// بعد مبلغ التجاوز في بطاقة ميزانية الشهر
  ///
  /// In ar, this message translates to:
  /// **'فوق الميزانية'**
  String get aboveBudget;

  /// No description provided for @fullBudgetStarts.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية الكاملة تبدأ في {date}'**
  String fullBudgetStarts(String date);

  /// No description provided for @categoryBudgets.
  ///
  /// In ar, this message translates to:
  /// **'ميزانيات الفئات'**
  String get categoryBudgets;

  /// المصروف من ميزانية فئة
  ///
  /// In ar, this message translates to:
  /// **'{spent} من {limit}'**
  String amountOf(String spent, String limit);

  /// No description provided for @addCategoryBudget.
  ///
  /// In ar, this message translates to:
  /// **'أضف ميزانية لفئة'**
  String get addCategoryBudget;

  /// No description provided for @chooseCategory.
  ///
  /// In ar, this message translates to:
  /// **'اختر فئة'**
  String get chooseCategory;

  /// No description provided for @categoriesAboveMonth.
  ///
  /// In ar, this message translates to:
  /// **'مجموع ميزانيات الفئات {sum}، وهو أكبر من الميزانية العامة {total}'**
  String categoriesAboveMonth(String sum, String total);

  /// No description provided for @amountPerMonth.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ للفترة كلها'**
  String get amountPerMonth;

  /// No description provided for @spentThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} في هذه الفترة'**
  String spentThisMonth(String spent);

  /// No description provided for @budgetWillLeave.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} في هذه الفترة، وسيبقى لك {left}'**
  String budgetWillLeave(String spent, String left);

  /// No description provided for @budgetWillPass.
  ///
  /// In ar, this message translates to:
  /// **'صرفت {spent} في هذه الفترة، وستتجاوزها بـ {over}'**
  String budgetWillPass(String spent, String over);

  /// No description provided for @firstMonthWillLeave.
  ///
  /// In ar, this message translates to:
  /// **'{range}: ميزانيتك {budget}، وسيبقى لك {left}'**
  String firstMonthWillLeave(String range, String budget, String left);

  /// No description provided for @firstMonthWillPass.
  ///
  /// In ar, this message translates to:
  /// **'{range}: ميزانيتك {budget}، وستتجاوزها بـ {over}'**
  String firstMonthWillPass(String range, String budget, String over);

  /// No description provided for @deleteBudget.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذه الميزانية'**
  String get deleteBudget;

  /// No description provided for @deleteBudgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف «{budget}»؟'**
  String deleteBudgetTitle(String budget);

  /// No description provided for @deleteBudgetBody.
  ///
  /// In ar, this message translates to:
  /// **'حركاتك تبقى كما هي. لا يمكن التراجع عن حذف الميزانية.'**
  String get deleteBudgetBody;

  /// No description provided for @budgetDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الميزانية'**
  String get budgetDeleted;

  /// No description provided for @categories.
  ///
  /// In ar, this message translates to:
  /// **'الفئات'**
  String get categories;

  /// No description provided for @categoryTypes.
  ///
  /// In ar, this message translates to:
  /// **'نوع الفئات'**
  String get categoryTypes;

  /// No description provided for @archiveCategory.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة الفئة'**
  String get archiveCategory;

  /// No description provided for @categoryArchived.
  ///
  /// In ar, this message translates to:
  /// **'تمت أرشفة الفئة'**
  String get categoryArchived;

  /// No description provided for @onlyActiveCategory.
  ///
  /// In ar, this message translates to:
  /// **'هذه فئتك الوحيدة المستخدمة من هذا النوع، فلا يمكن أرشفتها.'**
  String get onlyActiveCategory;

  /// No description provided for @money.
  ///
  /// In ar, this message translates to:
  /// **'المال'**
  String get money;

  /// No description provided for @appearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر واللغة'**
  String get appearance;

  /// No description provided for @security.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get security;

  /// No description provided for @data.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get data;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get about;

  /// No description provided for @currency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get currency;

  /// No description provided for @currencyLocked.
  ///
  /// In ar, this message translates to:
  /// **'ثابتة بعد تسجيل البيانات'**
  String get currencyLocked;

  /// No description provided for @theme.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @weekStart.
  ///
  /// In ar, this message translates to:
  /// **'بداية الأسبوع'**
  String get weekStart;

  /// No description provided for @saturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين'**
  String get monday;

  /// No description provided for @appLock.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get appLock;

  /// No description provided for @appLockHint.
  ///
  /// In ar, this message translates to:
  /// **'بالبصمة أو رمز الجهاز'**
  String get appLockHint;

  /// No description provided for @appLockUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'فعّل قفل شاشة الهاتف أولًا'**
  String get appLockUnavailable;

  /// No description provided for @appLockStopped.
  ///
  /// In ar, this message translates to:
  /// **'أُوقف قفل التطبيق لأن الهاتف بلا قفل شاشة'**
  String get appLockStopped;

  /// No description provided for @lockTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصروفي مقفل'**
  String get lockTitle;

  /// No description provided for @lockHint.
  ///
  /// In ar, this message translates to:
  /// **'استخدم بصمتك أو رمز الجهاز'**
  String get lockHint;

  /// No description provided for @lockPromptTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد هويتك'**
  String get lockPromptTitle;

  /// No description provided for @unlock.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get unlock;

  /// No description provided for @version.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار'**
  String get version;

  /// No description provided for @deleteAll.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل البيانات'**
  String get deleteAll;

  /// No description provided for @deleteAllTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف كل البيانات؟'**
  String get deleteAllTitle;

  /// items قائمة مثل: 3 محافظ، و148 حركة، و5 ميزانيات
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف من هذا الهاتف: {items}. لا يمكن التراجع.'**
  String deleteAllBody(String items);

  /// No description provided for @deleteAllBodyEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف كل ما سجّلته على هذا الهاتف. لا يمكن التراجع.'**
  String get deleteAllBodyEmpty;

  /// No description provided for @walletCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا محافظ} one{محفظة واحدة} two{محفظتان} few{{count} محافظ} many{{count} محفظة} other{{count} محفظة}}'**
  String walletCount(int count);

  /// No description provided for @txnCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا حركات} one{حركة واحدة} two{حركتان} few{{count} حركات} many{{count} حركة} other{{count} حركة}}'**
  String txnCount(int count);

  /// No description provided for @budgetCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا ميزانيات} one{ميزانية واحدة} two{ميزانيتان} few{{count} ميزانيات} many{{count} ميزانية} other{{count} ميزانية}}'**
  String budgetCount(int count);

  /// بين عناصر القائمة قبل الأخير
  ///
  /// In ar, this message translates to:
  /// **'{items}، و{item}'**
  String listAnd(String items, String item);

  /// قبل آخر عنصر في القائمة
  ///
  /// In ar, this message translates to:
  /// **'{items}، و{item}'**
  String listLast(String items, String item);

  /// الكلمة التي يكتبها المستخدم لتأكيد حذف كل البيانات
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteWord;

  /// No description provided for @deleteWordLabel.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة «{word}» للتأكيد'**
  String deleteWordLabel(String word);

  /// No description provided for @privacy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacy;

  /// No description provided for @privacyTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك على هاتفك فقط.'**
  String get privacyTitle;

  /// No description provided for @privacyKept.
  ///
  /// In ar, this message translates to:
  /// **'ما نحفظه'**
  String get privacyKept;

  /// No description provided for @privacyKeptBody.
  ///
  /// In ar, this message translates to:
  /// **'المحافظ والحركات والميزانيات التي تكتبها أنت، داخل ذاكرة التطبيق على هاتفك.'**
  String get privacyKeptBody;

  /// No description provided for @privacyNever.
  ///
  /// In ar, this message translates to:
  /// **'ما لا نفعله'**
  String get privacyNever;

  /// No description provided for @privacyNeverBody.
  ///
  /// In ar, this message translates to:
  /// **'لا إعلانات، ولا تتبع، ولا سيرفر يستقبل بياناتك.'**
  String get privacyNeverBody;

  /// No description provided for @privacyDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف بياناتك'**
  String get privacyDelete;

  /// No description provided for @privacyDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'من الإعدادات، اختر «حذف كل البيانات».'**
  String get privacyDeleteBody;

  /// No description provided for @generalBudget.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية العامة'**
  String get generalBudget;

  /// No description provided for @budgetPeriod.
  ///
  /// In ar, this message translates to:
  /// **'فترة الميزانية'**
  String get budgetPeriod;

  /// No description provided for @calendarMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر الميلادي'**
  String get calendarMonth;

  /// No description provided for @periodDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, one{يوم واحد} two{يومان} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String periodDays(int count);

  /// No description provided for @periodAbout.
  ///
  /// In ar, this message translates to:
  /// **'اختر الأيام من نزول راتبك إلى الراتب القادم، 40 يومًا كحد أقصى. ثم تبدأ فترة جديدة تلقائيًا بعدد الأيام نفسه.'**
  String get periodAbout;

  /// No description provided for @choosePeriod.
  ///
  /// In ar, this message translates to:
  /// **'اختيار التاريخ'**
  String get choosePeriod;

  /// No description provided for @useCalendarMonth.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الشهر الميلادي'**
  String get useCalendarMonth;

  /// No description provided for @periodTooLong.
  ///
  /// In ar, this message translates to:
  /// **'الفترة أطول من 40 يومًا. اختر تاريخًا أقرب.'**
  String get periodTooLong;

  /// No description provided for @periodWithoutToday.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون اليوم ضمن الفترة.'**
  String get periodWithoutToday;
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
