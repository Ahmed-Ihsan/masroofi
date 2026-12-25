import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/money.dart';

AmountInput type(AmountInput input, List<String> keys) =>
    keys.fold(input, (value, key) => value.press(key));

void main() {
  group('formatMinor', () {
    test('groups thousands and hides a zero fraction', () {
      expect(formatMinor(0, 2), '0');
      expect(formatMinor(999, 0), '999');
      expect(formatMinor(1200000, 0), '1,200,000');
      expect(formatMinor(120000, 2), '1,200');
      expect(formatMinor(kMaxMinor, 0), '999,999,999,999');
    });

    test('shows every decimal place of a fraction', () {
      expect(formatMinor(1250, 2), '12.50');
      expect(formatMinor(1005, 3), '1.005');
      expect(formatMinor(5, 2), '0.05');
    });

    test('leaves the sign to the caller', () {
      expect(formatMinor(-1250, 2), '12.50');
    });
  });

  group('parseMinor', () {
    test('reads whole and fractional amounts exactly', () {
      expect(parseMinor('1200', 0), 1200);
      expect(parseMinor('12.5', 2), 1250);
      expect(parseMinor('0.29', 2), 29);
      expect(parseMinor('1.005', 3), 1005);
      expect(parseMinor('.5', 2), 50);
      expect(parseMinor('5.', 2), 500);
      expect(parseMinor(' 007 ', 0), 7);
    });

    test('reads Arabic digits and separators', () {
      expect(parseMinor('١٢٫٥', 2), 1250);
      expect(parseMinor('١٬٢٠٠', 0), 1200);
    });

    test('accepts commas only between thousands', () {
      expect(parseMinor('1,200', 0), 1200);
      expect(parseMinor('1,200,000.50', 2), 120000050);
      // Dropping this comma would silently turn 1.5 into 15.
      expect(parseMinor('1,5', 2), isNull);
      expect(parseMinor('1200,000', 0), isNull);
    });

    test('refuses more decimals than the currency has', () {
      expect(parseMinor('1.234', 2), isNull);
      expect(parseMinor('1.5', 0), isNull);
    });

    test('accepts a negative only when asked to', () {
      expect(parseMinor('-5', 0), isNull);
      expect(parseMinor('-5', 0, allowNegative: true), -5);
      expect(parseMinor('\u22121.5', 2, allowNegative: true), -150);
    });

    test('refuses amounts beyond the limit in both directions', () {
      expect(parseMinor('999999999999', 0), kMaxMinor);
      expect(parseMinor('1000000000000', 0), isNull);
      expect(parseMinor('-1000000000000', 0, allowNegative: true), isNull);
      expect(parseMinor('10000000000', 2), isNull);
      expect(parseMinor('9' * 40, 0), isNull);
    });

    test('refuses text without a number', () {
      for (final text in ['', '.', '-', 'abc', '1e3', '1 2', '1.2.3']) {
        expect(parseMinor(text, 2, allowNegative: true), isNull, reason: text);
      }
    });
  });

  test('ltrIsolate wraps the text in a left-to-right isolate', () {
    expect(ltrIsolate('5'), '\u20665\u2069');
  });

  group('AmountInput', () {
    test('starts at zero and drops leading zeros', () {
      expect(const AmountInput(0).minor, 0);
      expect(const AmountInput(0).display, '0');
      expect(type(const AmountInput(0), ['0', '0']).display, '0');
      expect(type(const AmountInput(0), ['000', '7']).display, '7');
      expect(type(const AmountInput(0), ['0', '4', '5', '000']).minor, 45000);
    });

    test('groups thousands while typing', () {
      expect(type(const AmountInput(0), ['1', '2', '000']).display, '12,000');
      expect(
        type(const AmountInput(2), ['1', '000', '.', '5']).display,
        '1,000.5',
      );
    });

    test('shows the point as soon as it is typed', () {
      expect(type(const AmountInput(2), ['3', '.']).display, '3.');
      expect(type(const AmountInput(2), ['.', '5']).display, '0.5');
      expect(type(const AmountInput(2), ['.', '0', '5']).minor, 5);
    });

    test('ignores a second point, and any point without decimals', () {
      expect(type(const AmountInput(2), ['1', '.', '.', '5']).minor, 150);
      expect(type(const AmountInput(0), ['1', '.', '5']).minor, 15);
    });

    test('ignores digits beyond the decimal places', () {
      expect(type(const AmountInput(2), ['1', '.', '2', '3', '4']).minor, 123);
    });

    test('ignores a key that would pass the limit, without cutting', () {
      expect(AmountInput.fromMinor(kMaxMinor, 0).press('1').minor, kMaxMinor);
      expect(
        AmountInput.fromMinor(1234567890, 0).press('000').minor,
        1234567890,
      );
    });

    test('edits an existing amount from its last digit', () {
      expect(AmountInput.fromMinor(1250, 2).display, '12.50');
      expect(AmountInput.fromMinor(1250, 2).backspace().display, '12.5');
      expect(AmountInput.fromMinor(120000, 2).display, '1,200');
      expect(AmountInput.fromMinor(5, 2).display, '0.05');
      expect(AmountInput.fromMinor(0, 2).press('7').display, '7');
    });

    test('backspace stops at zero', () {
      expect(AmountInput.fromMinor(7, 0).backspace().display, '0');
      expect(const AmountInput(0).backspace().display, '0');
    });

    test('refuses keys the pad does not have', () {
      expect(() => const AmountInput(0).press('a'), throwsArgumentError);
      expect(() => const AmountInput(0).press('12'), throwsArgumentError);
    });
  });
}
