import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/gallery.dart';
import '../support/pump_widget.dart';

/// Every shared widget, in both languages and themes, on a small phone.
void main() {
  for (final lang in ['ar', 'en']) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('$lang, ${brightness.name}, text ×$textScale', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          // Tall, so everything is laid out at once.
          tester.view.physicalSize = const Size(360, 6000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await pumpUi(
            tester,
            const Gallery(),
            lang: lang,
            brightness: brightness,
            textScale: textScale,
          );

          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          semantics.dispose();
        });
      }
    }
  }
}
