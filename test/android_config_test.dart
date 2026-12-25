import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:msrofy/features/lock/secure_window.dart';

const _main = 'android/app/src/main';

/// A missing file reads as empty, so the test fails on its expectation.
String _read(String path) {
  final file = File(path);
  return file.existsSync() ? file.readAsStringSync() : '';
}

/// The body of `<tag>…</tag>` in [xml], or empty when the tag is absent.
String _section(String xml, String tag) =>
    RegExp('<$tag>(.*?)</$tag>', dotAll: true).firstMatch(xml)?.group(1) ?? '';

void main() {
  final gradle = _read('android/app/build.gradle.kts');
  final manifest = _read('$_main/AndroidManifest.xml');
  final rules = _read('$_main/res/xml/data_extraction_rules.xml');

  test('application id is com.msrofy.app', () {
    expect(gradle, contains('applicationId = "com.msrofy.app"'));
    expect(gradle, contains('namespace = "com.msrofy.app"'));
  });

  test('SDK levels are pinned', () {
    expect(gradle, contains('minSdk = 24'));
    expect(gradle, contains('compileSdk = 36'));
    expect(gradle, contains('targetSdk = 36'));
  });

  test('main manifest has no internet permission and disables backup', () {
    expect(manifest, isNot(contains('android.permission.INTERNET')));
    expect(manifest, contains('android:allowBackup="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
    expect(manifest, contains('android.permission.USE_BIOMETRIC'));
  });

  test('extraction rules exclude cloud backup and device transfer', () {
    for (final tag in ['cloud-backup', 'device-transfer']) {
      final section = _section(rules, tag);
      for (final domain in [
        'root',
        'file',
        'database',
        'sharedpref',
        'external',
      ]) {
        expect(
          section,
          contains('<exclude domain="$domain"'),
          reason: '$tag must exclude $domain',
        );
      }
    }
  });

  // The manifest resolves ".MainActivity" against the namespace, so a
  // mismatched package still builds but crashes on launch.
  test('MainActivity matches the namespace and supports local_auth', () {
    final activity = _read('$_main/kotlin/com/msrofy/app/MainActivity.kt');
    expect(activity, contains('package com.msrofy.app\n'));
    expect(
      activity,
      contains('class MainActivity : FlutterFragmentActivity()'),
    );
    expect(Directory('$_main/kotlin/com/msrofy/msrofy').existsSync(), isFalse);
  });

  // A channel with another name on one side fails only on a phone.
  test('MainActivity hides the window on the channel the app calls', () {
    final activity = _read('$_main/kotlin/com/msrofy/app/MainActivity.kt');
    expect(activity, contains('"${ChannelSecureWindow.channel.name}"'));
    expect(activity, contains('"setSecure"'));
    expect(activity, contains('super.configureFlutterEngine('));
    expect(
      activity,
      contains('addFlags(WindowManager.LayoutParams.FLAG_SECURE'),
    );
    expect(
      activity,
      contains('clearFlags(WindowManager.LayoutParams.FLAG_SECURE'),
    );
  });

  test('window themes use AppCompat with the app background', () {
    for (final (qualifier, color) in [
      ('values', '#EFF2E9'),
      ('values-night', '#141612'),
    ]) {
      final styles = _read('$_main/res/$qualifier/styles.xml');
      const parent = 'parent="Theme.AppCompat.DayNight.NoActionBar"';
      expect(styles, contains('name="LaunchTheme" $parent'));
      expect(styles, contains('name="NormalTheme" $parent'));
      expect(_read('$_main/res/$qualifier/colors.xml'), contains(color));
    }
  });

  test('app name is localized', () {
    expect(manifest, contains('android:label="@string/app_name"'));
    expect(_read('$_main/res/values/strings.xml'), contains('>Msrofy<'));
    expect(_read('$_main/res/values-ar/strings.xml'), contains('>مصروفي<'));
  });
}
