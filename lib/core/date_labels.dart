import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'l10n/app_localizations.dart';
import 'local_date.dart';

/// Loads the month and day names, and keeps 0-9 in Arabic dates.
Future<void> initDateLabels() async {
  await initializeDateFormatting();
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
}

/// The order of day and month, by language.
typedef _Patterns = ({String day, String dayYear, String weekday});

const _Patterns _arabic = (
  day: 'd MMMM',
  dayYear: 'd MMMM y',
  weekday: 'EEEE ',
);
const _Patterns _english = (
  day: 'MMMM d',
  dayYear: 'MMMM d, y',
  weekday: 'EEEE, ',
);

_Patterns _patterns(String lang) => lang == 'ar' ? _arabic : _english;

String _format(String pattern, LocalDate date, String lang) => DateFormat(
  pattern,
  lang,
).format(DateTime.utc(date.year, date.month, date.day));

/// "ديسمبر 2026"
String monthYearLabel(LocalDate d, String lang) => _format('MMMM y', d, lang);

/// "اليوم", "أمس" or "الأربعاء 23 ديسمبر", with the year if it is another one.
String dayLabel(LocalDate d, LocalDate today, AppLocalizations l) =>
    _dayLabel(d, today, l, _patterns(l.localeName).weekday);

/// [dayLabel] without the weekday, for small buttons: "23 ديسمبر".
String shortDayLabel(LocalDate d, LocalDate today, AppLocalizations l) =>
    _dayLabel(d, today, l, '');

String _dayLabel(
  LocalDate d,
  LocalDate today,
  AppLocalizations l,
  String weekday,
) {
  if (d == today) return l.today;
  if (d == today.addDays(-1)) return l.yesterday;
  final lang = l.localeName;
  final patterns = _patterns(lang);
  final date = d.year == today.year ? patterns.day : patterns.dayYear;
  return _format('$weekday$date', d, lang);
}

/// "من 25 إلى 31 ديسمبر". The years are shown only when they differ.
String rangeLabel(DateRange r, String lang) {
  final (start, end) = (r.start, r.end);
  final patterns = _patterns(lang);
  if (start == end) return _format(patterns.day, start, lang);

  final sameYear = start.year == end.year;
  final sameMonth = sameYear && start.month == end.month;
  final full = sameYear ? patterns.day : patterns.dayYear;
  // The month goes with the day it is next to: last in Arabic, first in
  // English.
  final isArabic = lang == 'ar';
  return lookupAppLocalizations(Locale(lang)).dateRange(
    _format(sameMonth && isArabic ? 'd' : full, start, lang),
    _format(sameMonth && !isArabic ? 'd' : full, end, lang),
  );
}
