import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/local_date.dart';
import '../../core/money.dart';
import '../../domain/models.dart';

/// What the form is opened with, read once: later changes to the data must not
/// reset what has been typed.
final class TxnFormData {
  const TxnFormData({
    required this.original,
    required this.defaultWalletId,
    required this.categoryUse,
  });

  /// The transaction to edit, or null for a new one.
  final Txn? original;

  /// Null without an active wallet.
  final String? defaultWalletId;

  /// The number of recent transactions by category id.
  final Map<String, int> categoryUse;
}

/// "Most used" looks at this many days, today included.
const _recentDays = 90;

/// The data for a new transaction, or for the one with the given id. Null when
/// that one does not exist.
final txnFormDataProvider = FutureProvider.autoDispose
    .family<TxnFormData?, String?>((ref, id) async {
      final repository = ref.read(txnRepositoryProvider);
      final today = ref.read(todayProvider);
      final original = id == null ? null : await repository.find(id);
      if (id != null && original == null) return null;
      return TxnFormData(
        original: original,
        defaultWalletId: await repository.lastUsedWalletId(),
        categoryUse: await repository.categoryUse(
          DateRange(today.addDays(1 - _recentDays), today),
        ),
      );
    });

/// What has been entered in the form so far.
@immutable
final class TxnDraft {
  const TxnDraft({
    required this.type,
    required this.amount,
    this.walletId,
    this.toWalletId,
    this.categoryId,
    this.date,
    this.note,
  });

  factory TxnDraft.of(Txn txn, int decimals) => TxnDraft(
    type: txn.type,
    amount: AmountInput.fromMinor(txn.amount, decimals),
    walletId: txn.walletId,
    toWalletId: txn.toWalletId,
    categoryId: txn.categoryId,
    date: txn.date,
    note: txn.note,
  );

  final TxnType type;
  final AmountInput amount;
  final String? walletId;

  /// Kept, but not used, while [type] is not a transfer.
  final String? toWalletId;
  final String? categoryId;

  /// Null until a day is picked, and then it is today even if midnight passes
  /// while the form is open.
  final LocalDate? date;
  final String? note;

  bool get isTransfer => type == TxnType.transfer;

  /// Null for a transfer.
  CategoryType? get categoryType => switch (type) {
    TxnType.expense => CategoryType.expense,
    TxnType.income => CategoryType.income,
    TxnType.transfer => null,
  };

  bool get canSave =>
      amount.minor > 0 &&
      walletId != null &&
      (isTransfer
          ? toWalletId != null && toWalletId != walletId
          : categoryId != null);

  TxnDraft copyWith({
    TxnType? type,
    AmountInput? amount,
    String? walletId,
    String? Function()? toWalletId,
    String? Function()? categoryId,
    LocalDate? date,
    String? Function()? note,
  }) => TxnDraft(
    type: type ?? this.type,
    amount: amount ?? this.amount,
    walletId: walletId ?? this.walletId,
    toWalletId: toWalletId == null ? this.toWalletId : toWalletId(),
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    date: date ?? this.date,
    note: note == null ? this.note : note(),
  );

  /// A category belongs to one type, so another type starts without one.
  TxnDraft withType(TxnType type) =>
      type == this.type ? this : copyWith(type: type, categoryId: () => null);

  /// Pays from [id]. When the money went to that wallet, the two are swapped.
  TxnDraft withWallet(String id) =>
      isTransfer && id == toWalletId ? swapped() : copyWith(walletId: id);

  /// Like [withWallet], for the receiving wallet.
  TxnDraft withToWallet(String id) =>
      id == walletId ? swapped() : copyWith(toWalletId: () => id);

  TxnDraft swapped() =>
      copyWith(walletId: toWalletId, toWalletId: () => walletId);

  /// Gives a transfer another wallet to go to, if it has none and there is one.
  TxnDraft completedFrom(List<Wallet> wallets) =>
      !isTransfer || (toWalletId != null && toWalletId != walletId)
      ? this
      : copyWith(
          toWalletId: () =>
              wallets.where((w) => w.id != walletId).firstOrNull?.id,
        );

  /// Whether saving both on [today] would give the same transaction.
  bool isSameAs(TxnDraft other, LocalDate today) =>
      _content(today) == other._content(today);

  Object _content(LocalDate today) => (
    type,
    amount.minor,
    walletId,
    isTransfer ? toWalletId : null,
    categoryId,
    date ?? today,
    note,
  );

  /// Only for a draft that [canSave].
  Txn toTxn({
    required String id,
    required LocalDate today,
    required DateTime now,
  }) => Txn(
    id: id,
    type: type,
    amount: amount.minor,
    walletId: walletId!,
    toWalletId: isTransfer ? toWalletId : null,
    categoryId: isTransfer ? null : categoryId,
    date: date ?? today,
    note: note,
    createdAt: now,
    updatedAt: now,
  );
}

/// The [limit] most used of [categories], which are in the user's order. That
/// order decides between equals.
///
/// The first of [mustShow] that is not among them takes the place of the last
/// one that does not have to be shown.
List<TxnCategory> mostUsedCategories(
  List<TxnCategory> categories,
  Map<String, int> use, {
  List<TxnCategory> mustShow = const [],
  int limit = 7,
}) {
  final ranked = [...categories.where((c) => !c.archived).indexed]
    ..sort((a, b) {
      final byUse = (use[b.$2.id] ?? 0).compareTo(use[a.$2.id] ?? 0);
      return byUse != 0 ? byUse : a.$1.compareTo(b.$1);
    });
  final top = [for (final (_, category) in ranked.take(limit)) category];
  final missing = mustShow.where((c) => !top.contains(c)).firstOrNull;
  if (missing == null) return top;
  if (top.length == limit) {
    top.removeAt(top.lastIndexWhere((c) => !mustShow.contains(c)));
  }
  return [...top, missing];
}
