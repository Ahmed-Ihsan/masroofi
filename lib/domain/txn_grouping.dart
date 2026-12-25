import '../core/local_date.dart';
import 'models.dart';
import 'period.dart';

enum GroupBy { day, week, month }

/// The transactions of one day, week or month.
final class TxnGroup {
  const TxnGroup({required this.range, required this.txns});

  /// The whole day, week or month, not only the days that have transactions.
  final DateRange range;

  /// Newest first, never empty.
  final List<Txn> txns;

  /// Expenses only, without income and transfers.
  int get spent => txns
      .where((txn) => txn.type == TxnType.expense)
      .fold(0, (sum, txn) => sum + txn.amount);
}

/// Groups [txns], given in any order, with the newest group first.
List<TxnGroup> groupTxns(List<Txn> txns, GroupBy by, WeekStart weekStart) {
  final groups = <TxnGroup>[];
  for (final txn in [...txns]..sort(_newestFirst)) {
    if (groups.isEmpty || !groups.last.range.contains(txn.date)) {
      groups.add(TxnGroup(range: _rangeOf(txn.date, by, weekStart), txns: []));
    }
    groups.last.txns.add(txn);
  }
  return groups;
}

DateRange _rangeOf(LocalDate date, GroupBy by, WeekStart weekStart) =>
    switch (by) {
      GroupBy.day => DateRange(date, date),
      GroupBy.week => Period.containing(PeriodKind.week, date, weekStart).range,
      GroupBy.month => Period.containing(
        PeriodKind.month,
        date,
        weekStart,
      ).range,
    };

/// By day, then by creation time. The id only makes the order repeatable.
int _newestFirst(Txn a, Txn b) {
  final byDate = b.date.compareTo(a.date);
  if (byDate != 0) return byDate;
  final byCreation = b.createdAt.compareTo(a.createdAt);
  return byCreation != 0 ? byCreation : b.id.compareTo(a.id);
}
