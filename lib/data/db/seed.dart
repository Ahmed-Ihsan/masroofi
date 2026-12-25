import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models.dart';
import 'database.dart';

typedef _Seed = (String nameKey, String icon, CategoryColor color);

const List<_Seed> _expense = [
  ('groceries', 'cart', CategoryColor.orange),
  ('dining', 'food', CategoryColor.aqua),
  ('transport', 'car', CategoryColor.yellow),
  ('housing', 'house2', CategoryColor.blue),
  ('bills', 'bill', CategoryColor.pink),
  ('health', 'health', CategoryColor.red),
  ('shopping', 'bag', CategoryColor.violet),
  ('education', 'book', CategoryColor.green),
  ('fun', 'game', CategoryColor.blue),
  ('family', 'gift', CategoryColor.pink),
  ('subscriptions', 'repeat', CategoryColor.violet),
  ('other', 'dots', CategoryColor.gray),
];

const List<_Seed> _income = [
  ('salary', 'salary', CategoryColor.green),
  ('freelance', 'laptop', CategoryColor.aqua),
  ('giftIncome', 'gift', CategoryColor.pink),
  ('refund', 'restore', CategoryColor.blue),
  ('otherIncome', 'dots', CategoryColor.gray),
];

/// Adds the built-in categories. Each type is ordered on its own, from 0.
Future<void> seedCategories(AppDatabase db) => db.batch((batch) {
  batch.insertAll(db.categories, [
    ..._rows(CategoryType.expense, _expense),
    ..._rows(CategoryType.income, _income),
  ]);
});

Iterable<CategoriesCompanion> _rows(CategoryType type, List<_Seed> seeds) =>
    seeds.indexed.map((entry) {
      final (index, (nameKey, icon, color)) = entry;
      return CategoriesCompanion.insert(
        id: const Uuid().v4(),
        nameKey: Value(nameKey),
        type: type,
        icon: icon,
        color: color,
        sortOrder: index,
      );
    });
