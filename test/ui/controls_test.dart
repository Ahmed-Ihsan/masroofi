import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/app_icon.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/app_text_field.dart';
import 'package:msrofy/ui/choice_pill.dart';
import 'package:msrofy/ui/page_header.dart';
import 'package:msrofy/ui/progress_bar.dart';
import 'package:msrofy/ui/segmented_choice.dart';
import 'package:msrofy/ui/settings_row.dart';

import '../support/pump_widget.dart';

void main() {
  testWidgets('a segmented choice reports the option and marks it selected', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var selected = 1;
    await pumpUi(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SegmentedChoice<int>(
          label: 'الفترة',
          options: const [(1, 'أسبوع'), (2, 'شهر'), (3, 'سنة')],
          selected: selected,
          onChanged: (value) => setState(() => selected = value),
        ),
      ),
    );
    bool isSelected(String text) =>
        tester
            .getSemantics(find.text(text))
            .flagsCollection
            .isSelected
            .toBoolOrNull() ??
        false;

    expect(isSelected('أسبوع'), isTrue);
    await tester.tap(find.text('شهر'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(isSelected('شهر'), isTrue);
    expect(isSelected('أسبوع'), isFalse);
    semantics.dispose();
  });

  testWidgets('a button without an action is disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpUi(tester, const Center(child: AppButton('حفظ', null)));
    expect(
      tester.getSemantics(find.text('حفظ')),
      isSemantics(label: 'حفظ', isButton: true, isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('the back button of a page closes it', (tester) async {
    await pumpUi(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: SubHeader('الميزانيات')),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('الميزانيات'), findsNothing);
  });

  testWidgets('a text field is read with its label', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = TextEditingController(text: 'كاش');
    addTearDown(controller.dispose);
    await pumpUi(
      tester,
      Center(
        child: AppTextField(label: 'اسم المحفظة', controller: controller),
      ),
    );
    expect(
      tester.getSemantics(find.byType(EditableText)),
      isSemantics(label: 'اسم المحفظة', value: 'كاش', isTextField: true),
    );
    semantics.dispose();
  });

  testWidgets('a progress bar fills from the reading side, up to 100%', (
    tester,
  ) async {
    Future<(Rect, Rect)> bar(int percent, String lang) async {
      await pumpUi(
        tester,
        Center(
          child: SizedBox(
            width: 200,
            child: ProgressBar(percent: percent, color: Colors.red),
          ),
        ),
        lang: lang,
      );
      final boxes = find.descendant(
        of: find.byType(ProgressBar),
        matching: find.byType(DecoratedBox),
      );
      return (tester.getRect(boxes.first), tester.getRect(boxes.last));
    }

    final (track, fill) = await bar(25, 'ar');
    expect(fill.width, 50);
    expect(fill.right, track.right);
    final (trackEn, fillEn) = await bar(25, 'en');
    expect(fillEn.left, trackEn.left);
    final (full, over) = await bar(130, 'ar');
    expect(over, full);
  });

  testWidgets('a settings row shows an arrow only when it opens something', (
    tester,
  ) async {
    await pumpUi(
      tester,
      Column(
        children: [
          SettingsRow(label: 'الفئات', icon: 'tag', onTap: () {}),
          const SettingsRow(label: 'الإصدار', icon: 'info', value: '1.0.0'),
        ],
      ),
    );
    expect(
      find.byWidgetPredicate((w) => w is AppIcon && w.name == 'fwd'),
      findsOneWidget,
    );
  });

  testWidgets('page content is centred and at most 560 wide', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const content = Key('content');
    const bottom = Key('bottom');
    await pumpUi(
      tester,
      const AppScreen(
        slivers: [
          SliverToBoxAdapter(child: SizedBox(key: content, height: 10)),
        ],
        bottom: SizedBox(key: bottom, height: 10, width: double.infinity),
      ),
    );
    for (final key in [content, bottom]) {
      final rect = tester.getRect(find.byKey(key));
      expect((rect.left, rect.right), (220, 780));
    }
  });

  testWidgets('a pill is read as one of several, or on its own', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpUi(
      tester,
      Column(
        children: [
          ChoicePill('مصروف', selected: true, onTap: () {}),
          ChoicePill('بقالة', selected: true, exclusive: false, onTap: () {}),
          ChoicePill('كل الفئات', selected: null, onTap: () {}),
        ],
      ),
    );
    void check(String label, {required bool selected, required bool isOneOf}) {
      final flags = tester
          .getSemantics(find.text(label))
          .getSemanticsData()
          .flagsCollection;
      expect(flags.isSelected == Tristate.isTrue, selected);
      expect(flags.isInMutuallyExclusiveGroup, isOneOf);
    }

    check('مصروف', selected: true, isOneOf: true);
    check('بقالة', selected: true, isOneOf: false);
    check('كل الفئات', selected: false, isOneOf: false);
    semantics.dispose();
  });
}
