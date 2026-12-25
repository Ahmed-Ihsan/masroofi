import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/theme/app_theme.dart';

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

  for (final brightness in Brightness.values) {
    test('the days of a range can be read: ${brightness.name}', () {
      final theme = appTheme(brightness);
      final picker = theme.datePickerTheme;
      final text = picker.dayForegroundColor!.resolve({})!.computeLuminance();
      final background =
          (picker.rangeSelectionBackgroundColor ??
                  theme.colorScheme.secondaryContainer)
              .computeLuminance();
      final contrast =
          (max(text, background) + 0.05) / (min(text, background) + 0.05);
      expect(contrast, greaterThanOrEqualTo(4.5));
    });
  }
}
