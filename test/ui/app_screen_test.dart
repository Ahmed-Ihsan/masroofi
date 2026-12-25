import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/app_nav_bar.dart';

import '../support/demo_data.dart';
import '../support/pump_app.dart';

Rect get _focused => FocusManager.instance.primaryFocus!.rect;

bool _isInBar() =>
    FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<AppNavBar>() !=
    null;

Future<void> _tab(WidgetTester t) async {
  await t.sendKeyEvent(LogicalKeyboardKey.tab);
  await t.pumpAndSettle();
}

Future<void> _tabBack(WidgetTester t) async {
  await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _tab(t);
  await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

void main() {
  group('with a keyboard', () {
    testWidgets('what has the focus is never behind the bar', (t) async {
      await pumpApp(t, location: '/activity', seed: seedDemo);
      final bar = t.getRect(find.byType(AppNavBar));

      var stops = 0;
      await _tab(t);
      while (!_isInBar()) {
        expect(_focused.bottom, lessThanOrEqualTo(bar.top), reason: '$stops');
        expect(_focused.top, greaterThanOrEqualTo(0), reason: '$stops');
        stops++;
        await _tab(t);
      }
      // The list is longer than the screen.
      expect(stops, greaterThan(20));

      // From the bar back to the end of the list, and up again.
      for (var i = 0; i < 20; i++) {
        await _tabBack(t);
        if (_isInBar()) continue;
        expect(_focused.bottom, lessThanOrEqualTo(bar.top), reason: 'back $i');
        expect(_focused.top, greaterThanOrEqualTo(0), reason: 'back $i');
      }
    });
  });
}
