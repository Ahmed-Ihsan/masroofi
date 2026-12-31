import 'package:drift/drift.dart';

import '../../core/local_date.dart';
import '../../domain/models.dart';

/// A day as `YYYY-MM-DD`, which sorts and compares correctly as text.
final class LocalDateConverter extends TypeConverter<LocalDate, String> {
  const LocalDateConverter();

  @override
  LocalDate fromSql(String fromDb) => LocalDate.parse(fromDb);

  @override
  String toSql(LocalDate value) => value.toIso();
}

/// A moment as UTC milliseconds. Drift's own dates keep whole seconds only.
final class UtcMillisConverter extends TypeConverter<DateTime, int> {
  const UtcMillisConverter();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

// STRICT tables refuse fractions in INTEGER columns, so no amount can become a
// double. 999999999999 below is kMaxMinor: the generator needs literal SQL.
//
// Checks on days use IS, because a check whose result is NULL passes.

@DataClassName('WalletRow')
class Wallets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => textEnum<WalletColor>()();
  IntColumn get openingBalance => integer()();
  IntColumn get sortOrder => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;

  @override
  List<String> get customConstraints => const [
    'CHECK (opening_balance BETWEEN -999999999999 AND 999999999999)',
  ];
}

@DataClassName('CategoryRow')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get nameKey => text().nullable()();
  TextColumn get name => text().nullable()();
  TextColumn get type => textEnum<CategoryType>()();
  TextColumn get icon => text()();
  TextColumn get color => textEnum<CategoryColor>()();
  IntColumn get sortOrder => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};

  /// Lets a transaction refer to a category together with its type.
  @override
  List<Set<Column>> get uniqueKeys => [
    {id, type},
  ];

  @override
  bool get isStrict => true;

  @override
  List<String> get customConstraints => const [
    "CHECK (type IN ('expense', 'income'))",
    'CHECK ((name IS NULL) <> (name_key IS NULL))',
  ];
}

@DataClassName('TxnRow')
@TableIndex(name: 'transactions_date', columns: {#date})
@TableIndex(name: 'transactions_wallet', columns: {#walletId})
@TableIndex(name: 'transactions_to_wallet', columns: {#toWalletId})
@TableIndex(name: 'transactions_category', columns: {#categoryId})
class Transactions extends Table {
  TextColumn get id => text()();
  TextColumn get type => textEnum<TxnType>()();
  IntColumn get amount => integer()();
  TextColumn get walletId => text().references(Wallets, #id)();
  TextColumn get toWalletId => text().nullable().references(Wallets, #id)();
  TextColumn get categoryId => text().nullable()();
  TextColumn get date => text().map(const LocalDateConverter())();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMillisConverter())();
  IntColumn get updatedAt => integer().map(const UtcMillisConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;

  @override
  List<String> get customConstraints => const [
    'CHECK (amount BETWEEN 1 AND 999999999999)',
    'CHECK (date(date) IS date)',
    // A transfer needs another wallet and no category. The rest is the
    // other way round.
    "CHECK (CASE WHEN type = 'transfer' "
        'THEN category_id IS NULL AND to_wallet_id IS NOT NULL '
        'AND to_wallet_id <> wallet_id '
        "WHEN type IN ('expense', 'income') "
        'THEN category_id IS NOT NULL AND to_wallet_id IS NULL '
        'ELSE FALSE END)',
    // Not enforced for transfers, whose category is NULL.
    'FOREIGN KEY (category_id, type) REFERENCES categories (id, type)',
  ];
}

/// Without a category it is the general budget. The index is on an expression
/// because UNIQUE treats every NULL as different.
@DataClassName('BudgetRow')
@TableIndex.sql(
  "CREATE UNIQUE INDEX budgets_category ON budgets (COALESCE(category_id, ''))",
)
class Budgets extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  IntColumn get amount => integer()();
  TextColumn get startDate => text().map(const LocalDateConverter())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;

  @override
  List<String> get customConstraints => const [
    'CHECK (amount BETWEEN 1 AND 999999999999)',
    'CHECK (date(start_date) IS start_date)',
  ];
}

/// A single row. The defaults are those of `AppSettings`.
@DataClassName('SettingsRow')
class Settings extends Table {
  IntColumn get id => integer()();
  TextColumn get currencyCode => text().nullable()();
  IntColumn get currencyDecimals => integer().withDefault(const Constant(0))();
  TextColumn get language => text().nullable()();
  TextColumn get theme =>
      textEnum<AppThemeMode>().withDefault(const Constant('system'))();
  TextColumn get weekStart =>
      textEnum<WeekStart>().withDefault(const Constant('saturday'))();
  BoolColumn get lockEnabled => boolean().withDefault(const Constant(false))();

  // Added in version 2, so they are last and their checks are on the columns.
  // Both are null, or neither: a pair is only ever written together.
  TextColumn get budgetPeriodStart => text()
      .map(const LocalDateConverter())
      .nullable()
      .check(
        const CustomExpression(
          'date(budget_period_start) IS budget_period_start',
        ),
      )();

  /// At most `BudgetPeriod.maxDays`.
  IntColumn get budgetPeriodDays => integer().nullable().check(
    const CustomExpression('budget_period_days BETWEEN 1 AND 40'),
  )();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;

  @override
  List<String> get customConstraints => const ['CHECK (id = 1)'];
}
