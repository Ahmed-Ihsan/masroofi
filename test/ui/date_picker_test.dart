import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_widget.dart';

void main() {
  testWidgets('the Arabic date picker shows 0-9 only', (tester) async {
    await pumpUi(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDatePicker(
            context: context,
            initialDate: DateTime(2026, 12, 25),
            firstDate: DateTime(2020),
            lastDate: DateTime(2026, 12, 25),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('25'), findsOneWidget);
    expect(find.textContaining('2026'), findsWidgets);
    expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
  });
}
