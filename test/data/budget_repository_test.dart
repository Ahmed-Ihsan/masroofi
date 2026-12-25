import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/budget_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository budgets;
  late Map<String, String> categories;
  final firstDay = LocalDate(2026, 12, 10);
  final later = LocalDate(2026, 12, 25);

  setUp(() async {
    db = testDb();
    budgets = BudgetRepository(db);
    categories = await categoryIds(db);
  });
  tearDown(() => db.close());

  Future<List<Budget>> all() => budgets.watchAll().first;

  for (final key in [null, 'groceries']) {
    final name = key == null ? 'general budget' : 'category budget';

    test('$name: a new amount keeps the start date', () async {
      final categoryId = categories[key];
      await budgets.setAmount(
        categoryId: categoryId,
        amount: 500,
        today: firstDay,
      );
      final first = (await all()).single;
      expect(first.categoryId, categoryId);
      expect((first.amount, first.startDate), (500, firstDay));

      await budgets.setAmount(
        categoryId: categoryId,
        amount: 900,
        today: later,
      );
      expect(await all(), [first.copyWith(amount: 900)]);
    });

    test('$name: deleting and adding again starts anew', () async {
      final categoryId = categories[key];
      await budgets.setAmount(
        categoryId: categoryId,
        amount: 500,
        today: firstDay,
      );
      await budgets.delete((await all()).single.id);
      expect(await all(), isEmpty);
      await budgets.setAmount(
        categoryId: categoryId,
        amount: 500,
        today: later,
      );
      expect((await all()).single.startDate, later);
    });
  }

  test('the general budget and each category are separate', () async {
    for (final (key, amount) in [(null, 3), ('groceries', 2), ('dining', 1)]) {
      await budgets.setAmount(
        categoryId: categories[key],
        amount: amount,
        today: firstDay,
      );
    }
    expect(
      {for (final b in await all()) b.categoryId: b.amount},
      {null: 3, categories['groceries']: 2, categories['dining']: 1},
    );
  });

  test('refuses income and unknown categories', () async {
    for (final id in [categories['salary']!, 'unknown']) {
      await expectLater(
        budgets.setAmount(categoryId: id, amount: 500, today: firstDay),
        throwsArgumentError,
        reason: id,
      );
    }
    expect(await all(), isEmpty);
  });
}
