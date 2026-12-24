import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/main.dart';

void main() {
  for (final (language, name, direction) in [
    ('ar', 'مصروفي', TextDirection.rtl),
    ('en', 'Msrofy', TextDirection.ltr),
  ]) {
    testWidgets('shows the app name in $language', (tester) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(const MainApp());
      await tester.pumpAndSettle();

      expect(find.text(name), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(name))), direction);
    });
  }
}
