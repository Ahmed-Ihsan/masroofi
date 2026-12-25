import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../data/txn_repository.dart';
import '../../domain/models.dart';
import '../../domain/txn_grouping.dart';

final _spentByWalletProvider = StreamProvider<Map<String, int>>(
  (ref) => ref
      .watch(txnRepositoryProvider)
      .watchSpentByWallet(ref.watch(monthToDateProvider)),
);

final _walletTotalsProvider = StreamProvider.autoDispose
    .family<FlowTotals, String>(
      (ref, id) => ref
          .watch(txnRepositoryProvider)
          .watchTotals(ref.watch(monthToDateProvider), walletId: id),
    );

final _walletTxnsProvider = StreamProvider.autoDispose
    .family<List<Txn>, String>(
      (ref, id) => ref.watch(txnRepositoryProvider).watch(walletId: id),
    );

/// Whether money ever left or reached the wallet.
final _walletHasTxnsProvider = StreamProvider.autoDispose.family<bool, String>(
  (ref, id) => ref
      .watch(txnRepositoryProvider)
      .watch(walletId: id, limit: 1)
      .map((txns) => txns.isNotEmpty),
);

/// A wallet with what is in it and what was spent from it this month.
@immutable
final class WalletSummary {
  const WalletSummary({
    required this.wallet,
    required this.balance,
    required this.spent,
  });

  final Wallet wallet;
  final int balance;
  final int spent;
}

/// Every wallet, in the user's order.
@immutable
final class WalletsData {
  const WalletsData({required this.active, required this.archived});

  final List<WalletSummary> active;
  final List<WalletSummary> archived;

  /// Without archived wallets.
  int get total => active.fold(0, (sum, summary) => sum + summary.balance);
}

/// Loading until every part is read. Watched from the page and not from a
/// provider, for the reason given at `watchHome`.
AsyncValue<WalletsData> watchWallets(WidgetRef ref) {
  final wallets = ref.watch(walletsProvider);
  final balances = ref.watch(balancesProvider);
  final spent = ref.watch(_spentByWalletProvider);
  if (_unread([wallets, balances, spent]) case final unread?) {
    return unread.cast();
  }

  final summaries = [
    for (final wallet in wallets.requireValue)
      WalletSummary(
        wallet: wallet,
        balance: _balanceOf(wallet, balances.requireValue),
        spent: spent.requireValue[wallet.id] ?? 0,
      ),
  ];
  return AsyncData(
    WalletsData(
      active: summaries.where((s) => !s.wallet.archived).toList(),
      archived: summaries.where((s) => s.wallet.archived).toList(),
    ),
  );
}

/// Reads everything again after an error.
void retryWallets(WidgetRef ref) => ref
  ..invalidate(walletsProvider)
  ..invalidate(balancesProvider)
  ..invalidate(_spentByWalletProvider);

/// Everything the page of one wallet shows.
@immutable
final class WalletDetails {
  const WalletDetails({
    required this.summary,
    required this.totals,
    required this.groups,
    required this.canTransfer,
  });

  final WalletSummary summary;

  /// This month, transfers included.
  final FlowTotals totals;

  /// All of its transactions by day, newest first.
  final List<TxnGroup> groups;

  /// Whether it is active, and so is another one.
  final bool canTransfer;
}

/// Null when there is no such wallet. See [watchWallets].
AsyncValue<WalletDetails?> watchWalletDetails(WidgetRef ref, String id) {
  final wallets = watchWallets(ref);
  final totals = ref.watch(_walletTotalsProvider(id));
  final txns = ref.watch(_walletTxnsProvider(id));
  if (_unread([wallets, totals, txns]) case final unread?) return unread.cast();

  final WalletsData(:active, :archived) = wallets.requireValue;
  final summary = [
    ...active,
    ...archived,
  ].where((s) => s.wallet.id == id).firstOrNull;
  if (summary == null) return const AsyncData(null);
  final weekStart = ref.watch(
    currentSettingsProvider.select((s) => s.weekStart),
  );
  return AsyncData(
    WalletDetails(
      summary: summary,
      totals: totals.requireValue,
      groups: groupTxns(txns.requireValue, GroupBy.day, weekStart),
      canTransfer: !summary.wallet.archived && active.length > 1,
    ),
  );
}

void retryWalletDetails(WidgetRef ref, String id) {
  retryWallets(ref);
  ref
    ..invalidate(_walletTotalsProvider(id))
    ..invalidate(_walletTxnsProvider(id));
}

/// What the form of a saved wallet needs to know about it.
@immutable
final class WalletFormData {
  const WalletFormData({
    required this.wallet,
    required this.balance,
    required this.hasTxns,
    required this.isLastActive,
  });

  final Wallet wallet;

  /// The current one, not that before the first transaction.
  final int balance;
  final bool hasTxns;
  final bool isLastActive;
}

/// Null when there is no such wallet. See [watchWallets].
AsyncValue<WalletFormData?> watchWalletForm(WidgetRef ref, String id) {
  final wallets = ref.watch(walletsProvider);
  final balances = ref.watch(balancesProvider);
  final hasTxns = ref.watch(_walletHasTxnsProvider(id));
  if (_unread([wallets, balances, hasTxns]) case final unread?) {
    return unread.cast();
  }

  final all = wallets.requireValue;
  final wallet = all.where((w) => w.id == id).firstOrNull;
  if (wallet == null) return const AsyncData(null);
  return AsyncData(
    WalletFormData(
      wallet: wallet,
      balance: _balanceOf(wallet, balances.requireValue),
      hasTxns: hasTxns.requireValue,
      isLastActive:
          !wallet.archived && all.where((w) => !w.archived).length == 1,
    ),
  );
}

void retryWalletForm(WidgetRef ref, String id) => ref
  ..invalidate(walletsProvider)
  ..invalidate(balancesProvider)
  ..invalidate(_walletHasTxnsProvider(id));

/// A new wallet may arrive a moment before its balance.
int _balanceOf(Wallet wallet, Map<String, int> balances) =>
    balances[wallet.id] ?? wallet.openingBalance;

/// The first error, or loading while a part is missing. Null once all are read.
_Unread? _unread(List<AsyncValue<Object?>> parts) {
  for (final part in parts) {
    if (part.hasError) return _Unread(part.error, part.stackTrace);
  }
  return parts.every((part) => part.hasValue) ? null : const _Unread();
}

final class _Unread {
  const _Unread([this.error, this.stack]);

  final Object? error;
  final StackTrace? stack;

  AsyncValue<T> cast<T>() => switch (error) {
    null => const AsyncLoading(),
    final error => AsyncError(error, stack ?? StackTrace.empty),
  };
}
