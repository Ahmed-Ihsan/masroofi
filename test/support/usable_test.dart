import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/app_button.dart';
import 'package:msrofy/ui/app_screen.dart';
import 'package:msrofy/ui/app_sheet.dart';

import 'pump_app.dart';
import 'pump_widget.dart';
import 'usable.dart';

/// Every page relies on [expectUsableToTheEnd] to find what is wrong below the
/// fold, so it is tested too.
void main() {
  late BuildContext page;

  Future<void> pumpLongPage(
    WidgetTester t, {
    Widget? first,
    required Widget last,
  }) async {
    setPhone(t, size: const Size(360, 640));
    await pumpUi(
      t,
      Builder(
        builder: (context) {
          page = context;
          return AppScreen(
            bottom: AppButton('حفظ', () {}),
            slivers: [
              if (first != null) SliverToBoxAdapter(child: first),
              for (var i = 0; i < 15; i++)
                SliverToBoxAdapter(child: AppButton('صف $i', () {})),
              SliverToBoxAdapter(child: last),
            ],
          );
        },
      ),
      textScale: 2,
    );
  }

  ScrollPosition positionIn(WidgetTester t, Type widget) => t
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(widget),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  testWidgets('scrolls a good page to its end', (t) async {
    final semantics = t.ensureSemantics();
    await pumpLongPage(t, last: const Text('end'));
    await expectUsableToTheEnd(t);

    final position = positionIn(t, AppScreen);
    expect(position.maxScrollExtent, greaterThan(500));
    expect(position.pixels, position.maxScrollExtent);
    semantics.dispose();
  });

  testWidgets('scrolls the sheet in front, not the page', (t) async {
    final semantics = t.ensureSemantics();
    await pumpLongPage(t, last: const Text('end'));
    showAppSheet<void>(
      page,
      title: 'ورقة',
      builder: (_) => Column(
        children: [for (var i = 0; i < 15; i++) AppButton('خيار $i', () {})],
      ),
    ).ignore();
    await t.pumpAndSettle();
    await expectUsableToTheEnd(t);

    final position = positionIn(t, BottomSheet);
    expect(position.maxScrollExtent, greaterThan(100));
    expect(position.pixels, position.maxScrollExtent);
    expect(positionIn(t, AppScreen).pixels, 0);
    semantics.dispose();
  });

  testWidgets('goes back to the start of a scrolled page', (t) async {
    final semantics = t.ensureSemantics();
    await pumpLongPage(
      t,
      first: Center(
        child: GestureDetector(
          onTap: () {},
          child: const SizedBox(width: 60, height: 60),
        ),
      ),
      last: const Text('end'),
    );
    final position = positionIn(t, AppScreen);
    position.jumpTo(position.maxScrollExtent);
    await t.pumpAndSettle();
    await expectUsable(t);

    TestFailure? failure;
    try {
      await expectUsableToTheEnd(t);
    } on TestFailure catch (error) {
      failure = error;
    }
    expect(failure, isNotNull);
    expect(position.pixels, 0);
    semantics.dispose();
  });

  for (final (name, last) in [
    (
      'an overflow',
      const Row(children: [SizedBox(width: 900, height: 9)]) as Widget,
    ),
    (
      'a small button',
      Center(
        child: Semantics(
          label: 'x',
          child: GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    ),
    (
      'a button without a name',
      Center(
        child: GestureDetector(
          onTap: () {},
          child: const SizedBox(width: 60, height: 60),
        ),
      ),
    ),
  ]) {
    testWidgets('finds $name at the end of a page', (t) async {
      final semantics = t.ensureSemantics();
      await pumpLongPage(t, last: last);
      await expectUsable(t);
      await expectLater(expectUsableToTheEnd(t), throwsA(isA<TestFailure>()));
      semantics.dispose();
    });
  }
}
