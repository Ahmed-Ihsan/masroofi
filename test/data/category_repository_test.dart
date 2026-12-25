import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository categories;

  setUp(() {
    db = testDb();
    categories = CategoryRepository(db);
  });
  tearDown(() => db.close());

  Future<List<TxnCategory>> all(CategoryType type) async => [
    for (final c in await categories.watchAll().first)
      if (c.type == type) c,
  ];
  Future<TxnCategory> byId(String id) async =>
      (await categories.watchAll().first).singleWhere((c) => c.id == id);

  test('lists each type in its own order', () async {
    final list = await categories.watchAll().first;
    expect(list, hasLength(17));
    expect(list.take(2).map((c) => c.nameKey), ['groceries', 'dining']);
    expect(list.skip(12).take(2).map((c) => c.nameKey), [
      'salary',
      'freelance',
    ]);
  });

  test('adds a category', () async {
    const coffee = TxnCategory(
      id: 'coffee',
      name: 'قهوة',
      type: CategoryType.expense,
      icon: 'food',
      color: CategoryColor.red,
      sortOrder: 12,
    );
    await categories.save(coffee);
    expect((await all(CategoryType.expense)).last, coffee);
  });

  test('renaming a built-in category replaces its translation key', () async {
    await seedDemo(db);
    final groceries = (await all(CategoryType.expense)).first;
    final renamed = groceries.copyWith(
      nameKey: () => null,
      name: () => 'السوق',
    );
    await categories.save(renamed);
    expect((await all(CategoryType.expense)).first, renamed);
  });

  test('reorders one type and leaves the other', () async {
    final income = await all(CategoryType.income);
    final ids = [for (final c in await all(CategoryType.expense)) c.id];
    final reversed = ids.reversed.toList();
    await categories.reorder(reversed);
    expect([for (final c in await all(CategoryType.expense)) c.id], reversed);
    expect(await all(CategoryType.income), income);
  });

  test('archives and restores a category that has transactions', () async {
    await seedDemo(db);
    final id = (await categoryIds(db))['groceries']!;
    await categories.setArchived(id, true);
    expect((await byId(id)).archived, isTrue);
    await categories.setArchived(id, false);
    expect((await byId(id)).archived, isFalse);
  });

  for (final type in CategoryType.values) {
    test('keeps one active ${type.name} category', () async {
      final [last, ...others] = await all(type);
      for (final c in others) {
        await categories.setArchived(c.id, true);
      }
      await expectLater(
        categories.setArchived(last.id, true),
        throwsA(isA<LastActiveCategoryException>()),
      );
      expect((await byId(last.id)).archived, isFalse);

      await categories.setArchived(others.first.id, false);
      await categories.setArchived(last.id, true);
      expect((await byId(last.id)).archived, isTrue);
    });
  }
}
