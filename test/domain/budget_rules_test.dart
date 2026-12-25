import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/domain/budget_rules.dart';

BudgetAlert? alert(int before, int after) => budgetAlert(
  limits: {'food': 250000},
  before: {'food': before},
  after: {'food': after},
);

void main() {
  test('usagePercent rounds to the nearest percent', () {
    expect(usagePercent(0, 1000), 0);
    expect(usagePercent(126000, 120000), 105);
    expect(usagePercent(214500, 250000), 86);
    expect(usagePercent(932500, 1200000), 78);
  });

  test('usagePercent does not show a limit before it is reached', () {
    expect(usagePercent(796, 1000), 79);
    expect(usagePercent(800, 1000), 80);
    expect(usagePercent(9996, 10000), 99);
    expect(usagePercent(10000, 10000), 100);
  });

  test('usageLevel changes exactly at 80% and 100%', () {
    expect(usageLevel(799, 1000), UsageLevel.normal);
    expect(usageLevel(800, 1000), UsageLevel.near);
    expect(usageLevel(999, 1000), UsageLevel.near);
    expect(usageLevel(1000, 1000), UsageLevel.over);
  });

  // A tiny budget can round down to zero in its first month.
  test('a zero budget is used up by any spending', () {
    expect((usagePercent(0, 0), usageLevel(0, 0)), (0, UsageLevel.normal));
    expect((usagePercent(5, 0), usageLevel(5, 0)), (100, UsageLevel.over));
  });

  group('budgetAlert', () {
    test('reports the limit that was crossed', () {
      final near = alert(199999, 200000)!;
      expect(
        (near.categoryId, near.threshold, near.spent, near.budget),
        ('food', 80, 200000, 250000),
      );
      expect(alert(210000, 250000)!.threshold, 100);
    });

    test('crossing both limits at once gives a single 100% alert', () {
      expect(alert(150000, 250000)!.threshold, 100);
    });

    test('is silent when no limit was crossed upwards', () {
      expect(alert(200000, 210000), isNull);
      expect(alert(260000, 270000), isNull);
      expect(alert(210000, 190000), isNull);
      expect(alert(100, 200), isNull);
    });

    test('treats a missing total as zero', () {
      final first = budgetAlert(
        limits: {'food': 100},
        before: {},
        after: {'food': 80},
      );
      expect(first!.threshold, 80);
      expect(
        budgetAlert(limits: {'food': 100}, before: {}, after: {'car': 500}),
        isNull,
      );
    });

    test('the higher limit wins over the general budget', () {
      final result = budgetAlert(
        limits: {null: 1000, 'food': 100},
        before: {null: 790, 'food': 90},
        after: {null: 800, 'food': 100},
      )!;
      expect((result.categoryId, result.threshold), ('food', 100));
    });

    test('the general budget wins a tie, whatever the order', () {
      for (final limits in [
        {null: 1000, 'food': 100},
        {'food': 100, null: 1000},
      ]) {
        final result = budgetAlert(
          limits: limits,
          before: {null: 790, 'food': 70},
          after: {null: 805, 'food': 85},
        )!;
        expect((result.categoryId, result.threshold), (null, 80));
        expect((result.spent, result.budget), (805, 1000));
      }
    });
  });
}
