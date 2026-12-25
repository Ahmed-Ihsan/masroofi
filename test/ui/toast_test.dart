import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/toast.dart';

import '../support/pump_widget.dart';

void main() {
  late BuildContext page;

  Future<void> pumpPage(WidgetTester tester) => pumpUi(
    tester,
    Builder(
      builder: (context) {
        page = context;
        return const SizedBox.expand();
      },
    ),
  );

  testWidgets('is announced, and leaves by itself', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPage(tester);
    showToast(page, 'تم الحفظ');
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.text('تم الحفظ')),
      matchesSemantics(label: 'تم الحفظ', isLiveRegion: true),
    );

    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('تم الحفظ'), findsNothing);
    semantics.dispose();
  });

  testWidgets('its action runs once and closes it', (tester) async {
    var undone = 0;
    await pumpPage(tester);
    showToast(
      page,
      'تم حذف الحركة',
      icon: 'trash',
      action: ToastAction('تراجع', () => undone++),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('تراجع'));
    await tester.tap(find.text('تراجع'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('تم حذف الحركة'), findsNothing);
  });

  testWidgets('a new one replaces the old one', (tester) async {
    await pumpPage(tester);
    showToast(page, 'first');
    await tester.pumpAndSettle();
    showToast(page, 'second');
    await tester.pumpAndSettle();
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
  });

  testWidgets('stays after its page is closed', (tester) async {
    await pumpPage(tester);
    Navigator.of(page).push(
      MaterialPageRoute<void>(
        builder: (_) => Builder(
          builder: (context) => TextButton(
            onPressed: () {
              showToast(context, 'تم الحفظ');
              Navigator.pop(context);
            },
            child: const Text('save'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text('save'), findsNothing);
    expect(find.text('تم الحفظ'), findsOneWidget);
  });

  testWidgets('does not move when animations are off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpPage(tester);
    showToast(page, 'تم الحفظ');
    await tester.pump();
    expect(find.text('تم الحفظ'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('waits longer when a screen reader is on', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpPage(tester);
    showToast(page, 'تم حذف الحركة', action: ToastAction('تراجع', () {}));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('تراجع'), findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('تراجع'), findsNothing);
  });
}
