import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_sheet.dart';
import '../../ui/archived_row.dart';
import '../../ui/money_text.dart';

/// Lists the archived wallets, to bring them back.
Future<void> showArchivedWallets(BuildContext context) => showAppSheet<void>(
  context,
  title: context.l10n.archivedItems,
  builder: (_) => const _ArchivedWallets(),
);

class _ArchivedWallets extends ConsumerWidget {
  const _ArchivedWallets();

  static List<Wallet> _archivedIn(AsyncValue<List<Wallet>> wallets) => [
    for (final wallet in wallets.value ?? const <Wallet>[])
      if (wallet.archived) wallet,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Closes with the last one.
    ref.listen(walletsProvider, (before, now) {
      final hadSome = before != null && _archivedIn(before).isNotEmpty;
      if (hadSome && now.hasValue && _archivedIn(now).isEmpty) {
        Navigator.pop(context);
      }
    });
    return Column(
      spacing: 8,
      children: [
        for (final wallet in _archivedIn(ref.watch(walletsProvider)))
          _ArchivedWallet(wallet, key: ValueKey(wallet.id)),
      ],
    );
  }
}

class _ArchivedWallet extends ConsumerWidget {
  const _ArchivedWallet(this.wallet, {super.key});

  final Wallet wallet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final balance = ref.watch(
      balancesProvider.select((all) => all.value?[wallet.id]),
    );
    return ArchivedRow(
      name: wallet.name,
      onRestore: () =>
          ref.read(walletRepositoryProvider).setArchived(wallet.id, false),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wallet.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appText(17, 26, FontWeight.w600, tokens.ink),
            ),
            MoneyText(
              balance ?? wallet.openingBalance,
              showCurrency: true,
              currencySize: 13,
              style: appText(14, 21, FontWeight.w400, tokens.ink2),
            ),
          ],
        ),
      ),
    );
  }
}
