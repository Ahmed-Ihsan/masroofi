import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:msrofy/app/providers.dart';
import 'package:msrofy/app/today.dart';
import 'package:msrofy/core/currency.dart';
import 'package:msrofy/core/l10n/app_localizations.dart';
import 'package:msrofy/core/theme/app_theme.dart';
import 'package:msrofy/data/db/database.dart';
import 'package:msrofy/data/settings_repository.dart';
import 'package:msrofy/domain/models.dart';

import 'test_db.dart';

const iqdSettings = AppSettings(currencyCode: 'IQD');

/// Shows [child] with the app's theme, strings and providers, over a new
/// database filled by [seed]. There is no router.
Future<AppDatabase> pumpUi(
  WidgetTester t,
  Widget child, {
  String lang = 'ar',
  Brightness brightness = Brightness.dark,
  double textScale = 1,
  DateTime? now,
  AppSettings settings = iqdSettings,
  Future<void> Function(AppDatabase)? seed,
}) async {
  final db = testDb();
  addTearDown(db.close);
  await _save(settings, SettingsRepository(db));
  await seed?.call(db);
  final clock = now ?? DateTime(2026, 12, 25, 12);

  await t.pumpWidget(
    ProviderScope(
      // A second call in one test starts over instead of keeping old state.
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(settings),
        nowProvider.overrideWithValue(() => clock),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme(brightness),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await t.pumpAndSettle();
  return db;
}

Future<void> _save(AppSettings settings, SettingsRepository repository) async {
  final code = settings.currencyCode;
  if (code != null) {
    final known = currencyByCode(code);
    await repository.setCurrency(
      Currency(
        code,
        known.nameAr,
        known.nameEn,
        known.symbolAr,
        settings.currencyDecimals,
      ),
    );
  }
  await repository.update((_) => settings);
}
