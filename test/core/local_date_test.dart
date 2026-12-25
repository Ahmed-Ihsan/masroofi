import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';

void main() {
  group('LocalDate', () {
    test('rejects days that do not exist', () {
      expect(() => LocalDate(2026, 2, 29), throwsArgumentError);
      expect(() => LocalDate(2026, 13, 1), throwsArgumentError);
      expect(() => LocalDate(2026, 4, 0), throwsArgumentError);
      expect(LocalDate(2028, 2, 29).toIso(), '2028-02-29');
    });

    test('knows its weekday and month', () {
      expect(LocalDate(2026, 12, 25).weekday, DateTime.friday);
      expect(LocalDate(2028, 2, 1).daysInMonth, 29);
      expect(LocalDate(2026, 12, 25).daysInMonth, 31);
      expect(LocalDate(2026, 2, 10).firstOfMonth, LocalDate(2026, 2, 1));
      expect(LocalDate(2026, 2, 10).lastOfMonth, LocalDate(2026, 2, 28));
    });

    test('adds days across month and year ends', () {
      expect(LocalDate(2026, 12, 31).addDays(1).toIso(), '2027-01-01');
      expect(LocalDate(2027, 1, 1).addDays(-1).toIso(), '2026-12-31');
    });

    // Only a time zone with daylight saving can break this one, so it is also
    // worth running with TZ=Europe/Berlin.
    test('daylight saving never drops or repeats a day', () {
      expect(LocalDate(2026, 3, 1).daysUntil(LocalDate(2026, 4, 1)), 31);
      expect(LocalDate(2026, 10, 1).daysUntil(LocalDate(2026, 11, 1)), 31);
      expect(LocalDate(2026, 11, 1).daysUntil(LocalDate(2026, 10, 1)), -31);
      expect(LocalDate(2026, 10, 25).addDays(1).toIso(), '2026-10-26');
      expect(LocalDate(2026, 3, 30).addDays(-1).toIso(), '2026-03-29');
    });

    test('takes the calendar day of a local time', () {
      expect(
        LocalDate.fromDateTime(DateTime(2026, 12, 25, 23, 59, 59)).toIso(),
        '2026-12-25',
      );
      expect(
        LocalDate.fromDateTime(DateTime(2026, 12, 25)).toIso(),
        '2026-12-25',
      );
    });

    test('round-trips through its ISO form', () {
      expect(LocalDate.parse('2026-02-03'), LocalDate(2026, 2, 3));
      expect(LocalDate(2026, 2, 3).toIso(), '2026-02-03');
    });

    test('refuses text that is not an existing YYYY-MM-DD day', () {
      for (final text in [
        '',
        '2026-2-3',
        '2026-02-29',
        '2026-13-01',
        '2026-02-03T00:00:00',
        ' 2026-02-03',
      ]) {
        expect(() => LocalDate.parse(text), throwsFormatException);
      }
    });

    test('compares by day', () {
      final a = LocalDate(2026, 9, 30), b = LocalDate(2026, 10, 1);
      expect(a.isBefore(b), isTrue);
      expect(a.isAfter(b), isFalse);
      expect(a.isBefore(a), isFalse);
      expect([b, a]..sort(), [a, b]);
      expect({a: 1}[LocalDate(2026, 9, 30)], 1);
    });
  });

  group('DateRange', () {
    final range = DateRange(LocalDate(2026, 12, 19), LocalDate(2026, 12, 25));

    test('includes both ends', () {
      expect(range.days, 7);
      expect(range.contains(LocalDate(2026, 12, 19)), isTrue);
      expect(range.contains(LocalDate(2026, 12, 25)), isTrue);
      expect(range.contains(LocalDate(2026, 12, 18)), isFalse);
      expect(range.contains(LocalDate(2026, 12, 26)), isFalse);
    });

    test('equals another range with the same ends', () {
      expect(
        range,
        DateRange(LocalDate(2026, 12, 19), LocalDate(2026, 12, 25)),
      );
    });

    test('cannot end before it starts', () {
      expect(() => DateRange(range.end, range.start), throwsArgumentError);
    });
  });
}
