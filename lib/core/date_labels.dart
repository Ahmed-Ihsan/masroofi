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

/// "نوفمبر", with the year if it is not the one of [today].
String monthLabel(LocalDate d, LocalDate today, String lang) =>
    d.year == today.year ? _format('MMMM', d, lang) : monthYearLabel(d, lang);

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

/// "31 ديسمبر", without the year even when it is another one.
String plainDayLabel(LocalDate d, String lang) =>
    rangeLabel(DateRange(d, d), lang);

/// "من 25 إلى 31 ديسمبر". The years are shown when they differ, and otherwise
/// once if it is not the year of [today].
String rangeLabel(DateRange r, String lang, {LocalDate? today}) {
  final (start, end) = (r.start, r.end);
  final patterns = _patterns(lang);
  final sameYear = start.year == end.year;
  final endsWithYear = !sameYear || (today != null && end.year != today.year);
  final full = endsWithYear ? patterns.dayYear : patterns.day;
  if (start == end) return _format(full, start, lang);

  final sameMonth = sameYear && start.month == end.month;
  // The month goes with the day it is next to: last in Arabic, first in
  // English.
  final isArabic = lang == 'ar';
  return lookupAppLocalizations(Locale(lang)).dateRange(
    _format(
      switch (sameYear) {
        false => patterns.dayYear,
        true when sameMonth && isArabic => 'd',
        true => patterns.day,
      },
      start,
      lang,
    ),
    _format(
      switch (endsWithYear) {
        _ when !sameMonth || isArabic => full,
        true => 'd, y',
        false => 'd',
      },
      end,
      lang,
    ),
  );
}
