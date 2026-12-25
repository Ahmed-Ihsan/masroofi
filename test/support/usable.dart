import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Nothing overflows, and everything that can be tapped is large enough and
/// has a name.
Future<void> expectUsable(WidgetTester t) async {
  expect(t.takeException(), isNull);
  await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
}

/// [expectUsable] for the whole page or sheet in front. It is scrolled to its
/// end, because what is out of view is not laid out.
Future<void> expectUsableToTheEnd(WidgetTester t) async {
  while (true) {
    await expectUsable(t);
    final position = _mainScrollPosition(t);
    if (position == null || position.pixels >= position.maxScrollExtent) return;
    position.jumpTo(
      min(
        position.pixels + position.viewportDimension * 0.7,
        position.maxScrollExtent,
      ),
    );
    await t.pumpAndSettle();
  }
}

/// The tallest vertical list in front. Text fields scroll too.
ScrollPosition? _mainScrollPosition(WidgetTester t) {
  final positions = [
    for (final element in find.byType(Scrollable).hitTestable().evaluate())
      ((element as StatefulElement).state as ScrollableState).position,
  ].where((p) => p.axis == Axis.vertical);
  return positions.isEmpty
      ? null
      : positions.reduce(
          (a, b) => a.viewportDimension >= b.viewportDimension ? a : b,
        );
}
