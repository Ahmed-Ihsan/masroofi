import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/ui/currency_list.dart';

import '../support/pump_app.dart';
import '../support/pump_widget.dart';

void main() {
  /// The codes shown, from top to bottom.
  List<String> codes(WidgetTester t) => [
    for (final text in t.widgetList<Text>(find.byType(Text)))
      if (kCurrencies.any((c) => c.code == text.data)) text.data!,
  ];

  Future<void> pumpList(
    WidgetTester t, {
    String phone = 'ar-SA',
    String lang = 'ar',
    String? selected,
    ValueChanged<Currency>? onSelect,
  }) async {
    setPhone(t, lang: phone);
    await pumpUi(
      t,
      SingleChildScrollView(
        child: CurrencyList(selected: selected, onSelect: onSelect ?? (_) {}),
      ),
      lang: lang,
    );
  }

  testWidgets('has the suggested one, the Arab ones, then the rest', (t) async {
    await pumpList(t);
    expect(find.text('مقترحة لك'), findsOneWidget);
    expect(find.text('العملات العربية'), findsOneWidget);
    expect(find.text('بقية العملات'), findsOneWidget);
    expect(codes(t), [
      'SAR',
      for (final c in kCurrencies)
        if (c.code != 'SAR') c.code,
    ]);
  });

  testWidgets('suggests by the first region the phone has', (t) async {
    t.platformDispatcher.localesTestValue = const [
      Locale('ar'),
      Locale('en', 'GB'),
    ];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    await pumpUi(
      t,
      SingleChildScrollView(
        child: CurrencyList(selected: null, onSelect: (_) {}),
      ),
    );
    expect(codes(t).first, 'GBP');
  });

  testWidgets('shows only what matches the search', (t) async {
    await pumpList(t);
    await t.enterText(find.byType(TextField), 'دينار كو');
    await t.pumpAndSettle();
    expect(codes(t), ['KWD']);
    expect(find.text('مقترحة لك'), findsNothing);

    await t.enterText(find.byType(TextField), 'sar');
    await t.pumpAndSettle();
    expect(codes(t), ['SAR']);

    await t.enterText(find.byType(TextField), 'xyz');
    await t.pumpAndSettle();
    expect(codes(t), isEmpty);
    expect(find.text('لا توجد عملة مطابقة'), findsOneWidget);
  });

  testWidgets('marks the selected one and reports a tap', (t) async {
    final semantics = t.ensureSemantics();
    final tapped = <String>[];
    await pumpList(t, selected: 'AED', onSelect: (c) => tapped.add(c.code));
    expect(
      t.getSemantics(find.text('درهم إماراتي')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      t.getSemantics(find.text('ريال سعودي')),
      isSemantics(isButton: true, isSelected: false),
    );
    await t.tap(find.text('ريال سعودي'));
    expect(tapped, ['SAR']);
    semantics.dispose();
  });

  testWidgets('has English names in English', (t) async {
    await pumpList(t, lang: 'en');
    expect(find.text('Saudi Riyal'), findsOneWidget);
    expect(find.text('ريال سعودي'), findsNothing);
  });
}
