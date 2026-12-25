import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/wallet_color_picker.dart';

import '../support/pump_widget.dart';
import '../support/usable.dart';

void main() {
  testWidgets('names each colour, marks one and reports a tap', (t) async {
    final semantics = t.ensureSemantics();
    final tapped = <WalletColor>[];
    await pumpUi(
      t,
      WalletColorPicker(selected: WalletColor.lime, onChanged: tapped.add),
    );
    for (final (name, isSelected) in [
      ('ليموني', true),
      ('سماوي', false),
      ('فحمي', false),
      ('مرجاني', false),
      ('بنفسجي', false),
      ('رملي', false),
    ]) {
      expect(
        t.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(isButton: true, isSelected: isSelected),
        reason: name,
      );
    }
    await t.tap(find.bySemanticsLabel('فحمي'));
    expect(tapped, [WalletColor.coal]);
    semantics.dispose();
  });

  testWidgets('fits a very narrow phone', (t) async {
    final semantics = t.ensureSemantics();
    t.view
      ..physicalSize = const Size(280, 640)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await pumpUi(
      t,
      WalletColorPicker(selected: WalletColor.sand, onChanged: (_) {}),
    );
    await expectUsable(t);
    semantics.dispose();
  });
}
