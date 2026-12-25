import '../core/local_date.dart';
import '../core/text_normalize.dart';
import 'models.dart';

/// What the activity list shows. An empty part does not restrict anything.
final class TxnFilter {
  const TxnFilter({
    this.type,
    this.categoryIds = const {},
    this.walletIds = const {},
    this.range,
    this.query = '',
  });

  final TxnType? type;
  final Set<String> categoryIds;

  /// Matched against both wallets of a transfer.
  final Set<String> walletIds;
  final DateRange? range;

  /// Looked up in the note and the category name.
  final String query;

  TxnFilter copyWith({
    TxnType? Function()? type,
    Set<String>? categoryIds,
    Set<String>? walletIds,
    DateRange? Function()? range,
    String? query,
  }) => TxnFilter(
    type: type == null ? this.type : type(),
    categoryIds: categoryIds ?? this.categoryIds,
    walletIds: walletIds ?? this.walletIds,
    range: range == null ? this.range : range(),
    query: query ?? this.query,
  );

  /// Whether the filter sheet restricts the list. The search box is visible
  /// on its own, so [query] does not count.
  bool get isActive =>
      type != null ||
      categoryIds.isNotEmpty ||
      walletIds.isNotEmpty ||
      range != null;
}

/// The transactions that match every part of [filter], in the same order.
List<Txn> applyFilter(
  List<Txn> txns,
  TxnFilter filter, {
  required String Function(String categoryId) categoryName,
}) {
  final query = normalizeForSearch(filter.query);
  final searchNames = <String, String>{};

  bool matchesQuery(Txn txn) {
    if (query.isEmpty) return true;
    final note = txn.note;
    if (note != null && normalizeForSearch(note).contains(query)) return true;
    final categoryId = txn.categoryId;
    if (categoryId == null) return false;
    return searchNames
        .putIfAbsent(
          categoryId,
          () => normalizeForSearch(categoryName(categoryId)),
        )
        .contains(query);
  }

  bool matches(Txn txn) =>
      (filter.type == null || txn.type == filter.type) &&
      (filter.categoryIds.isEmpty ||
          filter.categoryIds.contains(txn.categoryId)) &&
      (filter.walletIds.isEmpty ||
          filter.walletIds.contains(txn.walletId) ||
          filter.walletIds.contains(txn.toWalletId)) &&
      (filter.range?.contains(txn.date) ?? true) &&
      matchesQuery(txn);

  return txns.where(matches).toList();
}
