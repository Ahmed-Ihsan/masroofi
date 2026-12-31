import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/core/money.dart';
import 'package:msrofy/domain/budget_rules.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/budget_alert_toast.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';

void main() {
  Future<void> show(
    WidgetTester t, {
    required String? category,
    required int spent,
    int threshold = 100,
    String lang = 'ar',
  }) async {
    late Map<String, String> ids;
    await pumpApp(
      t,
      lang: lang,
      seed: (db) async {
        await seedDemo(db);
        ids = await categoryIds(db);
      },
    );
    final page = t.element(find.byType(AppScreen));
    // The form has the categories loaded before it can save.
    ProviderScope.containerOf(page).listen(categoriesProvider, (_, _) {});
    await t.pumpAndSettle();
    showSaveResult(
      page,
      BudgetAlert(
        categoryId: category == null ? null : ids[category],
        threshold: threshold,
        spent: spent,
        budget: 250000,
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('without an alert it says the transaction is saved', (t) async {
    await pumpApp(t, seed: seedDemo);
    showSaveResult(t.element(find.byType(AppScreen)), null);
    await t.pumpAndSettle();
    expect(find.text('تم الحفظ'), findsOneWidget);
    expect(find.text('الميزانية'), findsNothing);
  });

  testWidgets('near the limit it gives the percentage', (t) async {
    await show(t, category: 'groceries', spent: 215000, threshold: 80);
    expect(
      find.text('صرفت ${ltrIsolate('86%')} من ميزانية بقالة'),
      findsOneWidget,
    );
  });

  testWidgets('exactly at the limit it says so', (t) async {
    await show(t, category: 'groceries', spent: 250000);
    expect(find.text('وصلت إلى حد ميزانية بقالة'), findsOneWidget);
  });

  testWidgets('over the limit it says by how much', (t) async {
    await show(t, category: 'groceries', spent: 254500);
    expect(
      find.text('تجاوزت ميزانية بقالة بـ ${ltrIsolate('4,500')}'),
      findsOneWidget,
    );
  });

  testWidgets('names the general budget', (t) async {
    await show(t, category: null, spent: 215000, threshold: 80);
    expect(
      find.text('صرفت ${ltrIsolate('86%')} من الميزانية العامة'),
      findsOneWidget,
    );
  });

  testWidgets('reads well in English', (t) async {
    await show(t, category: 'groceries', spent: 254500, lang: 'en');
    expect(
      find.text("You're ${ltrIsolate('4,500')} over your Groceries budget"),
      findsOneWidget,
    );
  });

  testWidgets('its button opens the budgets', (t) async {
    await show(t, category: 'groceries', spent: 250000);
    await t.tap(find.text('الميزانية'));
    await t.pumpAndSettle();
    expect(appLocation(t), '/budgets');
  });
}
