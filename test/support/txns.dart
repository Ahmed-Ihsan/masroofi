import 'package:msrofy/core/local_date.dart';
import 'package:msrofy/domain/models.dart';

/// A transaction with only the fields a test cares about. [minute] orders
/// transactions created on the same day.
Txn txn(
  String id, {
  TxnType type = TxnType.expense,
  int amount = 1000,
  String wallet = 'cash',
  String? toWallet,
  String? category,
  String date = '2026-12-25',
  String? note,
  int minute = 0,
}) {
  final createdAt = DateTime.utc(2026, 12, 25, 9, minute);
  return Txn(
    id: id,
    type: type,
    amount: amount,
    walletId: wallet,
    toWalletId: toWallet,
    categoryId: category,
    date: LocalDate.parse(date),
    note: note,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}
