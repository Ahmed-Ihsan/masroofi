import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/core/theme/font_license.dart';

void main() {
  test('the app font is bundled in the four design weights', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final family = manifest.cast<Map<String, dynamic>>().singleWhere(
      (entry) => entry['family'] == 'IBMPlexSansArabic',
    );
    final weights = [
      for (final font in family['fonts'] as List) (font as Map)['weight'],
    ];
    expect(weights, [400, 500, 600, 700]);
  });

  test('the font license is listed in the license registry', () async {
    registerFontLicense();
    final entries = await LicenseRegistry.licenses
        .where((entry) => entry.packages.contains('IBM Plex Sans Arabic'))
        .toList();
    expect(entries, hasLength(1));
    expect(
      entries.single.paragraphs.map((p) => p.text).join('\n'),
      contains('SIL Open Font License'),
    );
  });
}
