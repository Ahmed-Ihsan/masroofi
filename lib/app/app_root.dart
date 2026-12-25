import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/l10n/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../data/db/database.dart';
import '../data/settings_repository.dart';
import '../domain/models.dart';
import '../features/lock/secure_window.dart';
import '../ui/app_button.dart';
import '../ui/app_screen.dart';
import 'app.dart';
import 'providers.dart';

/// What must be there before the first page.
typedef AppData = ({AppDatabase db, AppSettings settings});

/// Opens the database and reads the settings. Null when that fails; the file
/// is never deleted or replaced.
Future<AppData?> openAppData(AppDatabase Function() open) async {
  final db = open();
  try {
    final settings = await SettingsRepository(db).load();
    // Before the first frame, so that it is never in the recent apps.
    if (settings.lockEnabled) await const ChannelSecureWindow().setSecure(true);
    return (db: db, settings: settings);
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'msrofy',
        context: ErrorDescription('while opening the database'),
      ),
    );
    // Not awaited: closing what never opened may fail too, or never finish.
    unawaited(db.close().catchError((_) {}));
    return null;
  }
}

/// The app over [data], or an error page with a button that calls [retry] when
/// there is none.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key, required this.data, required this.retry});

  final AppData? data;
  final Future<AppData?> Function() retry;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late AppData? _data = widget.data;
  bool _isRetrying = false;

  Future<void> _retry() async {
    setState(() => _isRetrying = true);
    final data = await widget.retry();
    if (!mounted) return;
    setState(() {
      _data = data;
      _isRetrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) return _OpenFailedApp(_isRetrying ? null : _retry);
    return ProviderScope(
      // Database errors are shown at once instead of being retried silently.
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(data.db),
        initialSettingsProvider.overrideWithValue(data.settings),
      ],
      child: const MsrofyApp(),
    );
  }
}

/// Follows the phone's language and theme, as the saved ones are unknown.
class _OpenFailedApp extends StatelessWidget {
  const _OpenFailedApp(this.onRetry);

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => context.l10n.appName,
    theme: appTheme(Brightness.light),
    darkTheme: appTheme(Brightness.dark),
    supportedLocales: appLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => AppScreen(
        slivers: [
          SliverToBoxAdapter(
            child: Semantics(
              header: true,
              child: Text(
                context.l10n.openFailedTitle,
                style: appText(28, 38, FontWeight.w600),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Text(
              context.l10n.openFailedBody,
              style: appText(16, 26, FontWeight.w400, context.tokens.ink2),
            ),
          ),
        ],
        bottom: AppButton(context.l10n.retry, onRetry),
      ),
    ),
  );
}
