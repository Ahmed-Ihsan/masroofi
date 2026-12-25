import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/db/database.dart' hide TxnRow;
import 'package:msrofy/data/db/mappers.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/data/wallet_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/txn_row.dart';
import 'package:msrofy/ui/wallet_card.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/txns.dart';
import '../support/usable.dart';

/// The whole page of the mockup.
const _tall = Size(390, 928);

const _transfer = 'تحويل بين محفظتين';
const _archive = 'أرشفة المحفظة';
const _delete = 'حذف المحفظة';
const _onlyWallet = 'هذه محفظتك الوحيدة المستخدمة، فلا يمكن أرشفتها أو حذفها.';

Future<AppDatabase> _pump(
  WidgetTester t, {
  String location = '/wallets',
  Size size = _tall,
  double textScale = 1,
  Future<void> Function(AppDatabase)? seed = seedDemo,
}) => pumpApp(
  t,
  location: location,
  size: size,
  textScale: textScale,
  seed: seed,
);

Wallet _wallet(
  String id,
  String name, {
  int balance = 0,
  int order = 0,
  bool archived = false,
}) => Wallet(
  id: id,
  name: name,
  color: WalletColor.lime,
  openingBalance: balance,
  sortOrder: order,
  archived: archived,
);

Future<void> Function(AppDatabase) _seed(List<Wallet> wallets) => (db) async {
  await SettingsRepository(db).setCurrency(currencyByCode('IQD'));
  await db.batch(
    (batch) => batch.insertAll(db.wallets, [
      for (final wallet in wallets) wallet.toCompanion(),
    ]),
  );
};

/// The demo data and an empty wallet after the others.
Future<void> _seedWithEmpty(AppDatabase db) async {
  await seedDemo(db);
  await WalletRepository(db)
      .save(_wallet('empty', 'السفر', balance: 5000, order: 3));
}

Future<T> _read<T>(WidgetTester t, Future<T> work) async {
  late T result;
  await pumpWork(t, work.then((value) => result = value));
  return result;
}

/// The saved wallets, in the user's order.
Future<List<Wallet>> _saved(WidgetTester t, AppDatabase db) async {
  final rows = await _read(t, db.select(db.wallets).get());
  return [for (final row in rows) row.toModel()]
    ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
}

Future<Wallet> _savedOne(WidgetTester t, AppDatabase db, String id) async =>
    (await _saved(t, db)).singleWhere((w) => w.id == id);

/// An amount, alone or inside a sentence.
Finder _amount(String digits) => find.textContaining(ltrIsolate(digits));

Finder _onCard(String wallet, Finder finder) => find.descendant(
  of: find.ancestor(of: find.text(wallet), matching: find.byType(WalletCard)),
  matching: finder,
);

/// The names on the cards from top to bottom.
List<String> _names(WidgetTester t) {
  final cards = find.byType(WalletCard).evaluate().toList();
  double top(Element e) =>
      (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;
  cards.sort((a, b) => top(a).compareTo(top(b)));
  return [for (final card in cards) (card.widget as WalletCard).name];
}

WalletCard _card(WidgetTester t) => t.widget(find.byType(WalletCard));

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

Finder _button(String label) => find.widgetWithText(AppButton, label);

bool _isEnabled(WidgetTester t, String label) =>
    t.widget<AppButton>(_button(label)).onTap != null;

/// From the list to the form of a wallet, as a user gets there.
Future<void> _openEdit(WidgetTester t, String wallet) async {
  await _tapText(t, wallet);
  await _tap(t, find.byLabel('تعديل المحفظة'));
}

Future<void> _type(WidgetTester t, String label, String text) async {
  final field = find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextField),
  );
  await t.ensureVisible(field);
  await t.enterText(field, text);
  await t.pumpAndSettle();
}

/// Holds the card of [wallet], moves it by [dy] and lets go.
Future<void> _dragCard(WidgetTester t, String wallet, double dy) async {
  final gesture = await t.startGesture(t.getCenter(find.text(wallet)));
  await t.pump(const Duration(milliseconds: 700));
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(Offset(0, dy / 10));
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await t.pumpAndSettle();
}

extension on CommonFinders {
  /// Something only named for screen readers.
  Finder byLabel(String label) =>
      byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
}

void main() {
  group('the list', () {
    testWidgets('shows the total, and each wallet with its spending', (
      t,
    ) async {
      await _pump(t);
      expect(find.text('كل أموالك في مكان واحد'), findsOneWidget);
      expect(find.text('إجمالي الرصيد'), findsOneWidget);
      expect(_amount('2,378,500'), findsOneWidget);
      expect(_names(t), ['كاش', 'الراتب', 'الادخار']);
      for (final (name, balance, caption) in [
        ('كاش', '186,500', 'مصروف الشهر ${ltrIsolate('268,500')}'),
        ('الراتب', '742,000', 'مصروف الشهر ${ltrIsolate('664,000')}'),
        ('الادخار', '1,450,000', 'لا مصروف هذا الشهر'),
      ]) {
        expect(_onCard(name, _amount(balance)), findsOneWidget);
        expect(_onCard(name, find.text(caption)), findsOneWidget);
      }
      expect(find.text('المؤرشفة'), findsNothing);
    });

    testWidgets('puts a minus before a negative balance', (t) async {
      await _pump(
        t,
        seed: _seed([
          _wallet('a', 'كاش', balance: 2000),
          _wallet('b', 'بطاقة', balance: -5000, order: 1),
        ]),
      );
      expect(_onCard('بطاقة', _amount('−5,000')), findsOneWidget);
      expect(_amount('−3,000'), findsOneWidget);
    });

    testWidgets('opens a wallet, and the form of a new one', (t) async {
      await _pump(t);
      await _tapText(t, 'الراتب');
      expect(appLocation(t), '/wallets/salary');
      appRouter(t).pop();
      await t.pumpAndSettle();
      await _tap(t, find.byLabel('إضافة محفظة'));
      expect(appLocation(t), '/wallets/new');
    });

    testWidgets('transfers between two wallets', (t) async {
      await _pump(t);
      await _tapText(t, _transfer);
      expect(appLocation(t), '/txn/new?type=transfer');
    });

    testWidgets('has no transfer with a single active wallet', (t) async {
      await _pump(
        t,
        seed: _seed([
          _wallet('a', 'كاش'),
          _wallet('b', 'قديمة', order: 1, archived: true),
        ]),
      );
      expect(find.text('كاش'), findsOneWidget);
      expect(find.text(_transfer), findsNothing);
      await _tapText(t, 'كاش');
      expect(find.text('تحويل من هذه المحفظة'), findsNothing);
    });

    testWidgets('can be read again after an error', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement('ALTER TABLE transactions RENAME TO txns_gone'),
      );
      db.markTablesUpdated([db.transactions]);
      await t.pumpAndSettle();
      expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);

      await pumpWork(
        t,
        db.customStatement('ALTER TABLE txns_gone RENAME TO transactions'),
      );
      await _tapText(t, 'إعادة المحاولة');
      expect(_amount('2,378,500'), findsOneWidget);
    });
  });

  group('the order', () {
    testWidgets('changes by holding and dragging, and is saved', (t) async {
      final db = await _pump(t);
      await _dragCard(t, 'الادخار', -400);
      expect(_names(t), ['الادخار', 'كاش', 'الراتب']);
      expect(
        [for (final w in await _saved(t, db)) w.id],
        ['savings', 'cash', 'salary'],
      );
    });

    testWidgets('does not jump back while it is saved', (t) async {
      final db = await _pump(t);
      // Something else is written first, so that saving has to wait.
      final other = Completer<void>();
      final writing = db.transaction(() => other.future);
      await t.pump();
      await _dragCard(t, 'كاش', 200);
      expect(_names(t), ['الراتب', 'كاش', 'الادخار']);

      other.complete();
      await pumpWork(t, writing);
      expect(_names(t), ['الراتب', 'كاش', 'الادخار']);
      expect(
        [for (final w in await _saved(t, db)) w.id],
        ['salary', 'cash', 'savings'],
      );
    });

    for (final isStill in [false, true]) {
      testWidgets('${isStill ? 'does not grow' : 'grows'} the held card '
          '${isStill ? 'without' : 'with'} animations', (t) async {
        t.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: isStill);
        await _pump(t);
        final card = find.ancestor(
          of: find.text('كاش'),
          matching: find.byType(WalletCard),
        );
        final width = t.getRect(card).width;
        final gesture = await t.startGesture(t.getCenter(card));
        await t.pump(const Duration(milliseconds: 700));
        await gesture.moveBy(const Offset(0, 20));
        await t.pump(const Duration(milliseconds: 400));
        expect(t.getRect(card).width, isStill ? width : greaterThan(width));
        await gesture.up();
        await t.pumpAndSettle();
      });
    }

    testWidgets('leaves archived wallets in their place', (t) async {
      final db = await _pump(
        t,
        seed: _seed([
          _wallet('a', 'أولى'),
          _wallet('b', 'قديمة', order: 1, archived: true),
          _wallet('c', 'ثانية', order: 2),
        ]),
      );
      await _dragCard(t, 'ثانية', -300);
      final saved = await _saved(t, db);
      expect([for (final w in saved) w.id], ['c', 'b', 'a']);
      expect([for (final w in saved) w.sortOrder], [0, 1, 2]);
    });

    testWidgets('goes back when it cannot be saved', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement(
          'CREATE TRIGGER fail BEFORE UPDATE ON wallets '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await _dragCard(t, 'الادخار', -400);
      expect(t.takeException(), isNotNull);
      expect(_names(t), ['كاش', 'الراتب', 'الادخار']);
      expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
    });

    testWidgets('changes from a screen reader, on the card itself', (t) async {
      final semantics = t.ensureSemantics();
      final db = await _pump(t);
      SemanticsNode card(String name) =>
          t.getSemantics(_onCard(name, find.text(name)));
      List<String?> actions(String name) => [
        for (final id
            in card(name).getSemanticsData().customSemanticsActionIds ??
                const <int>[])
          CustomSemanticsAction.getAction(id)?.label,
      ];
      Future<void> run(String name, String action) async {
        final node = card(name);
        node.owner!.performAction(
          node.id,
          SemanticsAction.customAction,
          CustomSemanticsAction.getIdentifier(
            CustomSemanticsAction(label: action),
          ),
        );
        await t.pumpAndSettle();
      }

      // One thing to stop at, which opens and moves.
      final data = card('الراتب').getSemanticsData();
      expect(data.label, contains('الراتب'));
      expect(data.label, contains('742,000'));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.flagsCollection.isButton, isTrue);
      expect(
        actions('الراتب'),
        containsAll(<String>['نقل لأعلى', 'نقل لأسفل']),
      );
      expect(actions('كاش'), isNot(contains('نقل لأعلى')));
      expect(actions('الادخار'), isNot(contains('نقل لأسفل')));

      await run('الراتب', 'نقل لأعلى');
      expect(_names(t), ['الراتب', 'كاش', 'الادخار']);
      await run('الراتب', 'نقل لأسفل');
      await run('الراتب', 'نقل لأسفل');
      expect(_names(t), ['كاش', 'الادخار', 'الراتب']);
      expect(
        [for (final w in await _saved(t, db)) w.id],
        ['cash', 'savings', 'salary'],
      );
      semantics.dispose();
    });
  });

  group('archiving', () {
    testWidgets('warns about the balance, and can be undone', (t) async {
      final db = await _pump(t);
      await _openEdit(t, 'الادخار');
      await _tapText(t, _archive);
      expect(_amount('1,450,000'), findsWidgets);
      expect(
        find.text(
          'رصيدها ${ltrIsolate('1,450,000')} سيخرج من إجمالي الرصيد. '
          'يمكنك استرجاعها في أي وقت.',
        ),
        findsOneWidget,
      );
      await _tapText(t, 'أرشفة');
      expect(appLocation(t), '/wallets');
      expect(appRouter(t).canPop(), isFalse);
      expect(_amount('928,500'), findsOneWidget);
      expect(_names(t), ['كاش', 'الراتب']);
      expect((await _savedOne(t, db, 'savings')).archived, isTrue);

      await _tapText(t, 'المؤرشفة');
      expect(find.text('الادخار'), findsOneWidget);
      await _tapText(t, 'استرجاع');
      // Nothing is left in the sheet.
      expect(find.byType(BottomSheet), findsNothing);
      expect(_amount('2,378,500'), findsOneWidget);
      expect(_names(t), ['كاش', 'الراتب', 'الادخار']);
      expect(find.text('المؤرشفة'), findsNothing);
    });

    testWidgets('can be called off', (t) async {
      final db = await _pump(t);
      await _openEdit(t, 'الادخار');
      await _tapText(t, _archive);
      await _tapText(t, 'إلغاء');
      expect(appLocation(t), '/wallets/savings/edit');
      expect((await _savedOne(t, db, 'savings')).archived, isFalse);
    });

    testWidgets('warns about a negative balance', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          await (db.update(db.wallets)..where((w) => w.id.equals('cash')))
              .write(const WalletsCompanion(openingBalance: Value(0)));
        },
      );
      await _openEdit(t, 'كاش');
      await _tapText(t, _archive);
      expect(
        find.textContaining('رصيدها ${ltrIsolate('−18,500')} سيخرج'),
        findsOneWidget,
      );
    });

    testWidgets('does not ask when the balance is 0', (t) async {
      final db = await _pump(
        t,
        seed: (db) async {
          await seedDemo(db);
          await (db.update(db.wallets)..where((w) => w.id.equals('cash')))
              .write(const WalletsCompanion(openingBalance: Value(18500)));
        },
      );
      await _openEdit(t, 'كاش');
      await _tapText(t, _archive);
      expect(appLocation(t), '/wallets');
      expect((await _savedOne(t, db, 'cash')).archived, isTrue);
    });

    testWidgets('that fails keeps the page open', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement(
          'CREATE TRIGGER fail BEFORE UPDATE ON wallets '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await _openEdit(t, 'الادخار');
      await _tapText(t, _archive);
      await _tapText(t, 'أرشفة');
      expect(t.takeException(), isNotNull);
      expect(appLocation(t), '/wallets/savings/edit');
      expect(find.text('تعذّرت الأرشفة. حاول مرة أخرى.'), findsOneWidget);
      expect(_isEnabled(t, _archive), isTrue);
    });

    testWidgets('keeps the sheet open while wallets are left in it', (t) async {
      await _pump(
        t,
        seed: _seed([
          _wallet('a', 'كاش'),
          _wallet('b', 'قديمة', order: 1, archived: true),
          _wallet('c', 'أقدم', order: 2, archived: true),
        ]),
      );
      await _tapText(t, 'المؤرشفة');
      await _tap(t, find.text('استرجاع').first);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('استرجاع'), findsOneWidget);
      expect(find.text('أقدم'), findsOneWidget);
    });
  });

  group('the last active wallet', () {
    testWidgets('with transactions cannot be archived', (t) async {
      await _pump(
        t,
        seed: (db) async {
          await _seed([
            _wallet('a', 'كاش'),
            _wallet('b', 'قديمة', order: 1, archived: true),
          ])(db);
          await db
              .into(db.transactions)
              .insert(
                txn(
                  't',
                  wallet: 'a',
                  category: (await categoryIds(db))['dining'],
                ).toCompanion(),
              );
        },
      );
      await _openEdit(t, 'كاش');
      expect(_isEnabled(t, _archive), isFalse);
      expect(find.text(_delete), findsNothing);
      expect(find.text(_onlyWallet), findsOneWidget);
    });

    testWidgets('without transactions cannot be deleted', (t) async {
      await _pump(t, seed: _seed([_wallet('a', 'كاش')]));
      await _openEdit(t, 'كاش');
      expect(_isEnabled(t, _delete), isFalse);
      expect(find.text(_archive), findsNothing);
      expect(find.text(_onlyWallet), findsOneWidget);
    });
  });

  group('deleting', () {
    testWidgets('takes the place of archiving without transactions', (t) async {
      final db = await _pump(t, seed: _seedWithEmpty);
      await _openEdit(t, 'السفر');
      expect(find.text(_archive), findsNothing);
      expect(find.text(_onlyWallet), findsNothing);
      await _tapText(t, _delete);
      expect(find.text('حذف «السفر»؟'), findsOneWidget);
      await _tapText(t, 'إلغاء');
      expect(await _saved(t, db), hasLength(4));

      await _tapText(t, _delete);
      await _tapText(t, 'حذف');
      expect(appLocation(t), '/wallets');
      expect(_names(t), ['كاش', 'الراتب', 'الادخار']);
      expect(await _saved(t, db), hasLength(3));
    });

    testWidgets('is not offered after only receiving a transfer', (t) async {
      await _pump(t);
      await _openEdit(t, 'الادخار');
      expect(find.text(_delete), findsNothing);
      expect(find.text(_archive), findsOneWidget);
    });
  });

  group('details', () {
    testWidgets('show the balance and what came in and out', (t) async {
      await _pump(t, location: '/wallets/salary');
      expect(_card(t).name, 'الرصيد الحالي');
      expect(find.text('الراتب'), findsWidgets);
      expect(_amount('742,000'), findsOneWidget);
      expect(_amount('664,000'), findsOneWidget);
      expect(find.text('دخل إليها هذا الشهر'), findsOneWidget);
      expect(_amount('1,850,000'), findsOneWidget);
      expect(find.text('خرج منها هذا الشهر'), findsOneWidget);
      expect(_amount('1,114,000'), findsOneWidget);
    });

    testWidgets('list only its transactions, by day', (t) async {
      await _pump(t, location: '/wallets/salary', size: const Size(390, 4000));
      expect(find.text('الأربعاء 23 ديسمبر'), findsOneWidget);
      expect(find.text('إيجار الشقة'), findsOneWidget);
      // Paid in cash.
      expect(find.text('قهوة الصباح'), findsNothing);
      final rows = t.widgetList<TxnRow>(find.byType(TxnRow));
      expect(
        rows.every(
          (row) =>
              row.txn.walletId == 'salary' || row.txn.toWalletId == 'salary',
        ),
        isTrue,
      );
    });

    testWidgets('name the other side of a transfer', (t) async {
      await _pump(t, location: '/wallets/salary', size: const Size(390, 4000));
      expect(find.text('إلى كاش'), findsOneWidget);
      expect(find.text('إلى الادخار'), findsOneWidget);

      await _pump(t, location: '/wallets/savings');
      expect(find.text('من الراتب'), findsOneWidget);
    });

    testWidgets('keep the direction of a transfer with a note', (t) async {
      await _pump(
        t,
        location: '/wallets/savings',
        seed: (db) async {
          await seedDemo(db);
          await db
              .into(db.transactions)
              .insert(
                txn(
                  't',
                  type: TxnType.transfer,
                  wallet: 'cash',
                  toWallet: 'savings',
                  note: 'Trip',
                ).toCompanion(),
              );
        },
      );
      expect(find.text('\u2068من كاش\u2069، \u2068Trip\u2069'), findsOneWidget);
    });

    testWidgets('open a transaction', (t) async {
      await _pump(t, location: '/wallets/savings');
      await _tapText(t, 'من الراتب');
      expect(appLocation(t), startsWith('/txn/demo-'));
    });

    testWidgets('transfer from this wallet', (t) async {
      await _pump(t);
      await _tapText(t, 'الراتب');
      await _tapText(t, 'تحويل من هذه المحفظة');
      expect(appLocation(t), '/txn/new?type=transfer&wallet=salary');
      final from = find.ancestor(
        of: find.text('من محفظة'),
        matching: find.byType(Column),
      );
      expect(
        find.descendant(of: from.first, matching: find.text('الراتب')),
        findsOneWidget,
      );
    });

    testWidgets('without transactions say so', (t) async {
      await _pump(t, location: '/wallets/empty', seed: _seedWithEmpty);
      expect(find.text('لا توجد حركات في هذه المحفظة'), findsOneWidget);
      expect(find.text('لا مصروف هذا الشهر'), findsOneWidget);
    });

    for (final path in ['/wallets/gone', '/wallets/gone/edit']) {
      testWidgets('$path of no wallet says so', (t) async {
        await _pump(t, location: path);
        expect(find.text('لم نجد هذه المحفظة'), findsOneWidget);
      });
    }
  });

  group('the form', () {
    testWidgets('adds a wallet after the others, then goes back', (t) async {
      final db = await _pump(t);
      await _tap(t, find.byLabel('إضافة محفظة'));
      expect(_isEnabled(t, 'حفظ'), isFalse);
      await _type(t, 'اسم المحفظة', '  السفر ');
      expect(_card(t).name.trim(), 'السفر');
      await _type(t, 'كم فيها الآن؟', '25000');
      expect(_card(t).balance, 25000);
      await _tap(t, find.byLabel('مرجاني'));
      expect(_card(t).color, WalletColor.coral);
      await _tapText(t, 'حفظ');

      expect(appLocation(t), '/wallets');
      final added = (await _saved(t, db)).last;
      expect(added.name, 'السفر');
      expect(added.color, WalletColor.coral);
      expect(added.openingBalance, 25000);
      expect(added.sortOrder, 3);
      expect(added.archived, isFalse);
    });

    testWidgets('keeps a negative first balance', (t) async {
      final db = await _pump(t, location: '/wallets/new');
      await _type(t, 'اسم المحفظة', 'بطاقة');
      await _type(t, 'كم فيها الآن؟', '-75000');
      expect(_amount('−75,000'), findsWidgets);
      await _tapText(t, 'حفظ');
      expect((await _saved(t, db)).last.openingBalance, -75000);
    });

    testWidgets('returns to a transfer that needed a second wallet', (t) async {
      await _pump(
        t,
        location: '/txn/new?type=transfer',
        seed: _seed([_wallet('a', 'كاش')]),
      );
      await _tapText(t, 'أضف محفظة ثانية');
      await _type(t, 'اسم المحفظة', 'البنك');
      await _tapText(t, 'حفظ');
      expect(appLocation(t), '/txn/new?type=transfer');
      expect(find.text('البنك'), findsOneWidget);
      // No message covers the pad or the button.
      expect(find.text('0').hitTestable(), findsOneWidget);
      expect(find.text('حفظ التحويل').hitTestable(), findsOneWidget);
    });

    testWidgets('previews the current balance while editing', (t) async {
      final db = await _pump(t);
      await _openEdit(t, 'الراتب');
      expect(_card(t).name, 'الراتب');
      expect(_card(t).balance, 742000);
      expect(_card(t).caption, 'الرصيد الحالي');
      expect(find.text('6,000'), findsOneWidget);
      expect(find.text('رصيدها قبل أول حركة سجلتها'), findsOneWidget);

      await _type(t, 'الرصيد الافتتاحي', '10000');
      expect(_card(t).balance, 746000);
      await _type(t, 'الاسم', 'راتبي');
      expect(_card(t).name, 'راتبي');
      await _tapText(t, 'حفظ');

      expect(appLocation(t), '/wallets/salary');
      // In the title, and in the rows without a note.
      expect(find.text('راتبي').first.hitTestable(), findsOneWidget);
      expect(_amount('746,000'), findsOneWidget);
      final saved = await _savedOne(t, db, 'salary');
      expect(saved.name, 'راتبي');
      expect(saved.openingBalance, 10000);
      expect(saved.color, WalletColor.sky);
      expect(saved.sortOrder, 1);
    });

    testWidgets('needs a name and a readable balance', (t) async {
      await _pump(t, location: '/wallets/salary/edit');
      expect(_isEnabled(t, 'حفظ'), isTrue);
      await _type(t, 'الاسم', '   ');
      expect(_isEnabled(t, 'حفظ'), isFalse);
      await _type(t, 'الاسم', 'الراتب');
      await _type(t, 'الرصيد الافتتاحي', '1,5');
      expect(_isEnabled(t, 'حفظ'), isFalse);
      // The card keeps the last balance that could be read.
      expect(_card(t).balance, 742000);
    });

    testWidgets('asks before losing changes, and only then', (t) async {
      await _pump(t);
      await _openEdit(t, 'الراتب');
      await _type(t, 'الاسم', 'راتبي');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('تجاهل التعديلات؟'), findsOneWidget);
      await _tapText(t, 'متابعة التعديل');
      expect(appLocation(t), '/wallets/salary/edit');

      await _type(t, 'الاسم', 'الراتب');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(appLocation(t), '/wallets/salary');
    });

    testWidgets('saves once when tapped twice', (t) async {
      final db = await _pump(t);
      await _tap(t, find.byLabel('إضافة محفظة'));
      await _type(t, 'اسم المحفظة', 'السفر');
      await t.tap(find.text('حفظ'));
      await t.tap(find.text('حفظ'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(await _saved(t, db), hasLength(4));
      expect(appLocation(t), '/wallets');
    });

    testWidgets('that fails to save keeps the page as it was', (t) async {
      final db = await _pump(
        t,
        location: '/wallets/new',
        seed: (db) async {
          await seedDemo(db);
          await db.customStatement(
            'CREATE TRIGGER fail BEFORE INSERT ON wallets '
            "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
          );
        },
      );
      await _type(t, 'اسم المحفظة', 'السفر');
      await _tapText(t, 'حفظ');
      expect(t.takeException(), isNotNull);
      expect(appLocation(t), '/wallets/new');
      expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
      await pumpWork(t, db.customStatement('DROP TRIGGER fail'));
      await _tapText(t, 'حفظ');
      expect(await _saved(t, db), hasLength(4));
    });
  });

  group('on a small phone with the largest text', () {
    const small = Size(360, 640);

    testWidgets('the archived wallets can be used', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(
        t,
        size: small,
        textScale: 2,
        seed: _seed([
          _wallet('a', 'كاش'),
          _wallet(
            'b',
            'محفظة قديمة باسم طويل جدًا',
            balance: -999999999999,
            order: 1,
            archived: true,
          ),
        ]),
      );
      await t.scrollUntilVisible(find.text('المؤرشفة'), 200);
      await _tapText(t, 'المؤرشفة');
      await expectUsableToTheEnd(t);
      semantics.dispose();
    });

    testWidgets('the warning can be answered', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(
        t,
        location: '/wallets/savings/edit',
        size: small,
        textScale: 2,
      );
      await _tapText(t, _archive);
      await expectUsable(t);
      semantics.dispose();
    });

    testWidgets('the last wallet explains itself', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(
        t,
        location: '/wallets/a/edit',
        size: small,
        textScale: 2,
        seed: _seed([_wallet('a', 'كاش')]),
      );
      await expectUsableToTheEnd(t);
      semantics.dispose();
    });

    testWidgets('the keyboard leaves room for the field', (t) async {
      await _pump(
        t,
        location: '/wallets/a/edit',
        size: small,
        textScale: 2,
        seed: _seed([_wallet('a', 'كاش')]),
      );
      final field = find.byType(TextField).last;
      await t.scrollUntilVisible(
        field,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await _tap(t, field);
      t.view.viewInsets = const FakeViewPadding(bottom: 330);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(EditableText).hitTestable(), findsWidgets);
      // Only saving stays above the keyboard.
      expect(find.text('حفظ').hitTestable(), findsOneWidget);
      expect(find.text(_delete), findsNothing);
    });
  });

  screenMatrix('wallets', location: '/wallets', height: 928, seed: seedDemo);
  screenMatrix(
    'wallet_details',
    location: '/wallets/salary',
    height: 886,
    seed: seedDemo,
  );
  screenMatrix(
    'wallet_empty',
    location: '/wallets/empty',
    height: 886,
    seed: _seedWithEmpty,
  );
  screenMatrix('wallet_edit', location: '/wallets/salary/edit', seed: seedDemo);
}
