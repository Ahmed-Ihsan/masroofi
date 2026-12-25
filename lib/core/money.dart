import 'text_normalize.dart';

/// The largest amount the app stores: 12 digits in the smallest unit.
const int kMaxMinor = 999999999999;

const _minusSign = '\u2212';
const _arabicDecimalSeparator = '\u066B';
const _arabicThousandsSeparator = '\u066C';

final _thousandsBoundary = RegExp(r'\B(?=(\d{3})+$)');

/// Digits, plain or grouped in thousands, then an optional fraction.
final _amountPattern = RegExp(r'^(-?)(\d+|\d{1,3}(?:,\d{3})+)?(?:\.(\d*))?$');

String _groupThousands(String digits) =>
    digits.replaceAll(_thousandsBoundary, ',');

/// Splits [minor] into its whole digits and its [decimals] fraction digits.
(String whole, String fraction) _split(int minor, int decimals) {
  final digits = '${minor.abs()}'.padLeft(decimals + 1, '0');
  final point = digits.length - decimals;
  return (digits.substring(0, point), digits.substring(point));
}

bool _isZero(String fraction) => int.parse('0$fraction') == 0;

/// Formats an amount without its sign or currency. The fraction is shown in
/// full, or not at all when it is zero.
String formatMinor(int minor, int decimals) {
  final (whole, fraction) = _split(minor, decimals);
  final grouped = _groupThousands(whole);
  return _isZero(fraction) ? grouped : '$grouped.$fraction';
}

/// Reads an amount typed by the user, or returns null when it is not a valid
/// amount in a currency with [decimals] places.
///
/// Works on the digits as text, so no rounding can happen.
int? parseMinor(String input, int decimals, {bool allowNegative = false}) {
  final text = toLatinDigits(input.trim())
      .replaceAll(_arabicDecimalSeparator, '.')
      .replaceAll(_arabicThousandsSeparator, ',')
      .replaceAll(_minusSign, '-');
  final match = _amountPattern.firstMatch(text);
  if (match == null) return null;

  final isNegative = match[1] == '-';
  final whole = (match[2] ?? '').replaceAll(',', '');
  final fraction = match[3] ?? '';
  if (whole.isEmpty && fraction.isEmpty) return null;
  if (isNegative && !allowNegative) return null;
  if (fraction.length > decimals) return null;

  // tryParse is null when the digits do not fit in 64 bits.
  final minor = int.tryParse('$whole${fraction.padRight(decimals, '0')}');
  if (minor == null || minor > kMaxMinor) return null;
  return isNegative ? -minor : minor;
}

/// The same written amount in a currency with [to] decimal places instead of
/// [from], or null when it is too large or has a fraction that does not fit.
int? rescaleMinor(int minor, {required int from, required int to}) {
  var result = minor;
  for (var places = from; places < to; places++) {
    result *= 10;
  }
  for (var places = from; places > to; places--) {
    if (result % 10 != 0) return null;
    result ~/= 10;
  }
  return result.abs() > kMaxMinor ? null : result;
}

/// Keeps [s] left-to-right inside right-to-left text.
String ltrIsolate(String s) => '\u2066$s\u2069';

/// What has been typed on the amount pad. Immutable: every key press returns
/// the next state, or the same one when the key does not apply.
final class AmountInput {
  const AmountInput(this.decimals, [this.raw = '']);

  /// Starts from an existing amount, as when editing a transaction.
  factory AmountInput.fromMinor(int minor, int decimals) {
    RangeError.checkValueInInterval(minor, 0, kMaxMinor, 'minor');
    if (minor == 0) return AmountInput(decimals);
    final (whole, fraction) = _split(minor, decimals);
    return AmountInput(
      decimals,
      _isZero(fraction) ? whole : '$whole.$fraction',
    );
  }

  static final _keyPattern = RegExp(r'^(\d|000|\.)$');
  static final _leadingZeros = RegExp(r'^0+(?=\d)');

  final int decimals;

  /// The typed digits with an optional point, or empty before any key.
  final String raw;

  /// [key] is '0' to '9', '000' or '.'.
  AmountInput press(String key) {
    if (!_keyPattern.hasMatch(key)) {
      throw ArgumentError.value(key, 'key', 'Not on the amount pad');
    }
    if (key == '.') {
      if (decimals == 0 || raw.contains('.')) return this;
      return AmountInput(decimals, raw.isEmpty ? '0.' : '$raw.');
    }
    final next = '$raw$key'.replaceFirst(_leadingZeros, '');
    // Too many decimals or past the limit: ignore the whole key.
    if (parseMinor(next, decimals) == null) return this;
    return AmountInput(decimals, next);
  }

  AmountInput backspace() => raw.isEmpty
      ? this
      : AmountInput(decimals, raw.substring(0, raw.length - 1));

  int get minor => parseMinor(raw, decimals) ?? 0;

  /// What has been typed, grouped in thousands, keeping an unfinished
  /// fraction such as `3.` or `0.5`.
  String get display {
    if (raw.isEmpty) return '0';
    final point = raw.indexOf('.');
    if (point < 0) return _groupThousands(raw);
    return _groupThousands(raw.substring(0, point)) + raw.substring(point);
  }

  @override
  bool operator ==(Object other) =>
      other is AmountInput && other.decimals == decimals && other.raw == raw;

  @override
  int get hashCode => Object.hash(decimals, raw);
}
