import 'text_normalize.dart';

final class Currency {
  const Currency(
    this.code,
    this.nameAr,
    this.nameEn,
    this.symbolAr,
    this.decimals,
  );

  /// The ISO 4217 code, also shown as the symbol in English.
  final String code;
  final String nameAr;
  final String nameEn;
  final String symbolAr;

  /// Decimal places of the smallest unit. ISO 4217 values, except the Iraqi
  /// dinar: its 3 official places are not used in practice.
  final int decimals;
}

const List<Currency> kArabCurrencies = [
  Currency('IQD', 'دينار عراقي', 'Iraqi Dinar', 'د.ع', 0),
  Currency('SAR', 'ريال سعودي', 'Saudi Riyal', 'ر.س', 2),
  Currency('AED', 'درهم إماراتي', 'UAE Dirham', 'د.إ', 2),
  Currency('KWD', 'دينار كويتي', 'Kuwaiti Dinar', 'د.ك', 3),
  Currency('QAR', 'ريال قطري', 'Qatari Riyal', 'ر.ق', 2),
  Currency('BHD', 'دينار بحريني', 'Bahraini Dinar', 'د.ب', 3),
  Currency('OMR', 'ريال عُماني', 'Omani Rial', 'ر.ع', 3),
  Currency('EGP', 'جنيه مصري', 'Egyptian Pound', 'ج.م', 2),
  Currency('JOD', 'دينار أردني', 'Jordanian Dinar', 'د.أ', 3),
  Currency('SYP', 'ليرة سورية', 'Syrian Pound', 'ل.س', 2),
  Currency('LBP', 'ليرة لبنانية', 'Lebanese Pound', 'ل.ل', 2),
  Currency('YER', 'ريال يمني', 'Yemeni Rial', 'ر.ي', 2),
  Currency('LYD', 'دينار ليبي', 'Libyan Dinar', 'د.ل', 3),
  Currency('TND', 'دينار تونسي', 'Tunisian Dinar', 'د.ت', 3),
  Currency('DZD', 'دينار جزائري', 'Algerian Dinar', 'د.ج', 2),
  Currency('MAD', 'درهم مغربي', 'Moroccan Dirham', 'د.م', 2),
  Currency('SDG', 'جنيه سوداني', 'Sudanese Pound', 'ج.س', 2),
  Currency('MRU', 'أوقية موريتانية', 'Mauritanian Ouguiya', 'أ.م', 2),
  Currency('SOS', 'شلن صومالي', 'Somali Shilling', 'ش.ص', 2),
  Currency('DJF', 'فرنك جيبوتي', 'Djiboutian Franc', 'ف.ج', 0),
  Currency('KMF', 'فرنك قمري', 'Comorian Franc', 'ف.ق', 0),
];

/// Every supported currency, with the Arab ones first.
const List<Currency> kCurrencies = [
  ...kArabCurrencies,
  Currency('USD', 'دولار أمريكي', 'US Dollar', r'$', 2),
  Currency('EUR', 'يورو', 'Euro', '€', 2),
  Currency('GBP', 'جنيه إسترليني', 'British Pound', '£', 2),
  Currency('TRY', 'ليرة تركية', 'Turkish Lira', '₺', 2),
  Currency('IRR', 'ريال إيراني', 'Iranian Rial', 'IRR', 2),
  Currency('CHF', 'فرنك سويسري', 'Swiss Franc', 'CHF', 2),
  Currency('CAD', 'دولار كندي', 'Canadian Dollar', 'CAD', 2),
  Currency('AUD', 'دولار أسترالي', 'Australian Dollar', 'AUD', 2),
  Currency('NZD', 'دولار نيوزيلندي', 'New Zealand Dollar', 'NZD', 2),
  Currency('JPY', 'ين ياباني', 'Japanese Yen', 'JPY', 0),
  Currency('CNY', 'يوان صيني', 'Chinese Yuan', 'CNY', 2),
  Currency('KRW', 'وون كوري جنوبي', 'South Korean Won', 'KRW', 0),
  Currency('INR', 'روبية هندية', 'Indian Rupee', 'INR', 2),
  Currency('PKR', 'روبية باكستانية', 'Pakistani Rupee', 'PKR', 2),
  Currency('BDT', 'تاكا بنغلاديشية', 'Bangladeshi Taka', 'BDT', 2),
  Currency('AFN', 'أفغاني', 'Afghan Afghani', 'AFN', 2),
  Currency('IDR', 'روبية إندونيسية', 'Indonesian Rupiah', 'IDR', 2),
  Currency('MYR', 'رينغيت ماليزي', 'Malaysian Ringgit', 'MYR', 2),
  Currency('SGD', 'دولار سنغافوري', 'Singapore Dollar', 'SGD', 2),
  Currency('THB', 'بات تايلاندي', 'Thai Baht', 'THB', 2),
  Currency('PHP', 'بيزو فلبيني', 'Philippine Peso', 'PHP', 2),
  Currency('VND', 'دونغ فيتنامي', 'Vietnamese Dong', 'VND', 0),
  Currency('HKD', 'دولار هونغ كونغ', 'Hong Kong Dollar', 'HKD', 2),
  Currency('RUB', 'روبل روسي', 'Russian Ruble', 'RUB', 2),
  Currency('UAH', 'هريفنيا أوكرانية', 'Ukrainian Hryvnia', 'UAH', 2),
  Currency('SEK', 'كرونة سويدية', 'Swedish Krona', 'SEK', 2),
  Currency('NOK', 'كرونة نرويجية', 'Norwegian Krone', 'NOK', 2),
  Currency('DKK', 'كرونة دنماركية', 'Danish Krone', 'DKK', 2),
  Currency('PLN', 'زلوتي بولندي', 'Polish Zloty', 'PLN', 2),
  Currency('CZK', 'كرونة تشيكية', 'Czech Koruna', 'CZK', 2),
  Currency('HUF', 'فورنت مجري', 'Hungarian Forint', 'HUF', 2),
  Currency('RON', 'ليو روماني', 'Romanian Leu', 'RON', 2),
  Currency('ZAR', 'راند جنوب أفريقي', 'South African Rand', 'ZAR', 2),
  Currency('NGN', 'نايرا نيجيرية', 'Nigerian Naira', 'NGN', 2),
  Currency('KES', 'شلن كيني', 'Kenyan Shilling', 'KES', 2),
  Currency('GHS', 'سيدي غاني', 'Ghanaian Cedi', 'GHS', 2),
  Currency('ETB', 'بر إثيوبي', 'Ethiopian Birr', 'ETB', 2),
  Currency('BRL', 'ريال برازيلي', 'Brazilian Real', 'BRL', 2),
  Currency('MXN', 'بيزو مكسيكي', 'Mexican Peso', 'MXN', 2),
  Currency('ARS', 'بيزو أرجنتيني', 'Argentine Peso', 'ARS', 2),
  Currency('CLP', 'بيزو تشيلي', 'Chilean Peso', 'CLP', 0),
  Currency('COP', 'بيزو كولومبي', 'Colombian Peso', 'COP', 2),
];

const _fallbackCode = 'USD';

/// ISO 3166 region to currency code.
const _currencyByRegion = {
  'IQ': 'IQD',
  'SA': 'SAR',
  'AE': 'AED',
  'KW': 'KWD',
  'QA': 'QAR',
  'BH': 'BHD',
  'OM': 'OMR',
  'EG': 'EGP',
  'JO': 'JOD',
  'SY': 'SYP',
  'LB': 'LBP',
  'YE': 'YER',
  'LY': 'LYD',
  'TN': 'TND',
  'DZ': 'DZD',
  'MA': 'MAD',
  'EH': 'MAD',
  'SD': 'SDG',
  'MR': 'MRU',
  'SO': 'SOS',
  'DJ': 'DJF',
  'KM': 'KMF',
  'US': 'USD',
  'EC': 'USD',
  'SV': 'USD',
  'PR': 'USD',
  'AD': 'EUR',
  'AT': 'EUR',
  'BE': 'EUR',
  'BG': 'EUR',
  'CY': 'EUR',
  'DE': 'EUR',
  'EE': 'EUR',
  'ES': 'EUR',
  'FI': 'EUR',
  'FR': 'EUR',
  'GR': 'EUR',
  'HR': 'EUR',
  'IE': 'EUR',
  'IT': 'EUR',
  'LT': 'EUR',
  'LU': 'EUR',
  'LV': 'EUR',
  'MC': 'EUR',
  'ME': 'EUR',
  'MT': 'EUR',
  'NL': 'EUR',
  'PT': 'EUR',
  'SI': 'EUR',
  'SK': 'EUR',
  'SM': 'EUR',
  'VA': 'EUR',
  'XK': 'EUR',
  'AX': 'EUR',
  'BL': 'EUR',
  'GF': 'EUR',
  'GP': 'EUR',
  'MF': 'EUR',
  'MQ': 'EUR',
  'PM': 'EUR',
  'RE': 'EUR',
  'YT': 'EUR',
  'GB': 'GBP',
  'GG': 'GBP',
  'IM': 'GBP',
  'JE': 'GBP',
  'TR': 'TRY',
  'IR': 'IRR',
  'CH': 'CHF',
  'LI': 'CHF',
  'CA': 'CAD',
  'AU': 'AUD',
  'KI': 'AUD',
  'NR': 'AUD',
  'TV': 'AUD',
  'NZ': 'NZD',
  'CK': 'NZD',
  'NU': 'NZD',
  'JP': 'JPY',
  'CN': 'CNY',
  'KR': 'KRW',
  'IN': 'INR',
  'PK': 'PKR',
  'BD': 'BDT',
  'AF': 'AFN',
  'ID': 'IDR',
  'MY': 'MYR',
  'SG': 'SGD',
  'TH': 'THB',
  'PH': 'PHP',
  'VN': 'VND',
  'HK': 'HKD',
  'RU': 'RUB',
  'UA': 'UAH',
  'SE': 'SEK',
  'NO': 'NOK',
  'SJ': 'NOK',
  'DK': 'DKK',
  'FO': 'DKK',
  'GL': 'DKK',
  'PL': 'PLN',
  'CZ': 'CZK',
  'HU': 'HUF',
  'RO': 'RON',
  'ZA': 'ZAR',
  'NG': 'NGN',
  'KE': 'KES',
  'GH': 'GHS',
  'ET': 'ETB',
  'BR': 'BRL',
  'MX': 'MXN',
  'AR': 'ARS',
  'CL': 'CLP',
  'CO': 'COP',
};

/// Throws an [ArgumentError] for a code outside [kCurrencies].
Currency currencyByCode(String code) => kCurrencies.firstWhere(
  (currency) => currency.code == code,
  orElse: () => throw ArgumentError.value(code, 'code', 'Unknown currency'),
);

/// The currency used in the phone's region, or the US dollar when the region
/// is missing or not covered.
Currency suggestCurrency(String? countryCode) => currencyByCode(
  _currencyByRegion[countryCode?.toUpperCase()] ?? _fallbackCode,
);

/// Currencies whose names, code or symbol contain every word of [query], in
/// the order of [kCurrencies].
List<Currency> searchCurrencies(String query) {
  final words = normalizeForSearch(query).split(RegExp(r'\s+'));
  return [
    for (final currency in kCurrencies)
      if (words.every(_searchText(currency).contains)) currency,
  ];
}

String _searchText(Currency currency) => normalizeForSearch(
  '${currency.nameAr} ${currency.nameEn} ${currency.code} '
  '${currency.symbolAr}',
);
