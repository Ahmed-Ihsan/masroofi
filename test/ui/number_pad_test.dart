import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/number_pad.dart';

import '../support/pump_widget.dart';
import '../support/usable.dart';

void main() {
  late List<String> keys;
  late int deleted;

  setUp(() {
    keys = [];
    deleted = 0;
  });

  Future<void> pumpPad(
    WidgetTester t, {
    int decimals = 0,
    String lang = 'ar',
    double textScale = 1,
  }) => pumpUi(
    t,
    Align(
      alignment: Alignment.bottomCenter,
      child: NumberPad(
        decimals: decimals,
        onKey: keys.add,
        onBackspace: () => deleted++,
      ),
    ),
    lang: lang,
    textScale: textScale,
  );

  testWidgets('sends every digit', (t) async {
    await pumpPad(t);
    for (final key in '1234567890'.split('')) {
      await t.tap(find.text(key));
    }
    expect(keys, '1234567890'.split(''));
    expect(deleted, 0);
  });

  testWidgets('has 000 for a currency without decimals', (t) async {
    await pumpPad(t);
    expect(find.text('.'), findsNothing);
    await t.tap(find.text('000'));
    expect(keys, ['000']);
  });

  testWidgets('has a point for a currency with decimals', (t) async {
    await pumpPad(t, decimals: 2);
    expect(find.text('000'), findsNothing);
    await t.tap(find.text('.'));
    expect(keys, ['.']);
  });

  testWidgets('deletes with a named key', (t) async {
    final semantics = t.ensureSemantics();
    await pumpPad(t);
    await t.tap(find.bySemanticsLabel('مسح رقم'));
    expect(deleted, 1);
    expect(keys, isEmpty);
    semantics.dispose();
  });

  for (final lang in ['ar', 'en']) {
    testWidgets('runs 1-2-3 from the left in $lang', (t) async {
      await pumpPad(t, lang: lang);
      double x(String key) => t.getCenter(find.text(key)).dx;
      double y(String key) => t.getCenter(find.text(key)).dy;
      expect(x('1'), lessThan(x('2')));
      expect(x('2'), lessThan(x('3')));
      expect(x('000'), lessThan(x('0')));
      expect(y('1'), y('3'));
      expect(y('1'), lessThan(y('4')));
      expect(y('7'), lessThan(y('0')));
    });
  }

  testWidgets('has keys of 62 on a tall phone, and 48 on a short one', (
    t,
  ) async {
    addTearDown(t.view.reset);
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    await pumpPad(t);
    // Four rows with three gaps of 8.
    expect(t.getSize(find.byType(NumberPad)).height, 62 * 4 + 24);

    t.view.physicalSize = const Size(360, 640);
    await pumpPad(t, textScale: 2);
    expect(t.getSize(find.byType(NumberPad)).height, 48 * 4 + 24);
    await expectUsable(t);
  });
}
