import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../domain/models.dart';
import '../features/lock/lock_controller.dart';
import '../features/lock/lock_overlay.dart';
import 'providers.dart';
import 'router.dart';

/// The languages of the app. The first one is for phones in any other
/// language.
const appLocales = [Locale('en'), Locale('ar')];

class MsrofyApp extends ConsumerStatefulWidget {
  const MsrofyApp({super.key});

  @override
  ConsumerState<MsrofyApp> createState() => _MsrofyAppState();
}

class _MsrofyAppState extends ConsumerState<MsrofyApp> {
  late final _backButton = LockBackButtonDispatcher(
    () => ref.read(lockProvider),
  );

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final (language, theme) = ref.watch(
      currentSettingsProvider.select((s) => (s.language, s.theme)),
    );
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      backButtonDispatcher: _backButton,
      builder: (_, pages) => LockOverlay(
        navigator: router.routerDelegate.navigatorKey,
        child: pages!,
      ),
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: switch (theme) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      locale: language == null ? null : Locale(language),
      supportedLocales: appLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
