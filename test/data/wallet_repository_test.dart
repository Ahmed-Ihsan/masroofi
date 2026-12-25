import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/txn_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/models.dart';

import '../support/demo_data.dart';
import '../support/test_db.dart';
import '../support/txns.dart';

void main() {
  late AppDatabase db;
  late WalletRepository wallets;
  late TxnRepository txns;
  late String groceries;

  setUp(() async {
    db = testDb();
    wallets = WalletRepository(db);
    txns = TxnRepository(db);
    groceries = (await categoryIds(db))['groceries']!;
  });
  tearDown(() => db.close());

  Wallet wallet(
    String id, {
    int balance = 0,
    int order = 0,
    bool archived = false,
  }) => Wallet(
    id: id,
    name: 'Wallet $id',
    color: WalletColor.coral,
    openingBalance: balance,
    sortOrder: order,
    archived: archived,
  );

  Future<List<Wallet>> all() => wallets.watchAll().first;
  Future<List<String>> ids() async => [for (final w in await all()) w.id];

  Future<void> spend(String walletId, int amount) => txns.save(
    txn(
      'spend-$walletId',
      wallet: walletId,
      category: groceries,
      amount: amount,
    ),
    today: demoToday,
  );
  Future<void> transfer(String from, String to, int amount) => txns.save(
    txn(
      'transfer',
      type: TxnType.transfer,
      wallet: from,
      toWallet: to,
      amount: amount,
    ),
    today: demoToday,
  );

  test('the next place is after every wallet, archived ones too', () async {
    expect(await wallets.nextSortOrder(), 0);
    await wallets.save(wallet('a', order: 1));
    await wallets.save(wallet('b', order: 4, archived: true));
    expect(await wallets.nextSortOrder(), 5);
  });

  group('save', () {
    test('keeps every field, in order, with archived wallets', () async {
      final b = wallet('b', order: 1, balance: -500);
      final a = wallet('a', order: 2, archived: true);
      final c = wallet('c', order: 0);
      for (final w in [b, a, c]) {
        await wallets.save(w);
      }
      expect(await all(), [c, b, a]);
    });

    test('edits a wallet that has transactions', () async {
      await wallets.save(wallet('a'));
      await spend('a', 1000);
      final edited = wallet('a', balance: 5000).copyWith(name: 'New');
      await wallets.save(edited);
      expect(await all(), [edited]);
      expect(await wallets.hasTxns('a'), isTrue);
    });

    test('refuses to archive the last active wallet', () async {
      await wallets.save(wallet('a'));
      await expectLater(
        wallets.save(wallet('a', archived: true)),
        throwsA(isA<LastActiveWalletException>()),
      );
      expect((await all()).single.archived, isFalse);
    });
  });

  group('balances', () {
    test('include archived and unused wallets, and go below zero', () async {
      await wallets.save(wallet('a', balance: 1000));
      await wallets.save(wallet('b'));
      await wallets.save(wallet('c', balance: 700, archived: true));
      await spend('a', 3000);
      await transfer('a', 'c', 50);
      expect(await wallets.watchBalances().first, {
        'a': -2050,
        'b': 0,
        'c': 750,
      });
    });

    test('update after a transaction and a new opening balance', () async {
      await wallets.save(wallet('a', balance: 1000));
      final seen = <int?>[];
      final subscription = wallets.watchBalances().listen(
        (balances) => seen.add(balances['a']),
      );
      addTearDown(subscription.cancel);
      await pumpEventQueue();
      await spend('a', 300);
      await pumpEventQueue();
      await wallets.save(wallet('a', balance: 2000));
      await pumpEventQueue();
      expect(seen, [1000, 700, 1700]);
    });
  });

  test('reorder is saved', () async {
    for (final (index, id) in ['a', 'b', 'c'].indexed) {
      await wallets.save(wallet(id, order: index));
    }
    await wallets.reorder(['c', 'a', 'b']);
    expect(await ids(), ['c', 'a', 'b']);
  });

  group('archive', () {
    test('works while another wallet is active, and can be undone', () async {
      await wallets.save(wallet('a'));
      await wallets.save(wallet('b', order: 1));
      await wallets.setArchived('a', true);
      expect((await all()).map((w) => w.archived), [true, false]);
      await wallets.setArchived('a', false);
      expect((await all()).map((w) => w.archived), [false, false]);
    });

    test('refuses the last active wallet', () async {
      await wallets.save(wallet('a'));
      await wallets.save(wallet('b', archived: true));
      await expectLater(
        wallets.setArchived('a', true),
        throwsA(isA<LastActiveWalletException>()),
      );
      expect((await all()).firstWhere((w) => w.id == 'a').archived, isFalse);
    });
  });

  group('delete', () {
    test('removes an unused wallet', () async {
      await wallets.save(wallet('a'));
      await wallets.save(wallet('b'));
      await wallets.delete('a');
      expect(await ids(), ['b']);
    });

    test('refuses the last active wallet', () async {
      await wallets.save(wallet('a'));
      await wallets.save(wallet('b', archived: true));
      await expectLater(
        wallets.delete('a'),
        throwsA(isA<LastActiveWalletException>()),
      );
      expect(await ids(), ['a', 'b']);
    });

    test('refuses a wallet that spent or only received money', () async {
      for (final id in ['a', 'b', 'c']) {
        await wallets.save(wallet(id));
      }
      await transfer('a', 'b', 100);
      for (final id in ['a', 'b']) {
        expect(await wallets.hasTxns(id), isTrue, reason: id);
        await expectLater(
          wallets.delete(id),
          throwsA(isA<WalletInUseException>()),
          reason: id,
        );
      }
      expect(await wallets.hasTxns('c'), isFalse);
      expect(await ids(), ['a', 'b', 'c']);
    });
  });
}
