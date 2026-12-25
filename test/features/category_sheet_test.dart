import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/data/category_repository.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/db/mappers.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/features/categories/category_sheet.dart';
import 'package:msrofy/ui/app_button.dart';

import '../support/pump_app.dart';
import '../support/pump_widget.dart';
import '../support/usable.dart';

/// Not from the repository: a stream does not end in the clock of a test.
Future<List<TxnCategory>> _all(AppDatabase db) =>
    db.select(db.categories).map((row) => row.toModel()).get();

void main() {
  late AppDatabase db;
  TxnCategory? result;
  late bool isClosed;

  /// Opens the sheet for a new category, or to edit [editKey].
  Future<void> open(
    WidgetTester t, {
    CategoryType type = CategoryType.expense,
    String? editKey,
    double textScale = 1,
    Future<void> Function(AppDatabase)? seed,
  }) async {
    result = null;
    isClosed = false;
    TxnCategory? edit;
    late BuildContext page;
    db = await pumpUi(
      t,
      Builder(
        builder: (context) {
          page = context;
          return const SizedBox.expand();
        },
      ),
      textScale: textScale,
      seed: (db) async {
        await seed?.call(db);
        if (editKey == null) return;
        edit = (await _all(db)).singleWhere((c) => c.nameKey == editKey);
      },
    );
    showCategorySheet(page, type: type, edit: edit).then((saved) {
      result = saved;
      isClosed = true;
    }).ignore();
    await t.pumpAndSettle();
  }

  Future<List<TxnCategory>> saved(WidgetTester t) async {
    late List<TxnCategory> all;
    await pumpWork(t, _all(db).then((list) => all = list));
    return all;
  }

  Future<void> tapSave(WidgetTester t) async {
    await t.ensureVisible(find.text('حفظ الفئة'));
    await t.tap(find.text('حفظ الفئة'));
    await t.pumpAndSettle();
  }

  bool canSave(WidgetTester t) =>
      t.widget<AppButton>(find.widgetWithText(AppButton, 'حفظ الفئة')).onTap !=
      null;

  testWidgets('adds a category after the others of its type', (t) async {
    await open(t);
    await t.enterText(find.byType(TextField), '  قهوة ');
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('هاتف'));
    await t.tap(find.bySemanticsLabel('أزرق'));
    await tapSave(t);

    expect(isClosed, isTrue);
    final added = (await saved(t)).singleWhere((c) => c.name != null);
    expect(added, result);
    expect(added.name, 'قهوة');
    expect(added.type, CategoryType.expense);
    expect(added.icon, 'phone');
    expect(added.color, CategoryColor.blue);
    // The 12 built-in ones are 0 to 11.
    expect(added.sortOrder, 12);
  });

  testWidgets('orders income on its own', (t) async {
    await open(t, type: CategoryType.income);
    await t.enterText(find.byType(TextField), 'إيجار');
    await t.pumpAndSettle();
    await tapSave(t);
    expect(result!.type, CategoryType.income);
    expect(result!.sortOrder, 5);
  });

  testWidgets('needs a name', (t) async {
    await open(t);
    expect(canSave(t), isFalse);
    await t.enterText(find.byType(TextField), '   ');
    await t.pumpAndSettle();
    expect(canSave(t), isFalse);
    await t.enterText(find.byType(TextField), 'قهوة');
    await t.pumpAndSettle();
    expect(canSave(t), isTrue);
  });

  testWidgets('saves once when tapped twice', (t) async {
    await open(t);
    await t.enterText(find.byType(TextField), 'قهوة');
    await t.pumpAndSettle();
    await t.tap(find.text('حفظ الفئة'));
    await t.tap(find.text('حفظ الفئة'));
    await t.pumpAndSettle();
    expect((await saved(t)).where((c) => c.name != null), hasLength(1));
  });

  testWidgets('closing it adds nothing', (t) async {
    await open(t);
    await t.enterText(find.byType(TextField), 'قهوة');
    await t.tap(find.bySemanticsLabel('إغلاق'));
    await t.pumpAndSettle();
    expect(isClosed, isTrue);
    expect(result, isNull);
    expect((await saved(t)).where((c) => c.name != null), isEmpty);
  });

  testWidgets('stays open with a message when saving fails', (t) async {
    await open(
      t,
      seed: (db) => db.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON categories '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      ),
    );
    await t.enterText(find.byType(TextField), 'قهوة');
    await t.pumpAndSettle();
    await tapSave(t);
    expect(t.takeException(), isNotNull);
    expect(isClosed, isFalse);
    expect(find.text('تعذّر الحفظ. حاول مرة أخرى.'), findsOneWidget);
    expect(canSave(t), isTrue);
  });

  group('editing', () {
    testWidgets('keeps the translated name when only the colour changes', (
      t,
    ) async {
      await open(t, editKey: 'groceries');
      expect(find.text('تعديل الفئة'), findsOneWidget);
      expect(find.text('بقالة'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('بنفسجي'));
      await tapSave(t);
      final row = (await saved(t)).singleWhere((c) => c.id == result!.id);
      expect(row.nameKey, 'groceries');
      expect(row.name, isNull);
      expect(row.color, CategoryColor.violet);
      expect(row.icon, 'cart');
      expect(row.sortOrder, 0);
    });

    testWidgets('a new name takes the place of the translation', (t) async {
      await open(t, editKey: 'groceries');
      await t.enterText(find.byType(TextField), 'السوق');
      await t.pumpAndSettle();
      await tapSave(t);
      final row = (await saved(t)).singleWhere((c) => c.id == result!.id);
      expect(row.nameKey, isNull);
      expect(row.name, 'السوق');
    });

    testWidgets('keeps an icon and a colour that are not offered', (t) async {
      await open(t, editKey: 'other');
      await t.enterText(find.byType(TextField), 'متفرقات');
      await t.pumpAndSettle();
      await tapSave(t);
      expect(result!.icon, 'dots');
      expect(result!.color, CategoryColor.gray);
    });
  });

  group('archiving', () {
    const archive = 'أرشفة الفئة';
    const onlyOne =
        'هذه فئتك الوحيدة المستخدمة من هذا النوع، فلا يمكن أرشفتها.';

    bool canArchive(WidgetTester t) =>
        t.widget<AppButton>(find.widgetWithText(AppButton, archive)).onTap !=
        null;

    Future<void> tapArchive(WidgetTester t) async {
      await t.ensureVisible(find.text(archive));
      await t.tap(find.text(archive));
      await t.pumpAndSettle();
    }

    /// Leaves [key] as the only active one of its type.
    Future<void> Function(AppDatabase) seedOnly(String key) => (db) async {
      final all = await _all(db);
      final type = all.singleWhere((c) => c.nameKey == key).type;
      for (final c in all) {
        if (c.type == type && c.nameKey != key) {
          await CategoryRepository(db).setArchived(c.id, true);
        }
      }
    };

    testWidgets('closes the sheet, and drops what was not saved', (t) async {
      await open(t, editKey: 'groceries');
      await t.enterText(find.byType(TextField), 'السوق');
      await t.pumpAndSettle();
      await tapArchive(t);
      expect(isClosed, isTrue);
      expect(result, isNull);
      expect(find.text('تمت أرشفة الفئة'), findsOneWidget);
      final row = (await saved(t)).singleWhere((c) => c.nameKey == 'groceries');
      expect(row.archived, isTrue);
      expect(row.name, isNull);
    });

    testWidgets('is not offered for a new category', (t) async {
      await open(t);
      expect(find.text(archive), findsNothing);
    });

    testWidgets('is not possible for the last one of its type', (t) async {
      await open(t, editKey: 'salary', seed: seedOnly('salary'));
      expect(canArchive(t), isFalse);
      expect(find.text(onlyOne), findsOneWidget);
      // It can still be changed.
      expect(canSave(t), isTrue);
    });

    testWidgets('depends on its own type only', (t) async {
      await open(t, editKey: 'groceries', seed: seedOnly('salary'));
      expect(canArchive(t), isTrue);
      expect(find.text(onlyOne), findsNothing);
    });

    testWidgets('stays open with a message when it fails', (t) async {
      await open(
        t,
        editKey: 'groceries',
        seed: (db) => db.customStatement(
          'CREATE TRIGGER fail BEFORE UPDATE ON categories '
          "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
        ),
      );
      await tapArchive(t);
      expect(t.takeException(), isNotNull);
      expect(isClosed, isFalse);
      expect(find.text('تعذّرت الأرشفة. حاول مرة أخرى.'), findsOneWidget);
      expect(canArchive(t), isTrue);
    });

    testWidgets('explains itself on a small phone with the largest text', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      addTearDown(t.view.reset);
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 640);
      await open(t, textScale: 2, editKey: 'salary', seed: seedOnly('salary'));
      await expectUsableToTheEnd(t);
      semantics.dispose();
    });
  });

  testWidgets('can be used on a small phone with the largest text', (t) async {
    final semantics = t.ensureSemantics();
    addTearDown(t.view.reset);
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    await open(t, textScale: 2, editKey: 'other');
    await expectUsableToTheEnd(t);
    semantics.dispose();
  });
}
