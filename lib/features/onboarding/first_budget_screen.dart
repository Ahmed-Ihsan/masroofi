import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/daily_allowance.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/money_field.dart';
import 'onboarding_page.dart';

/// The last step, which saves everything chosen in onboarding.
class FirstBudgetScreen extends ConsumerStatefulWidget {
  const FirstBudgetScreen({super.key});

  @override
  ConsumerState<FirstBudgetScreen> createState() => _FirstBudgetScreenState();
}

class _FirstBudgetScreenState extends ConsumerState<FirstBudgetScreen> {
  int? _amount;
  bool _isSaving = false;
  bool _hasFailed = false;

  /// The router leaves onboarding once the currency is saved.
  Future<void> _finish({int? budget}) async {
    // A second tap can come before the buttons are disabled.
    if (_isSaving) return;
    final draft = ref.read(onboardingDraftProvider);
    final currency = draft.currency;
    if (currency == null) {
      // Only when the page was opened by its address.
      context.go('/welcome/currency');
      return;
    }

    setState(() {
      _isSaving = true;
      _hasFailed = false;
    });
    try {
      await ref
          .read(appDataRepositoryProvider)
          .completeOnboarding(
            currency: currency,
            wallet: Wallet(
              id: const Uuid().v4(),
              name: (draft.walletName ?? context.l10n.walletDefaultName).trim(),
              color: draft.walletColor,
              openingBalance: draft.walletBalance,
              sortOrder: 0,
            ),
            monthlyBudget: budget,
            today: ref.read(todayProvider),
          );
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'msrofy',
          context: ErrorDescription('while saving the first choices'),
        ),
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _hasFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    final amount = switch (_amount) {
      final amount? when amount > 0 => amount,
      _ => null,
    };

    return OnboardingPage(
      step: 3,
      title: l.firstBudgetTitle,
      bottom: Column(
        spacing: 16,
        children: [
          // Not a toast, which would cover the buttons.
          if (_hasFailed)
            Semantics(
              liveRegion: true,
              child: Text(
                l.saveFailed,
                textAlign: TextAlign.center,
                style: appText(14, 22, FontWeight.w400, tokens.danger),
              ),
            ),
          AppButton(
            l.startUsing,
            amount == null || _isSaving ? null : () => _finish(budget: amount),
          ),
          AppButton(
            l.skipNow,
            _isSaving ? null : _finish,
            kind: AppButtonKind.text,
          ),
        ],
      ),
      children: [
        Text(
          l.firstBudgetBody,
          style: appText(16, 26, FontWeight.w400, tokens.ink2),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: Column(
            spacing: 14,
            children: [
              MoneyField.large(
                label: l.monthBudget,
                onChanged: (amount) => setState(() => _amount = amount),
              ),
              if (amount != null) _perDay(context, amount),
            ],
          ),
        ),
      ],
    );
  }

  /// What the main page will show today, as a budget that starts partway
  /// through the month covers only the days left.
  Widget _perDay(BuildContext context, int amount) {
    final tokens = context.tokens;
    final allowance = dailyAllowance(
      general: Budget(
        id: '',
        categoryId: null,
        amount: amount,
        startDate: ref.watch(todayProvider),
      ),
      spentByDay: const {},
      today: ref.watch(todayProvider),
    )!;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.s2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        child: Text(
          context.l10n.budgetPerDay(
            ltrIsolate(formatMinor(allowance.todayShare, decimals)),
          ),
          textAlign: TextAlign.center,
          style: appText(
            15,
            24,
            FontWeight.w500,
            tokens.ink,
          ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ),
    );
  }
}
