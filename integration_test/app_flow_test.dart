import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app_root.dart';
import 'package:msrofy/app/startup.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/ui/number_pad.dart';
import 'package:msrofy/ui/wallet_card.dart';

/// Waits for [finder]. The database answers from another isolate, so nothing
/// may be moving on the screen while its data is still on the way.
Future<void> _waitFor(WidgetTester t, Finder finder) async {
  final watch = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (watch.elapsed > const Duration(seconds: 15)) {
      fail('Did not appear: $finder');
    }
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  await _waitFor(t, finder);
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

Future<void> _tapText(WidgetTester t, String text) => _tap(t, find.text(text));

Future<void> _enter(WidgetTester t, Finder field, String text) async {
  await _waitFor(t, field);
  await t.ensureVisible(field);
  await t.enterText(field, text);
  await t.pumpAndSettle();
}

/// Types on the pad of the transaction form, one key for each character.
Future<void> _type(WidgetTester t, String keys) async {
  for (final key in keys.split('')) {
    await _tap(
      t,
      find.descendant(of: find.byType(NumberPad), matching: find.text(key)),
    );
  }
}

/// Something only named for screen readers.
Finder _label(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

/// The field under the title [title].
Finder _field(String title) => find.descendant(
  of: find.ancestor(of: find.text(title), matching: find.byType(Column)).first,
  matching: find.byType(TextField),
);

Finder _balance(String wallet, String digits) => find.descendant(
  of: find.ancestor(of: find.text(wallet), matching: find.byType(WalletCard)),
  matching: find.textContaining(ltrIsolate(digits), findRichText: true),
);

/// Starts the app on the database file of the phone, as `main` does.
Future<AppDatabase> _start(WidgetTester t) async {
  final data = await openAppData(AppDatabase.open);
  await t.pumpWidget(
    // A new key, so that a second start keeps nothing of the first.
    AppRoot(key: UniqueKey(), data: data, retry: () async => null),
  );
  await t.pumpAndSettle();
  return data!.db;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initApp);

  testWidgets('from the first start to the statistics, and a restart', (
    t,
  ) async {
    var db = await _start(t);
    expect(
      find.text('ابدأ').evaluate().length +
          find.text('Get started').evaluate().length,
      1,
      reason: 'The app has data already. Run this on an emulator without it.',
    );

    // Onboarding.
    await _tapText(t, 'العربية');
    await _tapText(t, 'ابدأ');
    await _enter(t, find.byType(TextField), 'عراقي');
    await _tapText(t, 'دينار عراقي');
    await _tapText(t, 'التالي');
    await _enter(t, _field('كم فيها الآن؟'), '150000');
    await _tapText(t, 'التالي');
    await _waitFor(t, find.text('كم تريد أن تصرف في الشهر؟'));
    await _enter(t, find.byType(TextField).last, '1200000');
    await _tapText(t, 'ابدأ الاستخدام');
    await _waitFor(t, find.text('تقدر تصرف اليوم'));

    // An expense.
    await _tap(t, _label('إضافة حركة'));
    await _type(t, '4500');
    await _tapText(t, 'مطاعم وقهوة');
    await _tapText(t, 'حفظ');

    // A second wallet, and a transfer to it.
    await _tap(t, _label('المحافظ'));
    await _waitFor(t, _balance('كاش', '145,500'));
    await _tap(t, _label('إضافة محفظة'));
    await _enter(t, _field('اسم المحفظة'), 'البنك');
    await _tapText(t, 'حفظ');
    await _tapText(t, 'تحويل بين محفظتين');
    await _type(t, '50000');
    await _tapText(t, 'حفظ التحويل');
    await _waitFor(t, _balance('كاش', '95,500'));
    expect(_balance('البنك', '50,000'), findsOneWidget);

    // Only the expense counts as spending.
    await _tap(t, _label('الإحصائيات'));
    await _waitFor(t, find.text(ltrIsolate('100%')));
    expect(find.textContaining(ltrIsolate('4,500')), findsWidgets);
    expect(find.textContaining(ltrIsolate('54,500')), findsNothing);

    // Deleting the expense, and taking that back.
    await _tap(t, _label('الحركات'));
    final expense = find.text('مطاعم وقهوة');
    await _waitFor(t, expense);
    await t.drag(expense, const Offset(320, 0));
    await _waitFor(t, find.text('تم حذف الحركة'));
    await t.pumpAndSettle();
    expect(expense, findsNothing);
    await _tapText(t, 'تراجع');
    await _waitFor(t, expense);

    // A restart: nothing is left but the file.
    await t.pumpWidget(const SizedBox());
    await db.close();
    db = await _start(t);
    await _waitFor(t, find.text('تقدر تصرف اليوم'));
    await _tap(t, _label('المحافظ'));
    await _waitFor(t, _balance('كاش', '95,500'));
    expect(_balance('البنك', '50,000'), findsOneWidget);
    await _tap(t, _label('الحركات'));
    await _waitFor(t, expense);

    await t.pumpWidget(const SizedBox());
    await db.close();
  });
}
