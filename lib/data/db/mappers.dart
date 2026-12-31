import 'package:drift/drift.dart';

import '../../domain/budget_period.dart';
import '../../domain/models.dart';
import 'database.dart';

// Companions set every column, also to null. Drift leaves out the nulls of a
// row class in an upsert, so an edit could never clear a field.

extension WalletRowMapper on WalletRow {
  Wallet toModel() => Wallet(
    id: id,
    name: name,
    color: color,
    openingBalance: openingBalance,
    sortOrder: sortOrder,
    archived: archived,
  );
}

extension WalletMapper on Wallet {
  WalletsCompanion toCompanion() => WalletsCompanion(
    id: Value(id),
    name: Value(name),
    color: Value(color),
    openingBalance: Value(openingBalance),
    sortOrder: Value(sortOrder),
    archived: Value(archived),
  );
}

extension CategoryRowMapper on CategoryRow {
  TxnCategory toModel() => TxnCategory(
    id: id,
    nameKey: nameKey,
    name: name,
    type: type,
    icon: icon,
    color: color,
    sortOrder: sortOrder,
    archived: archived,
  );
}

extension CategoryMapper on TxnCategory {
  CategoriesCompanion toCompanion() => CategoriesCompanion(
    id: Value(id),
    nameKey: Value(nameKey),
    name: Value(name),
    type: Value(type),
    icon: Value(icon),
    color: Value(color),
    sortOrder: Value(sortOrder),
    archived: Value(archived),
  );
}

extension TxnRowMapper on TxnRow {
  Txn toModel() => Txn(
    id: id,
    type: type,
    amount: amount,
    walletId: walletId,
    toWalletId: toWalletId,
    categoryId: categoryId,
    date: date,
    note: note,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

extension TxnMapper on Txn {
  TransactionsCompanion toCompanion() => TransactionsCompanion(
    id: Value(id),
    type: Value(type),
    amount: Value(amount),
    walletId: Value(walletId),
    toWalletId: Value(toWalletId),
    categoryId: Value(categoryId),
    date: Value(date),
    note: Value(note),
    createdAt: Value(createdAt),
    updatedAt: Value(updatedAt),
  );
}

extension BudgetRowMapper on BudgetRow {
  Budget toModel() => Budget(
    id: id,
    categoryId: categoryId,
    amount: amount,
    startDate: startDate,
  );
}

extension SettingsRowMapper on SettingsRow {
  AppSettings toModel() => AppSettings(
    currencyCode: currencyCode,
    currencyDecimals: currencyDecimals,
    language: language,
    theme: theme,
    weekStart: weekStart,
    lockEnabled: lockEnabled,
    budgetPeriod: switch ((budgetPeriodStart, budgetPeriodDays)) {
      (final start?, final days?) => BudgetPeriod(start: start, days: days),
      _ => null,
    },
  );
}
