import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/category_name.dart';
import '../app/providers.dart';
import '../core/context.dart';
import '../core/theme/app_theme.dart';
import '../domain/models.dart';
import 'category_disk.dart';
import 'money_text.dart';
import 'pressable.dart';

/// A transaction in a list: its category, its note or wallet, and its amount.
class TxnRow extends ConsumerWidget {
  const TxnRow(this.txn, {super.key, this.onTap, this.isLast = false});

  final Txn txn;
  final VoidCallback? onTap;

  /// The last row has no line under it.
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l = context.l10n;
    final category = ref.watch(
      categoriesProvider.select(
        (all) => all.value?.where((c) => c.id == txn.categoryId).firstOrNull,
      ),
    );
    // Empty for the moment before the lists arrive.
    String walletName(String? id) =>
        ref.watch(
          walletsProvider.select(
            (all) => all.value?.where((w) => w.id == id).firstOrNull?.name,
          ),
        ) ??
        '';

    final isTransfer = txn.type == TxnType.transfer;
    final title = isTransfer
        ? l.transfer
        : category == null
        ? ''
        : categoryName(category, l);
    final detail =
        txn.note ??
        (isTransfer
            ? l.transferRoute(
                walletName(txn.walletId),
                walletName(txn.toWalletId),
              )
            : walletName(txn.walletId));
    final (sign, color) = switch (txn.type) {
      TxnType.expense => (MoneySign.expense, tokens.ink),
      TxnType.income => (MoneySign.income, tokens.income),
      TxnType.transfer => (MoneySign.balance, tokens.ink2),
    };

    final content = Ink(
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: tokens.line)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            spacing: 12,
            children: [
              if (category == null)
                IconDisk(
                  icon: isTransfer ? 'swap' : 'dots',
                  color: tokens.ink,
                  background: tokens.s2,
                )
              else
                CategoryDisk(icon: category.icon, color: category.color),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(15, 23, FontWeight.w500, tokens.ink),
                    ),
                    Text(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: appText(13, 20, FontWeight.w400, tokens.ink2),
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.45,
                ),
                child: MoneyText(
                  txn.amount,
                  sign: sign,
                  alignment: AlignmentDirectional.centerEnd,
                  style: appText(16, 24, FontWeight.w600, color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return onTap == null
        ? MergeSemantics(
            child: Material(type: MaterialType.transparency, child: content),
          )
        : Pressable(onTap: onTap, child: content);
  }
}
