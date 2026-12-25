import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/app/router.dart';
import 'package:msrofy/app/today.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/features/lock/device_auth.dart';
import 'package:msrofy/features/lock/secure_window.dart';

import 'lock_fakes.dart';
import 'test_db.dart';
import 'usable.dart';

/// Starts the whole app at [location], on a phone set to [lang] (`ar` or
/// `ar-IQ`), [brightness] and [textScale].
///
/// The database is new and filled by [seed]. Without one there is no currency,
/// so the app opens onboarding. [clock] is for tests where time goes on, in
/// place of a fixed [now]. Without [settle], it stops at the first frame.
///
/// [reopen] is the database of an earlier call in the same test, to start the
/// app again with what it saved. [auth] and [window] stand for the phone's
/// lock and the window of the app.
Future<AppDatabase> pumpApp(
  WidgetTester t, {
  AppDatabase? reopen,
  String location = '/',
  String lang = 'ar',
  Brightness brightness = Brightness.dark,
  double textScale = 1,
  Size size = const Size(390, 844),
  DateTime? now,
  DateTime Function()? clock,
  Future<void> Function(AppDatabase)? seed,
  FakeDeviceAuth? auth,
  FakeSecureWindow? window,
  bool settle = true,
}) async {
  setPhone(
    t,
    location: location,
    lang: lang,
    brightness: brightness,
    textScale: textScale,
    size: size,
  );
  final db = reopen ?? testDb();
  late final AppSettings settings;
  if (reopen == null) {
    addTearDown(db.close);
    await seed?.call(db);
    settings = await SettingsRepository(db).load();
  } else {
    await pumpWork(
      t,
      SettingsRepository(db).load().then((saved) => settings = saved),
    );
  }
  final fixed = now ?? DateTime(2026, 12, 25, 12);

  await t.pumpWidget(
    ProviderScope(
      // A second call in one test starts over instead of keeping old state.
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        nowProvider.overrideWithValue(clock ?? () => fixed),
        deviceAuthProvider.overrideWithValue(auth ?? FakeDeviceAuth()),
        secureWindowProvider.overrideWithValue(window ?? FakeSecureWindow()),
      ],
      child: const MsrofyApp(),
    ),
  );
  if (settle) await t.pumpAndSettle();
  return db;
}

/// Sets what the app reads from the phone, until the test ends.
void setPhone(
  WidgetTester t, {
  String location = '/',
  String lang = 'ar',
  Brightness brightness = Brightness.dark,
  double textScale = 1,
  Size size = const Size(390, 844),
}) {
  final [language, ...region] = lang.split('-');
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  t.platformDispatcher
    ..defaultRouteNameTestValue = location
    ..localesTestValue = [Locale(language, region.firstOrNull)]
    ..platformBrightnessTestValue = brightness
    ..textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearAllTestValues);
}

/// Finishes [work] on the database of a running app, then shows its result.
///
/// The database shares the fake clock of the test, so awaiting it without
/// pumping would never end.
Future<void> pumpWork(WidgetTester t, Future<void> work) async {
  var isDone = false;
  final watched = work.whenComplete(() => isDone = true);
  for (var i = 0; i < 100 && !isDone; i++) {
    await t.pump(const Duration(milliseconds: 1));
  }
  expect(isDone, isTrue, reason: 'The database work did not finish');
  await watched;
  await t.pumpAndSettle();
}

/// The smallest seed that gets past onboarding.
Future<void> seedCurrency(AppDatabase db) =>
    SettingsRepository(db).setCurrency(currencyByCode('IQD'));

GoRouter appRouter(WidgetTester t) =>
    ProviderScope.containerOf(t.element(find.byType(MsrofyApp)))
        .read(routerProvider);

/// The address of the page in front.
String appLocation(WidgetTester t) => appRouter(t).state.uri.toString();

/// Registers the tests every page needs: its look in both languages and
/// themes, and its use on a small phone with the largest text.
///
/// [act] opens a sheet or fills a form first. [region] is the country of the
/// phone. [auth] makes the phone's lock of each test. The images are in
/// `test/goldens`, and are made with `flutter test --update-goldens <file>`.
void screenMatrix(
  String name, {
  required String location,
  String? region,
  double height = 844,
  Future<void> Function(AppDatabase)? seed,
  Future<void> Function(WidgetTester)? act,
  FakeDeviceAuth Function()? auth,
}) {
  for (final lang in ['ar', 'en']) {
    final phone = region == null ? lang : '$lang-$region';
    for (final brightness in Brightness.values) {
      testWidgets('$name: $lang, ${brightness.name}', (t) async {
        final semantics = t.ensureSemantics();
        // Tests draw shadows as solid shapes unless told otherwise. This must
        // be set back before the test ends, not in a tear-down.
        debugDisableShadows = false;
        try {
          await pumpApp(
            t,
            location: location,
            lang: phone,
            brightness: brightness,
            size: Size(390, height),
            seed: seed,
            auth: auth?.call(),
          );
          await act?.call(t);
          await t.pumpAndSettle();
          await expectUsable(t);
          await expectLater(
            find.byType(MsrofyApp),
            matchesGoldenFile(
              Uri.file(
                '${Directory.current.path}/test/goldens/'
                '${name}_${lang}_${brightness.name}.png',
              ),
            ),
          );
        } finally {
          debugDisableShadows = true;
        }
        semantics.dispose();
      });
    }

    testWidgets('$name: $lang, small phone, text ×2', (t) async {
      final semantics = t.ensureSemantics();
      await pumpApp(
        t,
        location: location,
        lang: phone,
        textScale: 2,
        size: const Size(360, 640),
        seed: seed,
        auth: auth?.call(),
      );
      await act?.call(t);
      await t.pumpAndSettle();
      await expectUsableToTheEnd(t);
      semantics.dispose();
    });
  }
}
