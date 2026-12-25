import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/core/theme/tokens.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/money_text.dart';
import 'package:msrofy/ui/txn_row.dart';

import '../support/demo_data.dart';
import '../support/pump_widget.dart';

void main() {
  /// Shows the demo transactions of 23 December, or of [day].
  Future<List<Txn>> pumpRows(
    WidgetTester tester, {
    int day = 23,
    String lang = 'ar',
    ValueChanged<Txn>? onTap,
  }) async {
    final date = LocalDate(2026, 12, day);
    final dayTxns = StreamProvider(
      (ref) =>
          ref.watch(txnRepositoryProvider).watch(range: DateRange(date, date)),
    );
    var shown = <Txn>[];
    await pumpUi(
      tester,
      Consumer(
        builder: (_, ref, _) {
          shown = ref.watch(dayTxns).value ?? [];
          return ListView(
            children: [
              for (final txn in shown)
                TxnRow(txn, onTap: onTap == null ? null : () => onTap(txn)),
            ],
          );
        },
      ),
      lang: lang,
      seed: seedDemo,
    );
    expect(shown, isNotEmpty);
    return shown;
  }

  Finder rowWith(String text) =>
      find.ancestor(of: find.text(text), matching: find.byType(TxnRow));

  Color? amountColor(WidgetTester tester, Finder row) => tester
      .widget<MoneyText>(
        find.descendant(of: row, matching: find.byType(MoneyText)),
      )
      .style
      ?.color;

  testWidgets('shows the category with the note, or else the wallet', (
    tester,
  ) async {
    await pumpRows(tester, day: 25);
    expect(
      find.descendant(
        of: rowWith('مطاعم وقهوة'),
        matching: find.text('قهوة الصباح'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: rowWith('مواصلات'), matching: find.text('كاش')),
      findsOneWidget,
    );
  });

  testWidgets('a transfer names both wallets and has no sign', (tester) async {
    await pumpRows(tester);
    final row = rowWith('من الراتب إلى الادخار');
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('\u2066200,000\u2069')),
      findsOneWidget,
    );
    expect(find.descendant(of: row, matching: find.text('تحويل')), findsOne);
    expect(amountColor(tester, row), AppTokens.dark.ink2);
  });

  testWidgets('income has its own colour and sign', (tester) async {
    await pumpRows(tester);
    final row = rowWith('عمل حر');
    expect(
      find.descendant(of: row, matching: find.text('\u2066+250,000\u2069')),
      findsOneWidget,
    );
    expect(amountColor(tester, row), AppTokens.dark.income);
    expect(amountColor(tester, rowWith('بقالة')), AppTokens.dark.ink);
  });

  testWidgets('is read as one button', (tester) async {
    final semantics = tester.ensureSemantics();
    Txn? tapped;
    final txns = await pumpRows(tester, day: 25, onTap: (txn) => tapped = txn);
    final node = tester.getSemantics(rowWith('مطاعم وقهوة'));
    expect(node.label, 'مطاعم وقهوة\nقهوة الصباح\nمصروف 4,500');
    expect(node.flagsCollection.isButton, isTrue);

    await tester.tap(find.text('مطاعم وقهوة'));
    expect(tapped, txns.firstWhere((txn) => txn.amount == 4500));
    semantics.dispose();
  });
}
