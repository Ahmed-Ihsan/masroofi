import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/currency.dart';

List<String> codes(String query) => [
  for (final currency in searchCurrencies(query)) currency.code,
];

void main() {
  test('minor units follow ISO 4217, except the Iraqi dinar', () {
    for (final code in ['KWD', 'BHD', 'JOD', 'TND', 'OMR', 'LYD']) {
      expect(currencyByCode(code).decimals, 3, reason: code);
    }
    for (final code in ['IQD', 'DJF', 'KMF', 'JPY', 'KRW', 'VND', 'CLP']) {
      expect(currencyByCode(code).decimals, 0, reason: code);
    }
    for (final code in ['USD', 'SAR', 'EGP', 'MRU', 'IDR', 'HUF', 'COP']) {
      expect(currencyByCode(code).decimals, 2, reason: code);
    }
  });

  test('every currency has a unique code and complete names', () {
    expect({for (final c in kCurrencies) c.code}, hasLength(63));
    expect(kCurrencies, hasLength(63));
    for (final c in kCurrencies) {
      expect(c.code, matches(r'^[A-Z]{3}$'));
      expect(c.nameAr, matches(RegExp('[\u0621-\u064A]')), reason: c.code);
      expect(c.nameEn, isNotEmpty, reason: c.code);
      expect(c.symbolAr, isNotEmpty, reason: c.code);
    }
  });

  test('Arab currencies come first', () {
    expect(kCurrencies.first.code, 'IQD');
    expect(kCurrencies[20].code, 'KMF');
    expect(kCurrencies[21].code, 'USD');
  });

  test('an unknown code is an error', () {
    expect(() => currencyByCode('XXX'), throwsArgumentError);
  });

  test('suggests the currency of the phone region', () {
    expect(suggestCurrency('IQ').code, 'IQD');
    expect(suggestCurrency('iq').code, 'IQD');
    expect(suggestCurrency('SA').code, 'SAR');
    expect(suggestCurrency('DE').code, 'EUR');
    expect(suggestCurrency('BG').code, 'EUR');
    expect(suggestCurrency('CH').code, 'CHF');
  });

  test('suggests the dollar when the region is unknown', () {
    expect(suggestCurrency(null).code, 'USD');
    expect(suggestCurrency('').code, 'USD');
    expect(suggestCurrency('ZZ').code, 'USD');
  });

  test('searches by name in both languages, code and symbol', () {
    expect(searchCurrencies('دينار عراقي').first.code, 'IQD');
    expect(codes('kwd'), ['KWD']);
    expect(codes('iraqi'), ['IQD']);
    expect(codes('د.ع'), ['IQD']);
  });

  test('search ignores spelling variants, word order and outer spaces', () {
    expect(codes('درهم اماراتي'), ['AED']);
    expect(codes(' عراقي دينار '), ['IQD']);
  });

  test('an empty search lists everything and a wrong one nothing', () {
    expect(searchCurrencies('  '), hasLength(63));
    expect(searchCurrencies('qqq'), isEmpty);
  });
}
