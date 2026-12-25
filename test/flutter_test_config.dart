import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/app/startup.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Prepares the app as `main` does, and loads the bundled font so text is laid
/// out and drawn with the real glyphs instead of the test placeholder font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader('IBMPlexSansArabic');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(
      rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'),
    );
  }
  await loader.load();
  // The icons of the date picker.
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  // The version of the mockups, whatever the real one is.
  PackageInfo.setMockInitialValues(
    appName: 'مصروفي',
    packageName: 'com.msrofy.app',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  await initApp();
  await testMain();
}
