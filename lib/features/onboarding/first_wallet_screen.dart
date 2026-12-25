import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../ui/app_button.dart';
import '../../ui/app_text_field.dart';
import '../../ui/money_field.dart';
import '../../ui/wallet_card.dart';
import '../../ui/wallet_color_picker.dart';
import 'onboarding_page.dart';

/// The first wallet, shown on its card as it is typed.
class FirstWalletScreen extends ConsumerStatefulWidget {
  const FirstWalletScreen({super.key});

  @override
  ConsumerState<FirstWalletScreen> createState() => _FirstWalletScreenState();
}

class _FirstWalletScreenState extends ConsumerState<FirstWalletScreen> {
  TextEditingController? _name;

  /// The draft keeps the last valid balance.
  bool _isBalanceValid = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Not in initState: the suggested name needs the language.
    _name ??= TextEditingController(
      text:
          ref.read(onboardingDraftProvider).walletName ??
          context.l10n.walletDefaultName,
    );
  }

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  void _update(OnboardingDraft Function(OnboardingDraft) change) =>
      ref.read(onboardingDraftProvider.notifier).update(change);

  void _onBalance(int? balance) {
    setState(() => _isBalanceValid = balance != null);
    if (balance != null) _update((d) => d.copyWith(walletBalance: balance));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final draft = ref.watch(onboardingDraftProvider);
    final name = draft.walletName ?? l.walletDefaultName;
    final canContinue = name.trim().isNotEmpty && _isBalanceValid;

    return OnboardingPage(
      step: 2,
      title: l.firstWalletTitle,
      gap: 18,
      bottom: AppButton(
        l.next,
        canContinue ? () => context.push<void>('/welcome/budget') : null,
      ),
      children: [
        WalletCard(
          name: name,
          color: draft.walletColor,
          balance: draft.walletBalance,
          caption: l.walletCurrentBalance,
        ),
        AppTextField(
          label: l.walletName,
          controller: _name!,
          onChanged: (text) =>
              _update((d) => d.copyWith(walletName: () => text)),
        ),
        MoneyField(
          label: l.walletBalanceNow,
          // An empty field, not a 0 to delete first.
          initial: draft.walletBalance == 0 ? null : draft.walletBalance,
          emptyValue: 0,
          allowNegative: true,
          onChanged: _onBalance,
        ),
        WalletColorPicker(
          selected: draft.walletColor,
          onChanged: (color) => _update((d) => d.copyWith(walletColor: color)),
        ),
      ],
    );
  }
}
