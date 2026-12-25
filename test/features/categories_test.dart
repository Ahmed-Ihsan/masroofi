import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/theme/tokens.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/db/mappers.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/category_disk.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';
import '../support/usable.dart';

/// The whole page of the mockup.
const _tall = Size(390, 1010);

const _expenses = [
  'بقالة',
  'مطاعم وقهوة',
  'مواصلات',
  'سكن',
  'فواتير واتصالات',
  'صحة',
  'تسوق',
  'تعليم',
  'ترفيه',
  'عائلة وهدايا',
  'اشتراكات',
  'أخرى',
];
const _income = ['راتب', 'عمل حر', 'هدية', 'استرداد', 'أخرى'];

const _archived = 'المؤرشفة';
const _restore = 'استرجاع';

Future<AppDatabase> _pump(
  WidgetTester t, {
  Size size = _tall,
  double textScale = 1,
  Future<void> Function(AppDatabase) seed = seedDemo,
}) => pumpApp(
  t,
  location: '/categories',
  size: size,
  textScale: textScale,
  seed: seed,
);

/// The demo with some built-in categories archived.
Future<void> Function(AppDatabase) _seedArchived(List<String> keys) =>
    (db) async {
      await seedDemo(db);
      final ids = await categoryIds(db);
      for (final key in keys) {
        await CategoryRepository(db).setArchived(ids[key]!, true);
      }
    };

/// As in the mockup: all built-in ones, and an archived one of the user.
Future<void> _seedMockup(AppDatabase db) async {
  await seedDemo(db);
  await CategoryRepository(db).save(
    const TxnCategory(
      id: 'pets',
      name: 'قطتي',
      type: CategoryType.expense,
      icon: 'gift',
      color: CategoryColor.blue,
      sortOrder: 12,
      archived: true,
    ),
  );
}

/// The saved categories of [type], in the user's order.
Future<List<TxnCategory>> _saved(
  WidgetTester t,
  AppDatabase db, [
  CategoryType type = CategoryType.expense,
]) async {
  late List<TxnCategory> all;
  await pumpWork(
    t,
    db
        .select(db.categories)
        .map((row) => row.toModel())
        .get()
        .then((rows) => all = rows),
  );
  return [
    for (final c in all)
      if (c.type == type) c,
  ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
}

/// The names in the list, which is the only thing that can be reordered.
final _listed = find.descendant(
  of: find.byType(SliverReorderableList),
  matching: find.byType(Text),
);

Finder _row(String name) => find.descendant(
  of: find.byType(SliverReorderableList),
  matching: find.text(name),
);

/// From top to bottom.
List<String> _names(WidgetTester t) {
  double top(Element e) =>
      (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;
  final names = _listed.evaluate().toList()
    ..sort((a, b) => top(a).compareTo(top(b)));
  return [for (final name in names) (name.widget as Text).data!];
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

Future<void> _openNew(WidgetTester t) => _tap(
  t,
  find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == 'فئة جديدة',
  ),
);

Future<void> _type(WidgetTester t, String name) async {
  await t.enterText(find.byType(TextField), name);
  await t.pumpAndSettle();
}

/// The place of the handle of [name], [dx] from its middle.
Offset _handle(WidgetTester t, String name, [double dx = 0]) =>
    // 8 to the edge of the card, and half of the 48 of the handle.
    Offset(20 + 8 + 24 + dx, t.getCenter(_row(name)).dy);

/// Moves [name] by [rows] with its handle.
Future<void> _drag(
  WidgetTester t,
  String name,
  int rows, {
  double dx = 0,
}) async {
  final gesture = await t.startGesture(_handle(t, name, dx));
  await t.pump(const Duration(milliseconds: 50));
  // Half a row more, to pass the middle of the last one.
  final dy = rows * 61 + rows.sign * 20;
  for (var i = 0; i < 10; i++) {
    await gesture.moveBy(Offset(0, dy / 10));
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await t.pumpAndSettle();
}

void main() {
  group('the list', () {
    testWidgets('has the expense categories, then those of income', (t) async {
      await _pump(t);
      expect(_names(t), _expenses);
      expect(find.text(_archived), findsNothing);
      await _tapText(t, 'دخل');
      expect(_names(t), _income);
      await _tapText(t, 'مصروف');
      expect(_names(t), _expenses);
    });

    testWidgets('can be read again after an error', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement('ALTER TABLE categories RENAME TO gone'),
      );
      db.markTablesUpdated([db.categories]);
      await t.pumpAndSettle();
      expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);
      await pumpWork(
        t,
        db.customStatement('ALTER TABLE gone RENAME TO categories'),
      );
      await _tapText(t, 'إعادة المحاولة');
      expect(_names(t), _expenses);
    });
  });

  group('a new category', () {
    testWidgets('is last in the list, and offered for a transaction', (
      t,
    ) async {
      await _pump(t);
      await _openNew(t);
      await _type(t, 'قهوة');
      await _tapText(t, 'حفظ الفئة');
      expect(_names(t), [..._expenses, 'قهوة']);

      appRouter(t).push<void>('/txn/new').ignore();
      await t.pumpAndSettle();
      await _tapText(t, 'الكل');
      expect(find.text('قهوة'), findsOneWidget);
    });

    testWidgets('has the type that is shown', (t) async {
      final db = await _pump(t);
      await _tapText(t, 'دخل');
      await _openNew(t);
      await _type(t, 'إيجار');
      await _tapText(t, 'حفظ الفئة');
      expect(_names(t), [..._income, 'إيجار']);
      expect((await _saved(t, db, CategoryType.income)).last.name, 'إيجار');
    });

    testWidgets('needs more than spaces for a name', (t) async {
      await _pump(t);
      await _openNew(t);
      for (final name in ['', '   ']) {
        await _type(t, name);
        final save = find.widgetWithText(AppButton, 'حفظ الفئة');
        expect(t.widget<AppButton>(save).onTap, isNull);
      }
    });
  });

  testWidgets('a changed name stays in another language, others do not', (
    t,
  ) async {
    final db = await _pump(t);
    await _tap(t, _row('بقالة'));
    await _type(t, 'السوق');
    await _tapText(t, 'حفظ الفئة');
    expect(_names(t).take(2), ['السوق', 'مطاعم وقهوة']);

    await pumpWork(
      t,
      SettingsRepository(db).update((s) => s.copyWith(language: () => 'en')),
    );
    expect(find.text('Categories'), findsOneWidget);
    expect(_names(t).take(3), ['السوق', 'Dining & Coffee', 'Transport']);
  });

  group('archiving', () {
    testWidgets('moves it to the archived ones, and back', (t) async {
      await _pump(t);
      await _tap(t, _row('صحة'));
      await _tapText(t, 'أرشفة الفئة');
      expect(_names(t), [..._expenses]..remove('صحة'));

      // Not among the choices of a transaction.
      appRouter(t).push<void>('/txn/new').ignore();
      await t.pumpAndSettle();
      await _tapText(t, 'الكل');
      expect(find.text('تعليم'), findsWidgets);
      expect(find.text('صحة'), findsNothing);
      await _tap(t, find.bySemanticsLabel('إغلاق').last);
      appRouter(t).pop();
      await t.pumpAndSettle();

      await _tapText(t, _archived);
      expect(find.text('صحة'), findsOneWidget);
      await _tapText(t, _restore);
      // The sheet closes with the last one, which is in its old place.
      expect(find.text(_restore), findsNothing);
      expect(find.text(_archived), findsNothing);
      expect(_names(t), _expenses);
    });

    testWidgets('keeps its transactions with its name', (t) async {
      await pumpApp(
        t,
        location: '/activity',
        size: const Size(390, 6000),
        seed: _seedArchived(['health']),
      );
      expect(find.textContaining('صحة'), findsWidgets);
    });

    testWidgets('lists the archived ones of the type that is shown', (t) async {
      await _pump(t, seed: _seedArchived(['health', 'fun', 'refund']));
      await _tapText(t, _archived);
      expect(find.text(_restore), findsNWidgets(2));
      expect(find.text('صحة'), findsOneWidget);
      expect(find.text('ترفيه'), findsOneWidget);
      expect(find.text('استرداد'), findsNothing);

      await t.tap(find.text(_restore).first);
      await t.pumpAndSettle();
      expect(find.text(_restore), findsOneWidget);
      await _tap(t, find.bySemanticsLabel('إغلاق'));

      await _tapText(t, 'دخل');
      await _tapText(t, _archived);
      expect(find.text('استرداد'), findsOneWidget);
      expect(find.text('ترفيه'), findsNothing);
    });

    testWidgets('says when restoring fails', (t) async {
      final db = await _pump(t, seed: _seedArchived(['health']));
      await pumpWork(
        t,
        db.customStatement(
          'CREATE TRIGGER fail BEFORE UPDATE ON categories '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await _tapText(t, _archived);
      await _tapText(t, _restore);
      expect(t.takeException(), isNotNull);
      expect(find.text('تعذّر الاسترجاع. حاول مرة أخرى.'), findsOneWidget);
      expect(find.text(_restore), findsOneWidget);
    });

    testWidgets('is not possible for the last one of a type', (t) async {
      await _pump(
        t,
        seed: _seedArchived(['freelance', 'giftIncome', 'refund', 'salary']),
      );
      await _tapText(t, 'دخل');
      expect(_names(t), ['أخرى']);
      await _tap(t, _row('أخرى'));
      final button = find.widgetWithText(AppButton, 'أرشفة الفئة');
      expect(t.widget<AppButton>(button).onTap, isNull);
    });
  });

  group('the order', () {
    testWidgets('changes with the handle, and is saved', (t) async {
      final db = await _pump(t);
      await _drag(t, 'مواصلات', -2);
      final expected = ['مواصلات', 'بقالة', 'مطاعم وقهوة'];
      expect(_names(t).take(3), expected);
      expect(
        [for (final c in (await _saved(t, db)).take(3)) c.nameKey],
        ['transport', 'groceries', 'dining'],
      );
      expect(
        [for (final c in await _saved(t, db, CategoryType.income)) c.nameKey],
        ['salary', 'freelance', 'giftIncome', 'refund', 'otherIncome'],
      );
    });

    testWidgets('changes from the edges of the handle too', (t) async {
      await _pump(t);
      await _drag(t, 'بقالة', 1, dx: -22);
      expect(_names(t).take(2), ['مطاعم وقهوة', 'بقالة']);
      await _drag(t, 'بقالة', -1, dx: 22);
      expect(_names(t).take(2), ['بقالة', 'مطاعم وقهوة']);
    });

    testWidgets('covers the others with the held row, edge to edge', (t) async {
      await _pump(t);
      final gesture = await t.startGesture(_handle(t, 'سكن'));
      await t.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, -30));
      await t.pumpAndSettle();
      final behind = find.ancestor(
        of: find.text('سكن'),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              (w.decoration as BoxDecoration).color == AppTokens.dark.s2,
        ),
      );
      expect(behind, findsOneWidget);
      expect(t.getRect(behind).left, 20);
      expect(t.getRect(behind).right, 370);
      await gesture.up();
      await t.pumpAndSettle();
    });

    testWidgets('does not jump back while it is saved', (t) async {
      final db = await _pump(t);
      // Something else is written first, so that saving has to wait.
      final other = Completer<void>();
      final writing = db.transaction(() => other.future);
      await t.pump();
      await _drag(t, 'بقالة', 1);
      expect(_names(t).take(2), ['مطاعم وقهوة', 'بقالة']);
      // The other type has nothing to do with it.
      await _tapText(t, 'دخل');
      expect(_names(t), _income);
      other.complete();
      await pumpWork(t, writing);
      await _tapText(t, 'مصروف');
      expect(_names(t).take(2), ['مطاعم وقهوة', 'بقالة']);
    });

    testWidgets('leaves archived categories in their place', (t) async {
      final db = await _pump(t, seed: _seedArchived(['dining']));
      await _drag(t, 'مواصلات', -1);
      final saved = await _saved(t, db);
      expect(
        [for (final c in saved.take(3)) c.nameKey],
        ['transport', 'dining', 'groceries'],
      );
      expect(
        [for (final c in saved) c.sortOrder],
        [for (var i = 0; i < 12; i++) i],
      );
    });

    testWidgets('goes back when it cannot be saved', (t) async {
      final db = await _pump(t);
      await pumpWork(
        t,
        db.customStatement(
          'CREATE TRIGGER fail BEFORE UPDATE ON categories '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await _drag(t, 'بقالة', 2);
      expect(t.takeException(), isNotNull);
      expect(_names(t), _expenses);
      expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
    });

    testWidgets('changes from a screen reader, on the row itself', (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t);
      SemanticsNode row(String name) => t.getSemantics(_row(name));
      List<String?> actions(String name) => [
        for (final id
            in row(name).getSemanticsData().customSemanticsActionIds ??
                const <int>[])
          CustomSemanticsAction.getAction(id)?.label,
      ];

      // One thing to stop at, which opens and moves.
      final data = row('سكن').getSemanticsData();
      expect(data.label, 'سكن');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.flagsCollection.isButton, isTrue);
      expect(actions('سكن'), containsAll(<String>['نقل لأعلى', 'نقل لأسفل']));
      expect(actions('بقالة'), isNot(contains('نقل لأعلى')));

      final node = row('سكن');
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'نقل لأعلى'),
        ),
      );
      await t.pumpAndSettle();
      expect(_names(t).take(4), ['بقالة', 'مطاعم وقهوة', 'سكن', 'مواصلات']);
      semantics.dispose();
    });
  });

  testWidgets('the archived ones can be used on a small phone, text ×2', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await _pump(
      t,
      size: const Size(360, 640),
      textScale: 2,
      seed: _seedArchived(['bills', 'family']),
    );
    await t.scrollUntilVisible(find.text(_archived), 200);
    await _tapText(t, _archived);
    expect(find.byType(CategoryDisk).hitTestable(), findsWidgets);
    await expectUsableToTheEnd(t);
    semantics.dispose();
  });

  screenMatrix(
    'categories',
    location: '/categories',
    height: 1010,
    seed: _seedMockup,
  );
  screenMatrix(
    'categories_income',
    location: '/categories',
    height: 1010,
    seed: _seedMockup,
    act: (t) => _tap(
      t,
      find.text('دخل').evaluate().isEmpty
          ? find.text('Income')
          : find.text('دخل'),
    ),
  );
  screenMatrix(
    'category_new',
    location: '/categories',
    seed: _seedMockup,
    act: (t) async {
      await _tap(
        t,
        find.byWidgetPredicate(
          (w) =>
              w is Semantics &&
              const {'فئة جديدة', 'New category'}.contains(w.properties.label),
        ),
      );
      await _type(t, 'قهوة');
    },
  );
  screenMatrix(
    'category_edit',
    location: '/categories',
    seed: _seedMockup,
    act: (t) => _tap(t, _listed.first),
  );
}
