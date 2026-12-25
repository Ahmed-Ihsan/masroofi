import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the domain layer imports neither Flutter nor Drift', () {
    final files = Directory('lib/domain')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    expect(files, isNotEmpty);
    for (final file in files) {
      expect(
        file.readAsStringSync(),
        isNot(matches(RegExp('package:(flutter|drift|material_ui)|dart:ui'))),
        reason: file.path,
      );
    }
  });
}
