import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/currency.dart';
import '../core/local_date.dart';
import '../core/money.dart';
import '../data/app_data_repository.dart';
import '../data/budget_repository.dart';
import '../data/category_repository.dart';
import '../data/db/database.dart';
import '../data/settings_repository.dart';
import '../data/txn_repository.dart';
import '../data/wallet_repository.dart';
import '../domain/budget_period.dart';
import '../domain/models.dart';
import 'today.dart';

/// The database opened before the first frame. Overridden like
/// [initialSettingsProvider].
final databaseProvider = Provider<AppDatabase>(
  (_) => throw UnimplementedError('Override databaseProvider'),
);

final walletRepositoryProvider = Provider(
  (ref) => WalletRepository(ref.watch(databaseProvider)),
);
final categoryRepositoryProvider = Provider(
  (ref) => CategoryRepository(ref.watch(databaseProvider)),
);
final txnRepositoryProvider = Provider(
  (ref) =>
      TxnRepository(ref.watch(databaseProvider), now: ref.watch(nowProvider)),
);
final budgetRepositoryProvider = Provider(
  (ref) => BudgetRepository(ref.watch(databaseProvider)),
);
final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);
final appDataRepositoryProvider = Provider(
  (ref) => AppDataRepository(ref.watch(databaseProvider)),
);

/// Every wallet, archived ones included.
final walletsProvider = StreamProvider<List<Wallet>>(
  (ref) => ref.watch(walletRepositoryProvider).watchAll(),
);

/// The balance of each wallet by its id.
final balancesProvider = StreamProvider<Map<String, int>>(
  (ref) => ref.watch(walletRepositoryProvider).watchBalances(),
);

/// Every category, archived ones included.
final categoriesProvider = StreamProvider<List<TxnCategory>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

/// Every budget, those of archived categories included.
final budgetsProvider = StreamProvider<List<Budget>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchAll(),
);

/// All days the budgets are for now: a calendar month, or what the user chose.
final budgetDaysProvider = Provider<DateRange>(
  (ref) => budgetDays(
    ref.watch(currentSettingsProvider.select((s) => s.budgetPeriod)),
    ref.watch(todayProvider),
  ),
);

/// [budgetDaysProvider] up to today. A later day, possible after the phone's
/// clock was moved back, does not count until it comes.
final periodToDateProvider = Provider<DateRange>(
  (ref) =>
      DateRange(ref.watch(budgetDaysProvider).start, ref.watch(todayProvider)),
);

/// Picks the words for [budgetDaysProvider] in the translations: "this month"
/// is wrong once the user has chosen the days.
final periodWordProvider = Provider<String>(
  (ref) => ref.watch(
    currentSettingsProvider.select(
      (s) => s.budgetPeriod == null ? 'month' : 'custom',
    ),
  ),
);

/// What was spent on each day of the period up to today.
final periodSpentByDayProvider = StreamProvider<Map<LocalDate, int>>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchSpentByDay(ref.watch(periodToDateProvider)),
);

/// What was spent in the period up to today, by the id of the category.
final periodSpentByCategoryProvider = StreamProvider<Map<String, int>>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchSpentByCategory(ref.watch(periodToDateProvider)),
);

/// The settings read before the first frame. Overridden in `main` and tests.
final initialSettingsProvider = Provider<AppSettings>(
  (_) => throw UnimplementedError('Override initialSettingsProvider'),
);

final settingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// The latest settings, available at once. The last ones known are kept when
/// they cannot be read.
///
/// Only the value is watched: rebuilding for an error makes Drift run the
/// failed query again, which would repeat without end and freeze the app.
final currentSettingsProvider = Provider<AppSettings>(
  (ref) =>
      ref.watch(settingsProvider.select((settings) => settings.value)) ??
      ref.watch(initialSettingsProvider),
);

/// Whether no amount is saved yet. Afterwards the currency is fixed.
final canChangeCurrencyProvider = StreamProvider.autoDispose<bool>(
  (ref) => ref.watch(settingsRepositoryProvider).watchCanChangeCurrency(),
);

/// How much the user has saved, counted again each time it is asked for.
final dataCountsProvider = FutureProvider.autoDispose<DataCounts>(
  (ref) => ref.watch(appDataRepositoryProvider).counts(),
);

/// The version of the installed app: "1.0.0".
final appVersionProvider = FutureProvider.autoDispose<String>(
  (_) async => (await PackageInfo.fromPlatform()).version,
);

/// What has been chosen in onboarding. Nothing is saved before its last step.
@immutable
final class OnboardingDraft {
  const OnboardingDraft({
    this.currency,
    this.walletName,
    this.walletBalance = 0,
    this.walletColor = WalletColor.lime,
  });

  final Currency? currency;

  /// Null until typed: the suggested name depends on the language.
  final String? walletName;
  final int walletBalance;
  final WalletColor walletColor;

  OnboardingDraft copyWith({
    Currency? Function()? currency,
    String? Function()? walletName,
    int? walletBalance,
    WalletColor? walletColor,
  }) => OnboardingDraft(
    currency: currency == null ? this.currency : currency(),
    walletName: walletName == null ? this.walletName : walletName(),
    walletBalance: walletBalance ?? this.walletBalance,
    walletColor: walletColor ?? this.walletColor,
  );
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftNotifier, OnboardingDraft>(
      OnboardingDraftNotifier.new,
    );

class OnboardingDraftNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() {
    // Starts over once onboarding is finished, and when all data is deleted.
    ref.watch(currentSettingsProvider.select((s) => s.currencyCode));
    return const OnboardingDraft();
  }

  void update(OnboardingDraft Function(OnboardingDraft) change) =>
      state = change(state);

  /// Keeps the balance as it was typed: 150,000 stays 150,000 in a currency
  /// with other decimals. It goes back to 0 when it cannot be written there.
  void selectCurrency(Currency currency) {
    final balance = rescaleMinor(
      state.walletBalance,
      from: state.currency?.decimals ?? currency.decimals,
      to: currency.decimals,
    );
    state = state.copyWith(
      currency: () => currency,
      walletBalance: balance ?? 0,
    );
  }
}

/// The saved currency, or else the one chosen in onboarding.
final activeCurrencyProvider = Provider<({String code, int decimals})?>((ref) {
  final (code, decimals) = ref.watch(
    currentSettingsProvider.select((s) => (s.currencyCode, s.currencyDecimals)),
  );
  if (code != null) return (code: code, decimals: decimals);

  final draft = ref.watch(onboardingDraftProvider.select((d) => d.currency));
  return draft == null ? null : (code: draft.code, decimals: draft.decimals);
});
