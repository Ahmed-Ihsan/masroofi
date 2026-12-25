import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/money_field.dart';

import '../support/pump_widget.dart';

const usd = AppSettings(currencyCode: 'USD', currencyDecimals: 2);

void main() {
  late List<int?> reported;

  Future<void> pumpField(
    WidgetTester tester, {
    AppSettings settings = iqdSettings,
    bool allowNegative = false,
    int? initial,
  }) async {
    reported = [];
    await pumpUi(
      tester,
      Center(
        child: MoneyField(
          label: 'المبلغ',
          initial: initial,
          allowNegative: allowNegative,
          onChanged: reported.add,
        ),
      ),
      settings: settings,
    );
    await tester.showKeyboard(find.byType(TextField));
  }

  TextEditingValue value(WidgetTester tester) => tester
      .state<EditableTextState>(find.byType(EditableText))
      .textEditingValue;

  /// Replaces the selection as a keyboard or a paste does.
  Future<void> insert(WidgetTester tester, String text) async {
    final old = value(tester);
    final selection = old.selection;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: old.text.replaceRange(selection.start, selection.end, text),
        selection: TextSelection.collapsed(
          offset: selection.start + text.length,
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> type(WidgetTester tester, String text) async {
    for (final character in text.split('')) {
      await insert(tester, character);
    }
  }

  Future<void> backspace(WidgetTester tester) async {
    final old = value(tester);
    final end = old.selection.end;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: old.text.replaceRange(end - 1, end, ''),
        selection: TextSelection.collapsed(offset: end - 1),
      ),
    );
    await tester.pump();
  }

  Future<void> select(WidgetTester tester, int start, int end) async {
    tester.testTextInput.updateEditingValue(
      value(tester).copyWith(
        selection: TextSelection(baseOffset: start, extentOffset: end),
      ),
    );
    await tester.pump();
  }

  testWidgets('groups thousands while typing and deleting', (tester) async {
    await pumpField(tester);
    await type(tester, '1500');
    expect(value(tester).text, '1,500');
    expect(reported.last, 1500);

    await backspace(tester);
    expect(value(tester).text, '150');
    expect(reported.last, 150);

    await type(tester, '0000');
    expect(value(tester).text, '1,500,000');
    expect(reported.last, 1500000);
  });

  testWidgets('a typed comma never multiplies the amount', (tester) async {
    await pumpField(tester, settings: usd);
    await type(tester, '1,5');
    expect(value(tester).text, '1,5');
    expect(reported.last, isNull);
    expect(find.text('اكتب مبلغًا صحيحًا'), findsOneWidget);
  });

  testWidgets('a comma typed into a grouped amount is not dropped', (
    tester,
  ) async {
    await pumpField(tester, settings: usd);
    await type(tester, '1500');
    await type(tester, ',5');
    expect(reported.last, isNull);
  });

  testWidgets('pasting 1,5 over a grouped amount is not read as 15', (
    tester,
  ) async {
    await pumpField(tester, settings: usd);
    await type(tester, '1500');
    await select(tester, 0, 5);
    await insert(tester, '1,5');
    expect(value(tester).text, '1,5');
    expect(reported.last, isNull);
  });

  testWidgets('accepts a pasted amount with its own grouping', (tester) async {
    await pumpField(tester);
    await insert(tester, ' 1,500 ');
    expect(value(tester).text, '1,500');
    expect(reported.last, 1500);
  });

  testWidgets('reads Arabic digits and separators', (tester) async {
    await pumpField(tester, settings: usd);
    await type(tester, '٤٥٠٠٫٥');
    expect(value(tester).text, '4,500.5');
    expect(reported.last, 450050);
  });

  testWidgets('a fraction the currency does not have is refused', (
    tester,
  ) async {
    await pumpField(tester);
    await type(tester, '1.5');
    expect(value(tester).text, '1.5');
    expect(reported.last, isNull);
  });

  testWidgets('keeps the caret in place when editing the middle', (
    tester,
  ) async {
    await pumpField(tester);
    await type(tester, '1500');
    await select(tester, 3, 3);
    await type(tester, '7');
    expect(value(tester).text, '15,700');
    // Still before the last two zeros.
    expect(value(tester).selection, const TextSelection.collapsed(offset: 4));
  });

  testWidgets('deleting across a comma keeps the other digits', (tester) async {
    await pumpField(tester);
    await type(tester, '1234567');
    await select(tester, 2, 3);
    await insert(tester, '');
    expect(value(tester).text, '134,567');
    expect(reported.last, 134567);
  });

  testWidgets('backspace after a comma deletes the digit before it', (
    tester,
  ) async {
    await pumpField(tester);
    await type(tester, '1500');
    await select(tester, 1, 1);
    await type(tester, '2');
    expect(value(tester).text, '12,500');
    await backspace(tester);
    expect(value(tester).text, '1,500');
    expect(reported.last, 1500);

    await select(tester, 2, 2);
    await backspace(tester);
    expect(value(tester).text, '500');
    expect(reported.last, 500);
  });

  testWidgets('forward delete before a comma deletes the digit after it', (
    tester,
  ) async {
    await pumpField(tester);
    await type(tester, '1500');
    await select(tester, 1, 1);
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '1500',
        selection: TextSelection.collapsed(offset: 1),
      ),
    );
    await tester.pump();
    expect(value(tester).text, '100');
    expect(reported.last, 100);
  });

  testWidgets('the comma of Arabic keyboards is not dropped', (tester) async {
    await pumpField(tester, settings: usd);
    await type(tester, '1،5');
    expect(reported.last, isNull);
    expect(find.text('اكتب مبلغًا صحيحًا'), findsOneWidget);
  });

  testWidgets('an empty field has no amount and no error', (tester) async {
    await pumpField(tester);
    await type(tester, '1');
    await backspace(tester);
    expect(reported.last, isNull);
    expect(find.text('اكتب مبلغًا صحيحًا'), findsNothing);
  });

  testWidgets('more than the limit is refused', (tester) async {
    await pumpField(tester);
    await type(tester, '999999999999');
    expect(reported.last, 999999999999);
    await type(tester, '9');
    expect(reported.last, isNull);
  });

  testWidgets('a minus sign is accepted only when allowed', (tester) async {
    await pumpField(tester);
    await type(tester, '-5');
    expect(reported.last, 5);

    await pumpField(tester, allowNegative: true);
    await type(tester, '-');
    expect(find.text('اكتب مبلغًا صحيحًا'), findsNothing);
    await type(tester, '1500');
    expect(value(tester).text, '\u22121,500');
    expect(reported.last, -1500);
  });

  testWidgets('starts from an amount with its sign and fraction', (
    tester,
  ) async {
    await pumpField(
      tester,
      settings: usd,
      allowNegative: true,
      initial: -150050,
    );
    expect(value(tester).text, '\u22121,500.50');
  });

  testWidgets('an empty field can stand for an amount', (tester) async {
    reported = [];
    await pumpUi(
      tester,
      Center(
        child: MoneyField(
          label: 'الرصيد',
          emptyValue: 0,
          allowNegative: true,
          onChanged: reported.add,
        ),
      ),
    );
    expect(find.text('0'), findsOneWidget);
    await tester.showKeyboard(find.byType(TextField));
    await type(tester, '5');
    await tester.enterText(find.byType(TextField), '');
    expect(reported.last, 0);
    // Unfinished or unreadable text is not empty.
    for (final text in ['-', '1,5']) {
      await tester.enterText(find.byType(TextField), text);
      expect(reported.last, isNull, reason: text);
    }
  });

  group('the large field', () {
    Future<void> pumpLarge(WidgetTester tester, {double textScale = 1}) async {
      reported = [];
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpUi(
        tester,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: MoneyField.large(
            label: 'ميزانية الشهر',
            onChanged: reported.add,
          ),
        ),
        textScale: textScale,
      );
    }

    testWidgets('reads, groups and checks like the other one', (tester) async {
      await pumpLarge(tester);
      expect(find.text('ميزانية الشهر'), findsOneWidget);
      expect(find.text('د.ع'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '١٢٠٠٠٠٠');
      await tester.pump();
      expect(value(tester).text, '1,200,000');
      expect(reported.last, 1200000);

      await tester.enterText(find.byType(TextField), '1,5');
      await tester.pump();
      expect(reported.last, isNull);
      expect(find.text('اكتب مبلغًا صحيحًا'), findsOneWidget);
    });

    for (final textScale in [1.0, 2.0]) {
      testWidgets('shrinks the longest amount to fit, text ×$textScale', (
        tester,
      ) async {
        await pumpLarge(tester, textScale: textScale);
        double height() => tester
            .renderObject<RenderBox>(find.byType(EditableText))
            .size
            .height;
        await tester.enterText(find.byType(TextField), '5');
        await tester.pumpAndSettle();
        final before = height();

        await tester.enterText(find.byType(TextField), '999999999999');
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(TextField),
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        expect(position.maxScrollExtent, 0);
        expect(height(), lessThan(before));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
