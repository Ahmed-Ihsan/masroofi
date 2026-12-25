import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/money_text.dart';

import '../support/pump_widget.dart';

const lri = '\u2066';
const pdi = '\u2069';

void main() {
  Future<void> pumpMoney(
    WidgetTester tester,
    Widget child, {
    String lang = 'ar',
    AppSettings settings = iqdSettings,
  }) => pumpUi(
    tester,
    Center(child: child),
    lang: lang,
    settings: settings,
  );

  testWidgets('an expense keeps its minus sign on the left', (tester) async {
    await pumpMoney(tester, const MoneyText(4500, sign: MoneySign.expense));
    expect(find.text('$lri\u22124,500$pdi'), findsOneWidget);
  });

  testWidgets('income has a plus sign', (tester) async {
    await pumpMoney(tester, const MoneyText(4500, sign: MoneySign.income));
    expect(find.text('$lri+4,500$pdi'), findsOneWidget);
  });

  testWidgets('a balance shows a sign only when negative', (tester) async {
    await pumpMoney(
      tester,
      const Column(children: [MoneyText(-4500), MoneyText(4500)]),
    );
    expect(find.text('$lri\u22124,500$pdi'), findsOneWidget);
    expect(find.text('${lri}4,500$pdi'), findsOneWidget);
  });

  testWidgets('zero has no sign', (tester) async {
    await pumpMoney(
      tester,
      const Column(
        children: [
          MoneyText(0, sign: MoneySign.expense),
          MoneyText(0, sign: MoneySign.income),
        ],
      ),
    );
    expect(find.text('${lri}0$pdi'), findsNWidgets(2));
  });

  testWidgets('uses the saved decimals, not those of the currency list', (
    tester,
  ) async {
    await pumpMoney(
      tester,
      const MoneyText(1500),
      settings: const AppSettings(currencyCode: 'IQD', currencyDecimals: 3),
    );
    expect(find.text('${lri}1.500$pdi'), findsOneWidget);
  });

  testWidgets('the currency is a symbol in Arabic and a code in English', (
    tester,
  ) async {
    const money = MoneyText(4500, showCurrency: true);
    await pumpMoney(tester, money);
    expect(find.textContaining('د.ع'), findsOneWidget);
    await pumpMoney(tester, money, lang: 'en');
    expect(find.textContaining('IQD'), findsOneWidget);
  });

  testWidgets('the Arabic symbol is drawn to the left of the number', (
    tester,
  ) async {
    await pumpMoney(tester, const MoneyText(4500, showCurrency: true));
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    final text = paragraph.text.toPlainText();
    double leftOf(String part) {
      final start = text.indexOf(part);
      return paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + 1),
          )
          .first
          .left;
    }

    expect(leftOf('د'), lessThan(leftOf('4')));
  });

  testWidgets('a screen reader hears the kind of amount', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<void> expectLabel(MoneyText money, String lang, String label) async {
      await pumpMoney(tester, money, lang: lang);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }

    const expense = MoneyText(4500, sign: MoneySign.expense);
    const income = MoneyText(4500, sign: MoneySign.income);
    await expectLabel(expense, 'ar', 'مصروف 4,500');
    await expectLabel(income, 'ar', 'دخل 4,500');
    await expectLabel(const MoneyText(-4500), 'ar', 'سالب 4,500');
    await expectLabel(expense, 'en', 'Expense 4,500');
    await expectLabel(
      const MoneyText(4500, showCurrency: true),
      'ar',
      '4,500 دينار عراقي',
    );
    semantics.dispose();
  });

  testWidgets('an amount that does not fit is scaled down, not cut', (
    tester,
  ) async {
    await pumpMoney(
      tester,
      const SizedBox(
        width: 120,
        child: MoneyText(999999999999, style: TextStyle(fontSize: 58)),
      ),
    );
    expect(tester.takeException(), isNull);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    final drawn =
        paragraph.localToGlobal(paragraph.size.bottomRight(Offset.zero)) -
        paragraph.localToGlobal(Offset.zero);
    expect(drawn.dx, lessThanOrEqualTo(120.01));
    expect(paragraph.didExceedMaxLines, isFalse);
  });
}
