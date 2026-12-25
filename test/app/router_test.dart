import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/data/app_data_repository.dart';
import 'package:msrofy/ui/app_nav_bar.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/toast.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';

const _welcome = [
  '/welcome',
  '/welcome/currency',
  '/welcome/wallet',
  '/welcome/budget',
];
const _tabs = ['/', '/activity', '/stats', '/wallets'];
const _pages = [
  '/wallets/new',
  '/wallets/w1',
  '/wallets/w1/edit',
  '/txn/new?type=expense&wallet=w1',
  '/txn/t1',
  '/budgets',
  '/categories',
  '/settings',
  '/privacy',
];

void main() {
  group('without a currency', () {
    for (final path in [..._tabs, ..._pages]) {
      testWidgets('$path goes to /welcome', (t) async {
        await pumpApp(t, location: path);
        expect(appLocation(t), '/welcome');
      });
    }

    for (final path in _welcome) {
      testWidgets('$path opens', (t) async {
        await pumpApp(t, location: path);
        expect(appLocation(t), path);
        expect(find.byType(AppNavBar), findsNothing);
      });
    }
  });

  group('with a currency', () {
    for (final path in _welcome) {
      testWidgets('$path goes to /', (t) async {
        await pumpApp(t, location: path, seed: seedCurrency);
        expect(appLocation(t), '/');
      });
    }

    for (final path in _tabs) {
      testWidgets('$path opens with the bottom bar', (t) async {
        await pumpApp(t, location: path, seed: seedCurrency);
        expect(appLocation(t), path);
        expect(find.byType(AppNavBar), findsOneWidget);
      });
    }

    for (final path in _pages) {
      testWidgets('$path opens without the bottom bar', (t) async {
        await pumpApp(t, location: path, seed: seedCurrency);
        expect(appLocation(t), path);
        expect(find.byType(AppNavBar), findsNothing);
      });
    }

    testWidgets('an unknown address opens the main page', (t) async {
      await pumpApp(t, location: '/nowhere', seed: seedCurrency);
      expect(appLocation(t), '/');
    });
  });

  testWidgets('saving the first currency leaves onboarding', (t) async {
    final db = await pumpApp(t, location: '/welcome/budget');
    await pumpWork(t, seedCurrency(db));
    expect(appLocation(t), '/');
  });

  testWidgets('deleting all data goes to /welcome from any page', (t) async {
    final db = await pumpApp(t, seed: seedDemo);
    appRouter(t).push('/settings').ignore();
    await t.pumpAndSettle();
    expect(appLocation(t), '/settings');

    await pumpWork(t, AppDataRepository(db).deleteAll());
    expect(appLocation(t), '/welcome');
    expect(appRouter(t).canPop(), isFalse);
  });

  group('a toast', () {
    BuildContext page(WidgetTester t) => t.element(find.byType(AppScreen));

    testWidgets('leaves when a page opens over it', (t) async {
      await pumpApp(t, seed: seedCurrency);
      showToast(page(t), 'تم الحفظ');
      await t.pumpAndSettle();
      expect(find.text('تم الحفظ'), findsOneWidget);

      appRouter(t).push('/settings').ignore();
      await t.pumpAndSettle();
      expect(find.text('تم الحفظ'), findsNothing);
    });

    testWidgets('stays when a tab is opened for the first time', (t) async {
      await pumpApp(t, seed: seedCurrency);
      showToast(page(t), 'تم الحفظ');
      await t.pump();

      appRouter(t).go('/activity');
      await t.pumpAndSettle();
      expect(find.text('تم الحفظ'), findsOneWidget);
    });

    testWidgets('stays when the page that shows it closes', (t) async {
      await pumpApp(t, seed: seedCurrency);
      appRouter(t).push('/settings').ignore();
      await t.pumpAndSettle();
      showToast(page(t), 'تم الحفظ');
      await t.pump();

      appRouter(t).pop();
      await t.pumpAndSettle();
      expect(appLocation(t), '/');
      expect(find.text('تم الحفظ'), findsOneWidget);
    });
  });
}
