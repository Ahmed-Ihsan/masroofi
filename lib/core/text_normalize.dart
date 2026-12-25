const _arabicZero = 0x0660;
const _persianZero = 0x06F0;
const _latinZero = 0x30;

final _easternDigits = RegExp('[\u0660-\u0669\u06F0-\u06F9]');

/// Vowel marks, superscript alef and the tatweel stretching character.
final _arabicMarks = RegExp('[\u064B-\u065F\u0670\u0640]');
final _alefForms = RegExp('[أإآ]');

/// Replaces Arabic (٠-٩) and Persian (۰-۹) digits with 0-9.
String toLatinDigits(String s) => s.replaceAllMapped(_easternDigits, (match) {
  final code = match[0]!.codeUnitAt(0);
  final zero = code >= _persianZero ? _persianZero : _arabicZero;
  return String.fromCharCode(code - zero + _latinZero);
});

/// Reduces [s] to a form in which common spelling variants are equal.
/// For comparison only, never for display.
String normalizeForSearch(String s) =>
    toLatinDigits(s)
        .replaceAll(_arabicMarks, '')
        .replaceAll(_alefForms, 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .toLowerCase()
        .trim();
