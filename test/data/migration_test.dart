import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/budget_period.dart';
import 'package:msrofy/domain/models.dart';

import '../support/test_db.dart';
import 'generated/schema.dart';
import 'generated/schema_v1.dart';

final class _Killed implements Exception {
  const _Killed();
}

/// Stops once the columns are added, before the new version is saved.
class _KilledWhileUpgrading extends AppDatabase {
  _KilledWhileUpgrading(super.e);

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) =>
      statement.contains('user_version')
      ? throw const _Killed()
      : super.customStatement(statement, args);
}

void main() {
  // A new database, so that the tables of the code are compared with the
  // exported ones. When this fails after a change to the tables, raise
  // schemaVersion and write a migration: phones already have the old tables.
  test('schema matches exported v2', () async {
    final db = testDb();
    addTearDown(db.close);
    await SchemaVerifier(GeneratedHelper()).migrateAndValidate(db, 2);
  });

  group('from version 1', () {
    late File file;

    setUp(() async {
      final folder = Directory.systemTemp.createTempSync('msrofy_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      file = File('${folder.path}/msrofy.sqlite');

      final old = DatabaseAtV1(NativeDatabase(file));
      for (final row in const [
        "INSERT INTO settings (id, currency_code, week_start) VALUES (1, 'IQD', 'monday')",
        "INSERT INTO wallets (id, name, color, opening_balance, sort_order) VALUES ('w', 'كاش', 'lime', 5000, 0)",
        "INSERT INTO categories (id, name, type, icon, color, sort_order) VALUES ('c', 'أكل', 'expense', 'tag', 'orange', 0)",
        "INSERT INTO transactions (id, type, amount, wallet_id, category_id, date, created_at, updated_at) VALUES ('t', 'expense', 700, 'w', 'c', '2026-12-25', 1, 1)",
        "INSERT INTO budgets (id, amount, start_date) VALUES ('b', 600000, '2026-12-25')",
      ]) {
        await old.customStatement(row);
      }
      await old.close();
    });

    Future<void> expectAllKept() async {
      final db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final settings = await SettingsRepository(db).load();
      expect(
        (settings.currencyCode, settings.weekStart, settings.budgetPeriod),
        ('IQD', WeekStart.monday, null),
      );
      expect((await db.select(db.wallets).getSingle()).openingBalance, 5000);
      expect((await db.select(db.categories).getSingle()).name, 'أكل');
      expect((await db.select(db.transactions).getSingle()).amount, 700);
      expect((await db.select(db.budgets).getSingle()).amount, 600000);

      final period = BudgetPeriod(start: LocalDate(2026, 12, 10), days: 40);
      await SettingsRepository(db)
          .update((s) => s.copyWith(budgetPeriod: () => period));
      expect((await SettingsRepository(db).load()).budgetPeriod, period);
    }

    test('makes the tables of version 2', () async {
      final verifier = SchemaVerifier(GeneratedHelper());
      final db = AppDatabase(await verifier.startAt(1));
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 2);
    });

    test('keeps all data', expectAllKept);

    test('opens after being killed while upgrading', () async {
      final killed = _KilledWhileUpgrading(NativeDatabase(file));
      await expectLater(
        killed.select(killed.settings).get(),
        throwsA(isA<_Killed>()),
      );
      await killed.close();
      await expectAllKept();
    });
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
