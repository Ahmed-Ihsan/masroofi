import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/domain/txn_grouping.dart';

import '../support/txns.dart';

/// Each group as `start..end: ids`.
List<String> summary(
  List<Txn> txns,
  GroupBy by, [
  WeekStart weekStart = WeekStart.saturday,
]) => [
  for (final group in groupTxns(txns, by, weekStart))
    '${group.range}: ${group.txns.map((t) => t.id).join(' ')}',
];

void main() {
  test('groups by day with the newest day first', () {
    expect(
      summary([
        txn('a', date: '2026-12-23'),
        txn('b', date: '2026-12-25'),
        txn('c', date: '2026-12-23', minute: 1),
      ], GroupBy.day),
      ['2026-12-25..2026-12-25: b', '2026-12-23..2026-12-23: c a'],
    );
  });

  test('orders a day by creation time, newest first', () {
    expect(
      summary([
        txn('first', minute: 1),
        txn('third', minute: 3),
        txn('second', minute: 2),
      ], GroupBy.day),
      ['2026-12-25..2026-12-25: third second first'],
    );
  });

  test('orders by date before creation time inside a longer group', () {
    expect(
      summary([
        txn('older day, added late', date: '2026-12-01', minute: 9),
        txn('newer day', date: '2026-12-02'),
      ], GroupBy.month),
      ['2026-12-01..2026-12-31: newer day older day, added late'],
    );
  });

  test('groups by week from the chosen first day', () {
    final txns = [
      txn('fri', date: '2026-12-25'),
      txn('sat', date: '2026-12-19'),
      txn('fri before', date: '2026-12-18'),
    ];
    expect(summary(txns, GroupBy.week), [
      '2026-12-19..2026-12-25: fri sat',
      '2026-12-12..2026-12-18: fri before',
    ]);
    expect(summary(txns, GroupBy.week, WeekStart.monday), [
      '2026-12-21..2026-12-27: fri',
      '2026-12-14..2026-12-20: sat fri before',
    ]);
  });

  test('keeps the same month of different years apart', () {
    expect(
      summary([
        txn('old', date: '2025-12-25'),
        txn('new', date: '2026-12-25'),
      ], GroupBy.month),
      ['2026-12-01..2026-12-31: new', '2025-12-01..2025-12-31: old'],
    );
  });

  test('spent counts expenses only', () {
    final group = groupTxns(
      [
        txn('a', amount: 4500),
        txn('b', amount: 8000),
        txn('c', type: TxnType.income, amount: 250000),
        txn('d', type: TxnType.transfer, amount: 50000, toWallet: 'savings'),
      ],
      GroupBy.day,
      WeekStart.saturday,
    ).single;
    expect(group.spent, 12500);
    expect(group.range.start, LocalDate(2026, 12, 25));
  });

  test('leaves the given list as it was, and nothing gives no groups', () {
    final txns = [txn('a', date: '2026-12-01'), txn('b', date: '2026-12-02')];
    groupTxns(txns, GroupBy.day, WeekStart.saturday);
    expect([for (final t in txns) t.id], ['a', 'b']);
    expect(groupTxns([], GroupBy.week, WeekStart.saturday), isEmpty);
  });
}
