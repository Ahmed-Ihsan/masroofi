import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/app_sheet.dart';

import '../support/pump_widget.dart';

void main() {
  late Future<String?> result;

  Future<void> pumpOpener(WidgetTester tester, WidgetBuilder builder) => pumpUi(
    tester,
    Builder(
      builder: (context) => TextButton(
        onPressed: () => result = showAppSheet<String>(
          context,
          title: 'فلترة الحركات',
          builder: builder,
        ),
        child: const Text('open'),
      ),
    ),
  );

  testWidgets('returns the value it is closed with', (tester) async {
    await pumpOpener(
      tester,
      (context) => TextButton(
        onPressed: () => Navigator.pop(context, 'done'),
        child: const Text('apply'),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('فلترة الحركات'), findsOneWidget);
    await tester.tap(find.text('apply'));
    await tester.pumpAndSettle();
    expect(await result, 'done');
  });

  testWidgets('its close button returns nothing', (tester) async {
    await pumpOpener(tester, (_) => const SizedBox(height: 100));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.text('فلترة الحركات'), findsNothing);
    expect(await result, isNull);
  });

  testWidgets('long content scrolls, and fields stay above the keyboard', (
    tester,
  ) async {
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.resetViewInsets);
    await pumpOpener(
      tester,
      (_) => const Column(
        children: [SizedBox(height: 900), TextField(), Text('end')],
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('end'));
    await tester.pumpAndSettle();
    // 900 physical pixels at the test ratio of 3 are 300 logical ones.
    expect(tester.getBottomLeft(find.text('end')).dy, lessThanOrEqualTo(300));
  });

  testWidgets('opens at once when animations are off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpOpener(tester, (_) => const Text('content'));
    // Not a tap: the button's own ripple is not what is tested.
    tester.widget<TextButton>(find.byType(TextButton)).onPressed!();
    await tester.pump();
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(tester.getBottomLeft(find.text('content')).dy, lessThan(600));
  });
}
