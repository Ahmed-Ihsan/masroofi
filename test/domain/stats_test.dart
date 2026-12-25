import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/domain/period.dart';
import 'package:msrofy/domain/stats.dart';

final december = Period.containing(
  PeriodKind.month,
  LocalDate(2026, 12, 25),
  WeekStart.saturday,
);

const designSpending = {
  'shop': 30000,
  'rent': 350000,
  'groc': 214500,
  'food': 126000,
  'car': 92000,
  'bill': 75000,
  'health': 45000,
};

PeriodStats stats({
  Map<String, int> spent = designSpending,
  int previous = 1060000,
  LocalDate? today,
}) => periodStats(
  period: december,
  today: today ?? LocalDate(2026, 12, 25),
  spentByCategory: spent,
  previousSpent: previous,
);

void main() {
  test('apportionPercents always adds up to 100', () {
    expect(apportionPercents([350000, 214500, 126000, 92000, 75000, 75000]), [
      38,
      23,
      13,
      10,
      8,
      8,
    ]);
    expect(apportionPercents([1, 1, 1]), [34, 33, 33]);
    expect(apportionPercents([999, 1]), [100, 0]);
    expect(apportionPercents([5]), [100]);
  });

  test('apportionPercents of nothing is all zeros', () {
    expect(apportionPercents([0, 0]), [0, 0]);
    expect(apportionPercents([]), isEmpty);
  });

  test('matches the figures of the design', () {
    final s = stats();
    expect((s.total, s.averagePerDay, s.changePercent), (932500, 37300, -12));
    expect([for (final x in s.slices) x.percent], [38, 23, 13, 10, 8, 8]);
  });

  test('keeps the five largest categories and groups the rest', () {
    final s = stats();
    expect(s.slices, hasLength(6));
    expect(
      [for (final x in s.slices.take(5)) x.categoryIds.single],
      ['rent', 'groc', 'food', 'car', 'bill'],
    );
    expect(s.slices.take(5).any((x) => x.isOther), isFalse);
    expect(s.slices.last.isOther, isTrue);
    expect(s.slices.last.categoryIds, ['health', 'shop']);
    expect(s.slices.last.amount, 75000);
  });

  test('five categories or fewer have no "other" slice', () {
    final s = stats(spent: {'a': 5, 'b': 4, 'c': 3, 'd': 2, 'e': 1});
    expect(s.slices, hasLength(5));
    expect(s.slices.last.isOther, isFalse);
  });

  test('leaves out categories without spending', () {
    final s = stats(spent: {'a': 0, 'b': 10});
    expect(s.slices.single.categoryIds, ['b']);
  });

  test('equal categories keep one order, whatever the input order', () {
    for (final spent in [
      {'a': 10, 'b': 10},
      {'b': 10, 'a': 10},
    ]) {
      final s = stats(spent: spent);
      expect([for (final x in s.slices) x.categoryIds.single], ['a', 'b']);
    }
  });

  test('the average is rounded down over the elapsed days', () {
    final spent = {'a': 100};
    expect(
      stats(spent: spent, today: LocalDate(2026, 12, 3)).averagePerDay,
      33,
    );
    expect(stats(spent: spent, today: LocalDate(2027, 2, 1)).averagePerDay, 3);
  });

  test('a period that has not begun has no average', () {
    final s = stats(spent: {'a': 100}, today: LocalDate(2026, 11, 30));
    expect(s.averagePerDay, 0);
  });

  test('the change is rounded to the nearest percent, both ways', () {
    int? change(int now, int before) =>
        stats(spent: {'a': now}, previous: before).changePercent;
    expect(change(1126, 1000), 13);
    expect(change(1124, 1000), 12);
    expect(change(874, 1000), -13);
    expect(change(1000, 1000), 0);
    expect(change(3000, 1000), 200);
  });

  test('there is no change figure without previous spending', () {
    expect(stats(previous: 0).changePercent, isNull);
  });

  test('an empty period has no slices', () {
    final s = stats(spent: {});
    expect((s.total, s.averagePerDay, s.changePercent), (0, 0, -100));
    expect(s.slices, isEmpty);
  });
}
