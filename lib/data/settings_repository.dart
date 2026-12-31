import 'package:drift/drift.dart';

import '../core/currency.dart';
import '../domain/models.dart';
import 'db/database.dart';
import 'db/mappers.dart';

/// Amounts are already saved in the current currency.
final class CurrencyLockedException implements Exception {
  const CurrencyLockedException();
}

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Selectable<AppSettings> get _settings =>
      _db.select(_db.settings).map((row) => row.toModel());

  Stream<AppSettings> watch() => _settings.watchSingle();

  Future<AppSettings> load() => _settings.getSingle();

  /// Saves the result of [change]. The currency is changed by [setCurrency]
  /// only, because it may be locked.
  Future<void> update(AppSettings Function(AppSettings) change) =>
      _db.transaction(() async {
        final before = await load();
        final after = change(before);
        if (after.currencyCode != before.currencyCode ||
            after.currencyDecimals != before.currencyDecimals) {
          throw ArgumentError('Use setCurrency to change the currency');
        }
        await _db
            .update(_db.settings)
            .write(
              SettingsCompanion(
                language: Value(after.language),
                theme: Value(after.theme),
                weekStart: Value(after.weekStart),
                lockEnabled: Value(after.lockEnabled),
                budgetPeriodStart: Value(after.budgetPeriod?.start),
                budgetPeriodDays: Value(after.budgetPeriod?.days),
              ),
            );
      });

  /// Whether no amount is saved yet.
  Stream<bool> watchCanChangeCurrency() => _canChangeCurrency.watchSingle();

  /// Throws a [CurrencyLockedException] once an amount is saved.
  Future<void> setCurrency(Currency c) => _db.transaction(() async {
    if (!await _canChangeCurrency.getSingle()) {
      throw const CurrencyLockedException();
    }
    await _db
        .update(_db.settings)
        .write(
          SettingsCompanion(
            currencyCode: Value(c.code),
            currencyDecimals: Value(c.decimals),
          ),
        );
  });

  Selectable<bool> get _canChangeCurrency => _db
      .customSelect(
        '''
        SELECT NOT EXISTS (SELECT 1 FROM transactions)
          AND NOT EXISTS (SELECT 1 FROM budgets)
          AND NOT EXISTS (SELECT 1 FROM wallets WHERE opening_balance <> 0)
          AS can_change
        ''',
        readsFrom: {_db.transactions, _db.budgets, _db.wallets},
      )
      .map((row) => row.read<bool>('can_change'));
}
