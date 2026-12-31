import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/local_date.dart';
import '../../domain/models.dart';
import 'seed.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Wallets, Categories, Transactions, Budgets, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens `msrofy.sqlite` in the app's private documents folder.
  AppDatabase.open() : super(driftDatabase(name: 'msrofy'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // All or nothing: Android may kill the app during its first start, and
    // half a database would fail to open ever after. Drift sets the version
    // only later, so it is saved here together with the tables.
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await into(settings).insert(const SettingsCompanion());
      await seedCategories(this);
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // All or nothing too: a column that is already there cannot be added
    // again on the next start.
    onUpgrade: (m, from, to) => transaction(() async {
      if (from < 2) {
        await m.addColumn(settings, settings.budgetPeriodStart);
        await m.addColumn(settings, settings.budgetPeriodDays);
      }
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    // SQLite leaves foreign keys off on every new connection.
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
