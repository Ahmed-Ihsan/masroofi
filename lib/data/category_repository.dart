import 'package:drift/drift.dart';

import '../domain/models.dart';
import 'db/database.dart';
import 'db/mappers.dart';

class CategoryRepository {
  CategoryRepository(this._db);

  final AppDatabase _db;

  /// Expenses then income, each in the user's order, with archived ones.
  Stream<List<TxnCategory>> watchAll() {
    final query = _db.select(_db.categories)
      ..orderBy([
        (c) => OrderingTerm.asc(c.type),
        (c) => OrderingTerm.asc(c.sortOrder),
        (c) => OrderingTerm.asc(c.id),
      ]);
    return query.map((row) => row.toModel()).watch();
  }

  /// Adds the category, or replaces the one with the same id.
  Future<void> save(TxnCategory c) =>
      _db.into(_db.categories).insertOnConflictUpdate(c.toCompanion());

  /// Orders the categories of one type.
  Future<void> reorder(List<String> ids) => _db.batch((batch) {
    for (final (index, id) in ids.indexed) {
      batch.update(
        _db.categories,
        CategoriesCompanion(sortOrder: Value(index)),
        where: (c) => c.id.equals(id),
      );
    }
  });

  Future<void> setArchived(String id, bool archived) =>
      (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        CategoriesCompanion(archived: Value(archived)),
      );
}
