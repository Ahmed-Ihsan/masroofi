import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/ui/app_icon.dart';

import '../support/pump_widget.dart';

void main() {
  Future<bool> isMirrored(WidgetTester tester, String key, String lang) async {
    await pumpUi(tester, Center(child: AppIcon(key)), lang: lang);
    final box = tester.renderObject<RenderBox>(find.byType(SvgPicture));
    return box.localToGlobal(const Offset(10, 0)).dx <
        box.localToGlobal(Offset.zero).dx;
  }

  testWidgets('only direction arrows are mirrored, and only in English', (
    tester,
  ) async {
    expect(await isMirrored(tester, 'back', 'ar'), isFalse);
    expect(await isMirrored(tester, 'fwd', 'ar'), isFalse);
    expect(await isMirrored(tester, 'back', 'en'), isTrue);
    expect(await isMirrored(tester, 'fwd', 'en'), isTrue);
    expect(await isMirrored(tester, 'del', 'en'), isFalse);
    expect(await isMirrored(tester, 'up', 'en'), isFalse);
  });

  testWidgets('an icon keeps its size when text is enlarged', (tester) async {
    await pumpUi(
      tester,
      const Center(child: AppIcon('cart', size: 30)),
      textScale: 2,
    );
    expect(tester.getSize(find.byType(AppIcon)), const Size.square(30));
  });

  testWidgets('an unknown icon is an error', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: AppIcon('nope'),
      ),
    );
    expect(tester.takeException(), isArgumentError);
  });
}
