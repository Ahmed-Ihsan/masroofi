import 'dart:io';

import 'package:drift/drift.dart'
    show DatabaseConnection, LazyDatabase, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/app.dart';
import 'package:msrofy/app/app_root.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';
import 'package:msrofy/ui/app_screen.dart';

import '../support/pump_app.dart';
import '../support/test_db.dart';
import '../support/usable.dart';

void main() {
  BuildContext page(WidgetTester t) => t.element(find.byType(AppScreen));

  group('language', () {
    for (final (phone, language, direction, title) in [
      ('fr', 'en', TextDirection.ltr, 'Msrofy'),
      ('en-US', 'en', TextDirection.ltr, 'Msrofy'),
      ('ar-IQ', 'ar', TextDirection.rtl, 'مصروفي'),
    ]) {
      testWidgets('is $language on a phone set to $phone', (t) async {
        await pumpApp(t, lang: phone);
        expect(Localizations.localeOf(page(t)).languageCode, language);
        expect(Directionality.of(page(t)), direction);
        expect(t.widget<Title>(find.byType(Title)).title, title);
      });
    }

    testWidgets('turns the page around as soon as it is changed', (t) async {
      final db = await pumpApp(t, lang: 'ar');
      expect(Directionality.of(page(t)), TextDirection.rtl);

      await pumpWork(
        t,
        SettingsRepository(db).update((s) => s.copyWith(language: () => 'en')),
      );
      expect(Directionality.of(page(t)), TextDirection.ltr);
    });
  });

  group('theme', () {
    testWidgets('is the saved one from the first frame', (t) async {
      setPhone(t, brightness: Brightness.light);
      final db = testDb();
      addTearDown(db.close);
      await SettingsRepository(db)
          .update((s) => s.copyWith(theme: AppThemeMode.dark));
      final data = await openAppData(() => db);

      await t.pumpWidget(AppRoot(data: data, retry: () async => null));
      final firstFrame = Theme.of(page(t)).brightness;
      await t.pumpAndSettle();
      expect(firstFrame, Brightness.dark);
    });

    for (final brightness in Brightness.values) {
      testWidgets('follows a ${brightness.name} phone', (t) async {
        await pumpApp(t, brightness: brightness);
        expect(Theme.of(page(t)).brightness, brightness);
      });
    }
  });

  group('when the database cannot be opened', () {
    // A retry opens another database on purpose.
    setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
    tearDown(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

    AppDatabase broken() => AppDatabase(
      DatabaseConnection(LazyDatabase(() => throw StateError('disk full'))),
    );

    testWidgets('shows an error until a retry succeeds', (t) async {
      setPhone(t);
      final db = testDb();
      addTearDown(db.close);
      final attempts = [broken, broken, () => db].iterator;
      Future<AppData?> open() {
        attempts.moveNext();
        return openAppData(attempts.current);
      }

      final data = await open();
      expect(t.takeException(), isStateError);
      await t.pumpWidget(AppRoot(data: data, retry: open));
      await t.pumpAndSettle();
      expect(find.byType(MsrofyApp), findsNothing);
      expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);

      await t.tap(find.text('إعادة المحاولة'));
      await t.pumpAndSettle();
      expect(t.takeException(), isStateError);
      expect(find.text('تعذّر فتح بياناتك'), findsOneWidget);

      await t.tap(find.text('إعادة المحاولة'));
      await t.pumpAndSettle();
      expect(find.byType(MsrofyApp), findsOneWidget);
      expect(find.text('تعذّر فتح بياناتك'), findsNothing);
    });

    for (final lang in ['ar', 'en']) {
      testWidgets('the error fits a small phone, $lang', (t) async {
        final semantics = t.ensureSemantics();
        setPhone(t, lang: lang, textScale: 2, size: const Size(360, 640));
        await t.pumpWidget(AppRoot(data: null, retry: () async => null));
        await t.pumpAndSettle();
        await expectUsableToTheEnd(t);
        semantics.dispose();
      });
    }

    test('leaves a damaged file as it is', () async {
      final folder = Directory.systemTemp.createTempSync('msrofy');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/msrofy.sqlite')
        ..writeAsStringSync('not a database, ' * 100);
      final before = file.readAsBytesSync();

      final errors = <Object>[];
      final onError = FlutterError.onError;
      FlutterError.onError = (details) => errors.add(details.exception);
      addTearDown(() => FlutterError.onError = onError);

      expect(
        await openAppData(() => AppDatabase(NativeDatabase(file))),
        isNull,
      );
      expect(errors, hasLength(1));
      expect(file.readAsBytesSync(), before);
    });
  });
}
