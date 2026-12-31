import 'package:drift/drift.dart';

import '../core/currency.dart';
import '../core/local_date.dart';
import '../domain/models.dart';
import 'budget_repository.dart';
import 'db/database.dart';
import 'db/mappers.dart';
import 'db/seed.dart';
import 'settings_repository.dart';

/// How much the user has saved.
final class DataCounts {
  const DataCounts({
    required this.wallets,
    required this.txns,
    required this.budgets,
  });

  final int wallets;
  final int txns;
  final int budgets;
}

/// Changes that reach across all of the data.
class AppDataRepository {
  AppDataRepository(this._db);

  final AppDatabase _db;

  /// Saves the choices of the first start, all of them or none.
  Future<void> completeOnboarding({
    required Currency currency,
    required Wallet wallet,
    int? monthlyBudget,
    required LocalDate today,
  }) => _db.transaction(() async {
    await SettingsRepository(_db).setCurrency(currency);
    // Not WalletRepository.save, which would replace an existing wallet.
    await _db.into(_db.wallets).insert(wallet.toCompanion());
    if (monthlyBudget != null) {
      await BudgetRepository(_db)
          .setAmount(amount: monthlyBudget, today: today);
    }
  });

  Future<DataCounts> counts() => _db.transaction(
    () async => DataCounts(
      wallets: await _db.wallets.count().getSingle(),
      txns: await _db.transactions.count().getSingle(),
      budgets: await _db.budgets.count().getSingle(),
    ),
  );

  /// Goes back to a new app. Only the language and theme are kept.
  Future<void> deleteAll() async {
    const defaults = AppSettings();
    await _db.transaction(() async {
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.wallets).go();
      await _db.delete(_db.categories).go();
      await seedCategories(_db);
      await _db
          .update(_db.settings)
          .write(
            SettingsCompanion(
              currencyCode: Value(defaults.currencyCode),
              currencyDecimals: Value(defaults.currencyDecimals),
              weekStart: Value(defaults.weekStart),
              lockEnabled: Value(defaults.lockEnabled),
              budgetPeriodStart: Value(defaults.budgetPeriod?.start),
              budgetPeriodDays: Value(defaults.budgetPeriod?.days),
            ),
          );
    });
    // Deleted rows stay readable in the file until it is rebuilt. SQLite
    // cannot do this inside a transaction.
    await _db.customStatement('VACUUM');
  }
}
