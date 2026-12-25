import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/domain/txn_filter.dart';

import '../support/txns.dart';

final txns = [
  txn('coffee', category: 'dining', note: 'قهوة الصباح'),
  txn('lunch', category: 'dining', date: '2026-12-24'),
  txn('taxi', category: 'transport', wallet: 'salary', note: 'Taxi home'),
  txn('pay', type: TxnType.income, category: 'salary', wallet: 'salary'),
  txn('move', type: TxnType.transfer, wallet: 'salary', toWallet: 'savings'),
];

const names = {
  'dining': 'مطاعم وقهوة',
  'transport': 'مواصلات',
  'salary': 'راتب',
};

List<String> filtered(TxnFilter filter) => [
  for (final t in applyFilter(txns, filter, categoryName: (id) => names[id]!))
    t.id,
];

void main() {
  test('an empty filter keeps everything in order', () {
    expect(filtered(const TxnFilter()), [
      'coffee',
      'lunch',
      'taxi',
      'pay',
      'move',
    ]);
  });

  test('filters by type', () {
    expect(filtered(const TxnFilter(type: TxnType.transfer)), ['move']);
  });

  test('a wallet matches as the source or the receiver', () {
    expect(filtered(const TxnFilter(walletIds: {'savings'})), ['move']);
    expect(filtered(const TxnFilter(walletIds: {'salary'})), [
      'taxi',
      'pay',
      'move',
    ]);
  });

  test('a category filter leaves transfers out', () {
    expect(filtered(const TxnFilter(categoryIds: {'dining', 'transport'})), [
      'coffee',
      'lunch',
      'taxi',
    ]);
  });

  test('filters by date, including both ends', () {
    final range = DateRange(LocalDate(2026, 12, 23), LocalDate(2026, 12, 24));
    expect(filtered(TxnFilter(range: range)), ['lunch']);
  });

  test('every part of the filter must match', () {
    expect(
      filtered(const TxnFilter(type: TxnType.expense, walletIds: {'salary'})),
      ['taxi'],
    );
  });

  test('searches the note', () {
    expect(filtered(const TxnFilter(query: 'الصباح')), ['coffee']);
    expect(filtered(const TxnFilter(query: ' TAXI ')), ['taxi']);
  });

  test('searches the category name, ignoring spelling variants', () {
    // "coffee" matches by its note and "lunch" only by its category.
    expect(filtered(const TxnFilter(query: 'قهوه')), ['coffee', 'lunch']);
  });

  test('a search without matches gives nothing', () {
    expect(filtered(const TxnFilter(query: 'سينما')), isEmpty);
    expect(filtered(const TxnFilter(query: '  ')), hasLength(5));
  });

  test('is active when anything but the search is set', () {
    expect(const TxnFilter().isActive, isFalse);
    expect(const TxnFilter(query: 'قهوة').isActive, isFalse);
    expect(const TxnFilter(type: TxnType.income).isActive, isTrue);
    expect(const TxnFilter(categoryIds: {'dining'}).isActive, isTrue);
    expect(const TxnFilter(walletIds: {'cash'}).isActive, isTrue);
    final day = LocalDate(2026, 12, 25);
    expect(TxnFilter(range: DateRange(day, day)).isActive, isTrue);
  });

  test('a copy changes, clears or keeps each part', () {
    final day = LocalDate(2026, 12, 25);
    final filter = TxnFilter(
      type: TxnType.expense,
      categoryIds: const {'dining'},
      walletIds: const {'cash'},
      range: DateRange(day, day),
      query: 'قهوة',
    );
    final same = filter.copyWith();
    expect(same.type, TxnType.expense);
    expect(same.categoryIds, {'dining'});
    expect(same.walletIds, {'cash'});
    expect(same.range, DateRange(day, day));
    expect(same.query, 'قهوة');

    final cleared = filter.copyWith(
      type: () => null,
      categoryIds: const {},
      walletIds: const {},
      range: () => null,
    );
    expect(cleared.isActive, isFalse);
    expect(cleared.query, 'قهوة');
    expect(cleared.copyWith(query: '').query, isEmpty);
  });
}
