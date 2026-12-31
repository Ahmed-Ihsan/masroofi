import '../core/local_date.dart';
import 'budget_period.dart';

// Values with a `copyWith`. Nullable fields take a function there, so that
// `copyWith(note: () => null)` can clear them.

enum TxnType { expense, income, transfer }

enum CategoryType { expense, income }

enum WalletColor { lime, sky, coal, coral, violet, sand }

enum CategoryColor {
  blue,
  orange,
  aqua,
  yellow,
  pink,
  green,
  violet,
  red,
  gray,
}

enum WeekStart { saturday, sunday, monday }

enum AppThemeMode { system, light, dark }

/// A place money is kept in. Its balance is computed, never stored here.
final class Wallet {
  const Wallet({
    required this.id,
    required this.name,
    required this.color,
    required this.openingBalance,
    required this.sortOrder,
    this.archived = false,
  });

  final String id;
  final String name;
  final WalletColor color;

  /// In the smallest currency unit. May be negative.
  final int openingBalance;
  final int sortOrder;
  final bool archived;

  Wallet copyWith({
    String? id,
    String? name,
    WalletColor? color,
    int? openingBalance,
    int? sortOrder,
    bool? archived,
  }) => Wallet(
    id: id ?? this.id,
    name: name ?? this.name,
    color: color ?? this.color,
    openingBalance: openingBalance ?? this.openingBalance,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );

  Object get _fields => (id, name, color, openingBalance, sortOrder, archived);

  @override
  bool operator ==(Object other) => other is Wallet && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// A category of expenses or income.
final class TxnCategory {
  const TxnCategory({
    required this.id,
    this.nameKey,
    this.name,
    required this.type,
    required this.icon,
    required this.color,
    required this.sortOrder,
    this.archived = false,
  });

  final String id;

  /// Translation key of a built-in category, or null once it is renamed.
  final String? nameKey;

  /// The name typed by the user, or null for a built-in category.
  final String? name;
  final CategoryType type;
  final String icon;
  final CategoryColor color;
  final int sortOrder;
  final bool archived;

  TxnCategory copyWith({
    String? id,
    String? Function()? nameKey,
    String? Function()? name,
    CategoryType? type,
    String? icon,
    CategoryColor? color,
    int? sortOrder,
    bool? archived,
  }) => TxnCategory(
    id: id ?? this.id,
    nameKey: nameKey == null ? this.nameKey : nameKey(),
    name: name == null ? this.name : name(),
    type: type ?? this.type,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sortOrder: sortOrder ?? this.sortOrder,
    archived: archived ?? this.archived,
  );

  Object get _fields =>
      (id, nameKey, name, type, icon, color, sortOrder, archived);

  @override
  bool operator ==(Object other) =>
      other is TxnCategory && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// One expense, income or transfer.
final class Txn {
  const Txn({
    required this.id,
    required this.type,
    required this.amount,
    required this.walletId,
    this.toWalletId,
    this.categoryId,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final TxnType type;

  /// In the smallest currency unit. Always positive: [type] gives the sign.
  final int amount;
  final String walletId;

  /// The receiving wallet. Set for transfers only.
  final String? toWalletId;

  /// Null for transfers only.
  final String? categoryId;
  final LocalDate date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  Txn copyWith({
    String? id,
    TxnType? type,
    int? amount,
    String? walletId,
    String? Function()? toWalletId,
    String? Function()? categoryId,
    LocalDate? date,
    String? Function()? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Txn(
    id: id ?? this.id,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    walletId: walletId ?? this.walletId,
    toWalletId: toWalletId == null ? this.toWalletId : toWalletId(),
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    date: date ?? this.date,
    note: note == null ? this.note : note(),
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Object get _fields => (
    id,
    type,
    amount,
    walletId,
    toWalletId,
    categoryId,
    date,
    note,
    createdAt,
    updatedAt,
  );

  @override
  bool operator ==(Object other) => other is Txn && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// A budget for each month, or for each [BudgetPeriod] once one is set.
final class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.startDate,
  });

  final String id;

  /// Null for the general budget.
  final String? categoryId;

  /// For the whole of it, in the smallest currency unit.
  final int amount;
  final LocalDate startDate;

  Budget copyWith({
    String? id,
    String? Function()? categoryId,
    int? amount,
    LocalDate? startDate,
  }) => Budget(
    id: id ?? this.id,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    amount: amount ?? this.amount,
    startDate: startDate ?? this.startDate,
  );

  Object get _fields => (id, categoryId, amount, startDate);

  @override
  bool operator ==(Object other) => other is Budget && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}

/// The user's choices, and the currency of all amounts.
final class AppSettings {
  const AppSettings({
    this.currencyCode,
    this.currencyDecimals = 0,
    this.language,
    this.theme = AppThemeMode.system,
    this.weekStart = WeekStart.saturday,
    this.lockEnabled = false,
    this.budgetPeriod,
  });

  /// Null until onboarding is finished.
  final String? currencyCode;

  /// Saved with the currency, so an app update cannot change old amounts.
  final int currencyDecimals;

  /// Null follows the phone's language.
  final String? language;
  final AppThemeMode theme;
  final WeekStart weekStart;
  final bool lockEnabled;

  /// Null when budgets are for the calendar month.
  final BudgetPeriod? budgetPeriod;

  AppSettings copyWith({
    String? Function()? currencyCode,
    int? currencyDecimals,
    String? Function()? language,
    AppThemeMode? theme,
    WeekStart? weekStart,
    bool? lockEnabled,
    BudgetPeriod? Function()? budgetPeriod,
  }) => AppSettings(
    currencyCode: currencyCode == null ? this.currencyCode : currencyCode(),
    currencyDecimals: currencyDecimals ?? this.currencyDecimals,
    language: language == null ? this.language : language(),
    theme: theme ?? this.theme,
    weekStart: weekStart ?? this.weekStart,
    lockEnabled: lockEnabled ?? this.lockEnabled,
    budgetPeriod: budgetPeriod == null ? this.budgetPeriod : budgetPeriod(),
  );

  Object get _fields => (
    currencyCode,
    currencyDecimals,
    language,
    theme,
    weekStart,
    lockEnabled,
    budgetPeriod,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;
}
