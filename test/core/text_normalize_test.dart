import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/text_normalize.dart';

void main() {
  test('toLatinDigits converts Arabic and Persian digits only', () {
    expect(toLatinDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(toLatinDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    expect(toLatinDigits('شقة ٧ b'), 'شقة 7 b');
  });

  test('normalizeForSearch unifies Arabic spelling variants', () {
    expect(normalizeForSearch('أُجْرة'), 'اجره');
    expect(normalizeForSearch('إيجار آخر'), 'ايجار اخر');
    expect(normalizeForSearch('مستشفى'), 'مستشفي');
    expect(normalizeForSearch('قهـــوة'), 'قهوه');
  });

  test(
    'normalizeForSearch ignores letter case, digit form and outer spaces',
    () {
      expect(normalizeForSearch('Coffee'), 'coffee');
      expect(normalizeForSearch(' شقة ٧ '), 'شقه 7');
    },
  );
}
