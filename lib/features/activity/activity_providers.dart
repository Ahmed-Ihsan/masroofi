import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/models.dart';
import '../../domain/txn_filter.dart';
import '../../domain/txn_grouping.dart';

final activityFilterProvider =
    NotifierProvider<ActivityFilterNotifier, TxnFilter>(
      ActivityFilterNotifier.new,
    );

/// What the activity page is searched for and filtered by.
class ActivityFilterNotifier extends Notifier<TxnFilter> {
  @override
  TxnFilter build() {
    // Starts over when all data is deleted: its categories and wallets are
    // gone, so nothing would match them.
    ref.watch(currentSettingsProvider.select((s) => s.currencyCode));
    return const TxnFilter();
  }

  void set(TxnFilter filter) => state = filter;

  /// Clears the search too.
  void clear() => state = const TxnFilter();
}

final _txnsProvider = StreamProvider<List<Txn>>(
  (ref) => ref.watch(txnRepositoryProvider).watch(),
);

/// Everything the activity page shows.
@immutable
final class ActivityData {
  const ActivityData({
    required this.hasTxns,
    required this.groups,
    required this.categories,
    required this.wallets,
  });

  /// Whether there are any transactions, before the filter.
  final bool hasTxns;

  /// Those that match the filter, newest first.
  final List<TxnGroup> groups;

  /// To filter by, archived ones included.
  final List<TxnCategory> categories;
  final List<Wallet> wallets;
}

/// Loading until every part is read. Watched from the page and not from a
/// provider, for the reason given at `watchHome`.
AsyncValue<ActivityData> watchActivity(
  WidgetRef ref,
  GroupBy by,
  AppLocalizations l,
) {
  final txns = ref.watch(_txnsProvider);
  final categories = ref.watch(categoriesProvider);
  final wallets = ref.watch(walletsProvider);

  final parts = [txns, categories, wallets];
  for (final part in parts) {
    if (part.hasError) return AsyncError(part.error!, part.stackTrace!);
  }
  if (!parts.every((part) => part.hasValue)) return const AsyncLoading();

  final names = {
    for (final category in categories.requireValue)
      category.id: categoryName(category, l),
  };
  final found = applyFilter(
    txns.requireValue,
    ref.watch(activityFilterProvider),
    // A category may arrive a moment after its first transaction.
    categoryName: (id) => names[id] ?? '',
  );
  final weekStart = ref.watch(
    currentSettingsProvider.select((s) => s.weekStart),
  );
  return AsyncData(
    ActivityData(
      hasTxns: txns.requireValue.isNotEmpty,
      groups: groupTxns(found, by, weekStart),
      categories: categories.requireValue,
      wallets: wallets.requireValue,
    ),
  );
}

/// Reads everything again after an error.
void retryActivity(WidgetRef ref) => ref
  ..invalidate(_txnsProvider)
  ..invalidate(categoriesProvider)
  ..invalidate(walletsProvider);
