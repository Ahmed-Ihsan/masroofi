import 'dart:io';
import 'dart:typed_data';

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
    final styles = _read('$_main/res/values/styles.xml');
    const parent = 'parent="Theme.AppCompat.DayNight.NoActionBar"';
    expect(styles, contains('name="LaunchTheme" $parent'));
    expect(styles, contains('name="NormalTheme" $parent'));
    expect(_read('$_main/res/values/colors.xml'), contains('#EFF2E9'));
    expect(_read('$_main/res/values-night/colors.xml'), contains('#141612'));
  });

  // Android tints the focused view after a key press, and all pages are one
  // view: the whole app turned darker with a keyboard, and stayed so.
  test('a key press does not tint the whole app', () {
    final styles = _read('$_main/res/values/styles.xml');
    final normal = styles.substring(styles.indexOf('name="NormalTheme"'));
    expect(normal, contains('name="android:defaultFocusHighlightEnabled"'));
  });

  test('the launcher icon is adaptive, with a layer for themed icons', () {
    final icon = _read('$_main/res/mipmap-anydpi-v26/ic_launcher.xml');
    expect(manifest, contains('android:icon="@mipmap/ic_launcher"'));
    expect(
      icon,
      contains('<background android:drawable="@color/ic_launcher_background"'),
    );
    for (final layer in ['foreground', 'monochrome']) {
      expect(
        icon,
        contains('<$layer android:drawable="@drawable/ic_launcher_$layer"'),
      );
      expect(
        _read('$_main/res/drawable/ic_launcher_$layer.xml'),
        contains('<vector'),
      );
    }
    expect(
      _read('$_main/res/values/colors.xml'),
      contains('name="ic_launcher_background">#C2F03C<'),
    );
  });

  test('Android 7 has a launcher icon in every density', () {
    for (final (density, size) in [
      ('mdpi', 48),
      ('hdpi', 72),
      ('xhdpi', 96),
      ('xxhdpi', 144),
      ('xxxhdpi', 192),
    ]) {
      final png = File('$_main/res/mipmap-$density/ic_launcher.png')
          .readAsBytesSync();
      final header = ByteData.sublistView(png, 16, 24);
      expect((header.getUint32(0), header.getUint32(4)), (size, size));
    }
  });

  test('the start screen shows the logo on the icon background', () {
    final before12 = _read('$_main/res/drawable/launch_background.xml');
    expect(before12, contains('@color/ic_launcher_background'));
    expect(before12, contains('@drawable/ic_launcher_foreground'));

    final from12 = _read('$_main/res/values-v31/styles.xml');
    expect(
      from12,
      contains(
        'name="android:windowSplashScreenBackground">'
        '@color/ic_launcher_background<',
      ),
    );
    expect(
      from12,
      contains(
        'name="android:windowSplashScreenAnimatedIcon">'
        '@drawable/ic_launcher_foreground<',
      ),
    );
    // Android prefers -night over -v31, so these would hide the start screen
    // of Android 12 in the dark theme.
    expect(File('$_main/res/values-night/styles.xml').existsSync(), isFalse);
  });

  test('app name is localized', () {
    expect(manifest, contains('android:label="@string/app_name"'));
    expect(_read('$_main/res/values/strings.xml'), contains('>Msrofy<'));
    expect(_read('$_main/res/values-ar/strings.xml'), contains('>مصروفي<'));
  });
}
