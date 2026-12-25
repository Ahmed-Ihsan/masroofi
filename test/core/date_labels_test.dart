import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/date_labels.dart';
import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/core/local_date.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));
  final today = LocalDate(2026, 12, 25);

  test('names the month and year', () {
    expect(monthYearLabel(today, 'ar'), 'ديسمبر 2026');
    expect(monthYearLabel(today, 'en'), 'December 2026');
  });

  test('shortDayLabel leaves the weekday out', () {
    expect(shortDayLabel(today, today, ar), 'اليوم');
    expect(shortDayLabel(LocalDate(2026, 12, 24), today, ar), 'أمس');
    expect(shortDayLabel(LocalDate(2026, 12, 23), today, ar), '23 ديسمبر');
    expect(shortDayLabel(LocalDate(2026, 12, 23), today, en), 'December 23');
    expect(shortDayLabel(LocalDate(2025, 12, 23), today, ar), '23 ديسمبر 2025');
  });

  group('dayLabel', () {
    test('uses words for today and yesterday', () {
      expect(dayLabel(today, today, ar), 'اليوم');
      expect(dayLabel(LocalDate(2026, 12, 24), today, ar), 'أمس');
      expect(dayLabel(today, today, en), 'Today');
      expect(dayLabel(LocalDate(2026, 12, 24), today, en), 'Yesterday');
    });

    test('calls 31 December yesterday on New Year\'s Day', () {
      final newYear = LocalDate(2027, 1, 1);
      expect(dayLabel(LocalDate(2026, 12, 31), newYear, ar), 'أمس');
    });

    test('names the weekday of older days', () {
      expect(
        dayLabel(LocalDate(2026, 12, 23), today, ar),
        'الأربعاء 23 ديسمبر',
      );
      expect(
        dayLabel(LocalDate(2026, 12, 23), today, en),
        'Wednesday, December 23',
      );
    });

    test('adds the year when it is not the current one', () {
      expect(
        dayLabel(LocalDate(2025, 12, 23), today, ar),
        'الثلاثاء 23 ديسمبر 2025',
      );
      expect(
        dayLabel(LocalDate(2025, 12, 23), today, en),
        'Tuesday, December 23, 2025',
      );
    });

    test('does not call tomorrow anything special', () {
      expect(dayLabel(LocalDate(2026, 12, 26), today, ar), 'السبت 26 ديسمبر');
    });
  });

  group('monthLabel', () {
    test('is the name of the month in the current year', () {
      expect(monthLabel(LocalDate(2026, 11, 1), today, 'ar'), 'نوفمبر');
      expect(monthLabel(LocalDate(2026, 11, 1), today, 'en'), 'November');
    });

    test('has the year when it is another one', () {
      expect(monthLabel(LocalDate(2025, 12, 1), today, 'ar'), 'ديسمبر 2025');
      expect(monthLabel(LocalDate(2025, 12, 1), today, 'en'), 'December 2025');
    });
  });

  group('rangeLabel', () {
    void check(LocalDate start, LocalDate end, String arabic, String english) {
      final range = DateRange(start, end);
      expect(rangeLabel(range, 'ar'), arabic);
      expect(rangeLabel(range, 'en'), english);
    }

    test('names a shared month once', () {
      check(
        LocalDate(2026, 12, 25),
        LocalDate(2026, 12, 31),
        'من 25 إلى 31 ديسمبر',
        'December 25 to 31',
      );
    });

    test('names both months when they differ', () {
      check(
        LocalDate(2026, 11, 28),
        LocalDate(2026, 12, 4),
        'من 28 نوفمبر إلى 4 ديسمبر',
        'November 28 to December 4',
      );
    });

    test('adds both years when they differ', () {
      check(
        LocalDate(2026, 12, 26),
        LocalDate(2027, 1, 1),
        'من 26 ديسمبر 2026 إلى 1 يناير 2027',
        'December 26, 2026 to January 1, 2027',
      );
    });

    test('writes a single day as a day', () {
      check(today, today, '25 ديسمبر', 'December 25');
    });

    test('adds the year once when it is not the current one', () {
      void checkPast(
        LocalDate start,
        LocalDate end,
        String arabic,
        String english,
      ) {
        final range = DateRange(start, end);
        expect(rangeLabel(range, 'ar', today: today), arabic);
        expect(rangeLabel(range, 'en', today: today), english);
      }

      checkPast(
        LocalDate(2025, 3, 1),
        LocalDate(2025, 3, 7),
        'من 1 إلى 7 مارس 2025',
        'March 1 to 7, 2025',
      );
      checkPast(
        LocalDate(2025, 3, 29),
        LocalDate(2025, 4, 4),
        'من 29 مارس إلى 4 أبريل 2025',
        'March 29 to April 4, 2025',
      );
      checkPast(
        LocalDate(2025, 3, 1),
        LocalDate(2025, 3, 1),
        '1 مارس 2025',
        'March 1, 2025',
      );
      checkPast(
        LocalDate(2026, 12, 19),
        today,
        'من 19 إلى 25 ديسمبر',
        'December 19 to 25',
      );
    });
  });
}
