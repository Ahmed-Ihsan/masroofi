import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../core/local_date.dart';
import '../domain/models.dart';
import 'db/database.dart';
import 'db/mappers.dart';

class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;

  /// The general budget first. Includes budgets of archived categories, which
  /// are kept for when the category comes back but must not be shown.
  Stream<List<Budget>> watchAll() {
    final query = _db.select(_db.budgets)
      ..orderBy([(b) => OrderingTerm.asc(b.categoryId)]);
    return query.map((row) => row.toModel()).watch();
  }

  /// Sets the budget of an expense category, or the general one without a
  /// [categoryId]. A new budget starts [today]; a changed one keeps its start.
  Future<void> setAmount({
    String? categoryId,
    required int amount,
    required LocalDate today,
  }) => _db.transaction(() async {
    if (categoryId != null) await _checkIsExpense(categoryId);

    final updated =
        await (_db.update(_db.budgets)
              ..where((b) => b.categoryId.equalsNullable(categoryId)))
            .write(BudgetsCompanion(amount: Value(amount)));
    if (updated > 0) return;

    await _db
        .into(_db.budgets)
        .insert(
          BudgetsCompanion.insert(
            id: const Uuid().v4(),
            categoryId: Value(categoryId),
            amount: amount,
            startDate: today,
          ),
        );
  });

  Future<void> delete(String id) =>
      (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();

  /// The database itself accepts a budget on an income category.
  Future<void> _checkIsExpense(String categoryId) async {
    final category = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(categoryId))).getSingleOrNull();
    if (category?.type != CategoryType.expense) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'Not an expense category',
      );
    }
  }
}
