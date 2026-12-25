import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Nothing overflows, and everything that can be tapped is large enough and
/// has a name.
Future<void> expectUsable(WidgetTester t) async {
  expect(t.takeException(), isNull);
  await expectLater(t, meetsGuideline(const _TapTargetGuideline()));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
}

/// [expectUsable] for the whole page or sheet in front. It is scrolled from its
/// start to its end, because what is out of view is not laid out.
Future<void> expectUsableToTheEnd(WidgetTester t) async {
  // Typing in a field may have scrolled to it.
  final start = _mainScrollPosition(t);
  if (start != null && start.pixels > 0) {
    start.jumpTo(0);
    await t.pumpAndSettle();
  }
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

/// [androidTapTargetGuideline], which also skips what is cut off by a list
/// that is not at the top of the screen, such as in a sheet. Flutter compares
/// the two in different coordinates.
class _TapTargetGuideline extends MinimumTapTargetGuideline {
  const _TapTargetGuideline()
    : super(
        size: const Size(48, 48),
        link: 'https://support.google.com/accessibility/android/answer/7101858?hl=en',
      );

  @override
  bool shouldSkipNode(SemanticsNode node) =>
      super.shouldSkipNode(node) || _isCutOff(node);

  bool _isCutOff(SemanticsNode node) {
    const tolerance = 0.001;
    var rect = node.rect;
    var current = node;
    for (var parent = node.parent; parent != null; parent = parent.parent) {
      if (current.transform case final transform?) {
        rect = MatrixUtils.transformRect(transform, rect);
      }
      final list = parent.rect;
      if (parent.flagsCollection.hasImplicitScrolling) {
        final isShort =
            rect.height < size.height &&
            (rect.top <= list.top + tolerance ||
                rect.bottom >= list.bottom - tolerance);
        final isNarrow =
            rect.width < size.width &&
            (rect.left <= list.left + tolerance ||
                rect.right >= list.right - tolerance);
        if (isShort || isNarrow) return true;
      }
      current = parent;
    }
    return false;
  }
}
