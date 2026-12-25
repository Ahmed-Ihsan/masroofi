import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../features/activity/activity_screen.dart';
import '../features/budgets/budgets_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/currency_screen.dart';
import '../features/onboarding/first_budget_screen.dart';
import '../features/onboarding/first_wallet_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/txn_form/txn_form_screen.dart';
import '../features/wallets/wallet_details_screen.dart';
import '../features/wallets/wallet_form_screen.dart';
import '../features/wallets/wallets_screen.dart';
import '../ui/app_nav_bar.dart';
import '../ui/toast.dart';
import 'providers.dart';

final routerProvider = Provider<GoRouter>(buildRouter);

/// The addresses of the app. Until a currency is saved, only onboarding opens.
///
/// The settings are listened to, not watched: a new router would lose the open
/// pages.
GoRouter buildRouter(Ref ref) {
  final hasCurrency = ValueNotifier(false);
  ref.listen(
    currentSettingsProvider.select((s) => s.currencyCode != null),
    (_, saved) => hasCurrency.value = saved,
    fireImmediately: true,
  );

  final router = GoRouter(
    refreshListenable: hasCurrency,
    redirect: (_, state) {
      final path = state.uri.path;
      final isOnboarding = path == '/welcome' || path.startsWith('/welcome/');
      if (hasCurrency.value) return isOnboarding ? '/' : null;
      return isOnboarding ? null : '/welcome';
    },
    onException: (_, _, router) => router.go('/'),
    observers: [_ToastDismisser()],
    routes: [
      StatefulShellRoute.indexedStack(
        // Opening a tab for the first time is not a page over the others.
        notifyRootObserver: false,
        builder: (_, _, shell) => _TabShell(shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/activity',
                builder: (_, _) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallets',
                builder: (_, _) => const WalletsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/welcome',
        builder: (_, _) => const WelcomeScreen(),
        routes: [
          GoRoute(path: 'currency', builder: (_, _) => const CurrencyScreen()),
          GoRoute(path: 'wallet', builder: (_, _) => const FirstWalletScreen()),
          GoRoute(path: 'budget', builder: (_, _) => const FirstBudgetScreen()),
        ],
      ),
      // Fixed addresses come before the ones with an id, which match anything.
      GoRoute(
        path: '/wallets/new',
        builder: (_, _) => const WalletFormScreen(),
      ),
      GoRoute(
        path: '/wallets/:id',
        builder: (_, state) => WalletDetailsScreen(state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/wallets/:id/edit',
        builder: (_, state) => WalletFormScreen(id: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/txn/new',
        builder: (_, state) => TxnFormScreen(
          type: TxnType.values.asNameMap()[state.uri.queryParameters['type']],
          walletId: state.uri.queryParameters['wallet'],
        ),
      ),
      GoRoute(
        path: '/txn/:id',
        builder: (_, state) => TxnFormScreen(id: state.pathParameters['id']),
      ),
      GoRoute(path: '/budgets', builder: (_, _) => const BudgetsScreen()),
      GoRoute(path: '/categories', builder: (_, _) => const CategoriesScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    hasCurrency.dispose();
  });
  return router;
}

/// The four tabs, which keep their state, above the bottom bar.
class _TabShell extends StatelessWidget {
  const _TabShell(this.shell);

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: shell,
    bottomNavigationBar: AppNavBar(
      current: shell.currentIndex,
      onTab: shell.goBranch,
      onAdd: () => context.push<void>('/txn/new'),
    ),
  );
}

/// A toast is above every page, so it would cover the one that opens. It stays
/// when a page closes, to report what was done there.
class _ToastDismisser extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      dismissToast();
}
