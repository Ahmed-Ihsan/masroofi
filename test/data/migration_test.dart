import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_db.dart';
import 'generated/schema.dart';

void main() {
  // A new database, so that the tables of the code are compared with the
  // exported ones. When this fails after a change to the tables, raise
  // schemaVersion and write a migration: phones already have the old tables.
  test('schema matches exported v1', () async {
    final db = testDb();
    addTearDown(db.close);
    await SchemaVerifier(GeneratedHelper()).migrateAndValidate(db, 1);
  });

  // The verifier above overlooks this option.
  test('every table is STRICT', () async {
    final db = testDb();
    addTearDown(db.close);
    final tables = await db
        .customSelect(
          'SELECT name, strict FROM pragma_table_list '
          "WHERE schema = 'main' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      {for (final row in tables) row.data['name']: row.data['strict']},
      {for (final table in db.allTables) table.actualTableName: 1},
    );
  });
}
