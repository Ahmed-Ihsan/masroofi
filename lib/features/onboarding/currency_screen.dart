import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/currency_list.dart';
import 'onboarding_page.dart';

/// The only currency of the app. The one of the phone's region is suggested.
class CurrencyScreen extends ConsumerWidget {
  const CurrencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final ink2 = context.tokens.ink2;
    final draft = ref.read(onboardingDraftProvider.notifier);
    final currency =
        ref.watch(onboardingDraftProvider.select((d) => d.currency)) ??
        suggestedCurrency(context);

    return OnboardingPage(
      step: 1,
      title: l.currencyTitle,
      bottom: Column(
        spacing: 16,
        children: [
          Row(
            spacing: 8,
            children: [
              AppIcon('info', size: 18, color: ink2, strokeWidth: 2),
              Expanded(
                child: Text(
                  l.currencyLockNote,
                  style: appText(14, 22, FontWeight.w400, ink2),
                ),
              ),
            ],
          ),
          AppButton(l.next, () {
            draft.selectCurrency(currency);
            context.push<void>('/welcome/wallet');
          }),
        ],
      ),
      children: [
        CurrencyList(selected: currency.code, onSelect: draft.selectCurrency),
      ],
    );
  }
}
