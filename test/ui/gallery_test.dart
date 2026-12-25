import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/app_sheet.dart';
import 'package:msrofy/ui/toast.dart';
import 'package:msrofy/ui/txn_row.dart';

import '../support/demo_data.dart';
import '../support/gallery.dart';
import '../support/pump_widget.dart';

/// Every shared widget, in both languages and themes, on a small phone.
void main() {
  for (final lang in ['ar', 'en']) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        final name = '$lang, ${brightness.name}, text ×$textScale';

        testWidgets('widgets: $name', (tester) async {
          final semantics = tester.ensureSemantics();
          // Tall, so everything is laid out at once.
          _setSize(tester, 6000);
          await pumpUi(
            tester,
            const Gallery(),
            lang: lang,
            brightness: brightness,
            textScale: textScale,
          );
          await _expectUsable(tester);
          semantics.dispose();
        });

        testWidgets('rows, toast and sheet: $name', (tester) async {
          final semantics = tester.ensureSemantics();
          _setSize(tester, 1600);
          late BuildContext page;
          await pumpUi(
            tester,
            Consumer(
              builder: (context, ref, _) {
                page = context;
                return ListView(
                  children: [
                    for (final txn in ref.watch(_txns).value ?? <Txn>[])
                      TxnRow(txn, onTap: () {}),
                  ],
                );
              },
            ),
            lang: lang,
            brightness: brightness,
            textScale: textScale,
            seed: seedDemo,
          );
          expect(find.byType(TxnRow), findsNWidgets(9));
          await _expectUsable(tester);

          showToast(
            page,
            'تجاوزت ميزانية مطاعم وقهوة بـ 6,000',
            icon: 'alert',
            action: ToastAction('الميزانية', () {}),
          );
          await tester.pumpAndSettle();
          await _expectUsable(tester);
          await tester.pump(const Duration(seconds: 10));
          await tester.pumpAndSettle();

          showAppSheet<void>(
            page,
            title: 'ميزانية فواتير واتصالات',
            builder: (_) => AppButton('حفظ', () {}),
          ).ignore();
          await tester.pumpAndSettle();
          expect(find.text('حفظ'), findsOneWidget);
          await _expectUsable(tester);
          semantics.dispose();
        });
      }
    }
  }
}

/// The demo transactions of the last three days: expenses, income and
/// transfers.
final _txns = StreamProvider(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watch(
        range: DateRange(LocalDate(2026, 12, 23), LocalDate(2026, 12, 25)),
      ),
);

void _setSize(WidgetTester tester, double height) {
  tester.view.physicalSize = Size(360, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Nothing overflows, and everything that can be tapped is large enough and
/// has a name.
Future<void> _expectUsable(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}
