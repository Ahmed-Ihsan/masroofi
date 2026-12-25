import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/ui/app_nav_bar.dart';

import '../support/pump_app.dart';
import '../support/pump_widget.dart';
import '../support/usable.dart';

const _paths = ['/', '/activity', '/stats', '/wallets'];

List<String> _names(String lang) {
  final l = lookupAppLocalizations(Locale(lang));
  return [l.tabHome, l.tabActivity, l.tabStats, l.tabWallets];
}

void main() {
  Finder inBar(Finder finder) =>
      find.descendant(of: find.byType(AppNavBar), matching: finder);

  testWidgets('opens each tab, and names only the open one', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t, seed: seedCurrency);
    final names = _names('ar');
    for (final open in [2, 1, 3, 0]) {
      await t.tap(inBar(find.bySemanticsLabel(names[open])));
      await t.pumpAndSettle();
      expect(appLocation(t), _paths[open]);
      for (final (index, name) in names.indexed) {
        expect(
          inBar(find.text(name)),
          index == open ? findsOneWidget : findsNothing,
        );
        expect(
          t.getSemantics(inBar(find.bySemanticsLabel(name))),
          isSemantics(isButton: true, isSelected: index == open),
        );
      }
    }
    semantics.dispose();
  });

  testWidgets('its + adds a transaction over every tab', (t) async {
    final semantics = t.ensureSemantics();
    await pumpApp(t, seed: seedCurrency);
    for (final path in _paths) {
      appRouter(t).go(path);
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('إضافة حركة'));
      await t.pumpAndSettle();
      expect(appLocation(t), '/txn/new');

      appRouter(t).pop();
      await t.pumpAndSettle();
      expect(appLocation(t), path);
    }
    semantics.dispose();
  });

  for (final lang in ['ar', 'en']) {
    for (final (width, textScale) in [
      (390.0, 1.0),
      (360.0, 1.0),
      (360.0, 2.0),
    ]) {
      testWidgets('fits: $lang, $width wide, text ×$textScale', (t) async {
        final semantics = t.ensureSemantics();
        await pumpApp(
          t,
          lang: lang,
          textScale: textScale,
          size: Size(width, 640),
          seed: seedCurrency,
        );
        for (final (index, path) in _paths.indexed) {
          appRouter(t).go(path);
          await t.pumpAndSettle();
          await expectUsable(t);

          // Drawn at a size that can be read: at least 12 of its 14 pixels.
          final name = inBar(find.text(_names(lang)[index]));
          final drawn = t.getRect(name).height;
          expect(
            drawn,
            greaterThanOrEqualTo(t.getSize(name).height * 12 / 14 / textScale),
          );
        }
        semantics.dispose();
      });
    }
  }

  testWidgets('lets taps through above it', (t) async {
    var taps = 0;
    await pumpUi(
      t,
      Scaffold(
        extendBody: true,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
        ),
        bottomNavigationBar: AppNavBar(current: 0, onTab: (_) {}, onAdd: () {}),
      ),
    );
    await t.tapAt(
      t.getRect(find.byType(AppNavBar)).topCenter + const Offset(0, 10),
    );
    expect(taps, 1);
  });
}
