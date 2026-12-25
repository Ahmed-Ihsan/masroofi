import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/money.dart';
import '../../core/report_error.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/error_note.dart';
import '../../ui/money_field.dart';
import '../../ui/toast.dart';
import 'budget_note.dart';
import 'budget_providers.dart';

/// Sets, changes or deletes the budget of [category], or the one of the whole
/// month without it. [data] is what the page shows now.
Future<void> showBudgetSheet(
  BuildContext context,
  BudgetsData data, {
  TxnCategory? category,
}) => showAppSheet<void>(
  context,
  title: _budgetName(category, context.l10n),
  builder: (_) => _BudgetForm(data, category),
);

String _budgetName(TxnCategory? category, AppLocalizations l) =>
    category == null
    ? l.monthBudget
    : l.budgetOfCategory(categoryName(category, l));

class _BudgetForm extends ConsumerStatefulWidget {
  const _BudgetForm(this.data, this.category);

  final BudgetsData data;
  final TxnCategory? category;

  @override
  ConsumerState<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends ConsumerState<_BudgetForm> {
  /// Null for a new one.
  late final Budget? _original = switch (widget.category) {
    null => widget.data.general,
    final category =>
      widget.data.categories
          .where((b) => b.category.id == category.id)
          .firstOrNull
          ?.budget,
  };
  late int? _typed = _original?.amount;

  /// While working, and after it worked: the sheet is closing then.
  bool _isBusy = false;
  String? _error;

  /// Null unless it can be saved.
  int? get _amount => switch (_typed) {
    final amount? when amount > 0 => amount,
    _ => null,
  };

  Future<void> _save(int amount) => _finish(
    () => ref
        .read(budgetRepositoryProvider)
        .setAmount(
          categoryId: widget.category?.id,
          amount: amount,
          today: ref.read(todayProvider),
        ),
    done: context.l10n.saved,
    error: context.l10n.saveFailed,
    doing: 'while saving a budget',
  );

  Future<void> _delete(Budget budget) async {
    final l = context.l10n;
    final isConfirmed = await confirmAction(
      context,
      title: l.deleteBudgetTitle(_budgetName(widget.category, l)),
      body: l.deleteBudgetBody,
      cancel: l.cancel,
      confirm: l.delete,
    );
    if (!isConfirmed || !mounted) return;
    await _finish(
      () => ref.read(budgetRepositoryProvider).delete(budget.id),
      done: l.budgetDeleted,
      error: l.deleteFailed,
      doing: 'while deleting a budget',
    );
  }

  /// Runs [work], then closes the sheet with the message [done]. Or shows
  /// [error] and leaves the sheet as it was.
  Future<void> _finish(
    Future<void> Function() work, {
    required String done,
    required String error,
    required String doing,
  }) async {
    // A second tap can come before the buttons are disabled.
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await work();
    } catch (exception, stack) {
      reportError(exception, stack, doing);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error;
      });
      return;
    }
    if (!mounted) return;
    showToast(context, done);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final amount = _amount;
    final above = amount == null
        ? null
        : widget.data.categoriesAboveMonthWith(widget.category, amount);
    final outcome = _outcome(l, amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        MoneyField(
          label: l.amountPerMonth,
          initial: _original?.amount,
          onChanged: (amount) => setState(() => _typed = amount),
          onSheet: true,
        ),
        if (outcome != null) BudgetNote(outcome),
        if (above != null) CategoriesAboveMonthNote(above),
        if (_error case final error?) ErrorNote(error),
        AppButton(
          l.save,
          amount == null || _isBusy ? null : () => _save(amount),
        ),
        if (_original case final original?)
          AppButton(
            l.deleteBudget,
            _isBusy ? null : () => _delete(original),
            kind: AppButtonKind.dangerText,
          ),
      ],
    );
  }

  /// What was spent, and what [amount] would leave of it this month. Null when
  /// there is nothing to say yet.
  String? _outcome(AppLocalizations l, int? amount) {
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    String money(int minor) => ltrIsolate(formatMinor(minor.abs(), decimals));

    final data = widget.data;
    final int spent;
    final int left;
    if (widget.category case final category?) {
      spent = data.spentOn(category);
      if (amount == null) return l.spentThisMonth(money(spent));
      left = amount - spent;
    } else {
      if (amount == null) return null;
      final month = data.monthWith(amount);
      spent = month.monthSpent;
      left = month.monthRemaining;
      if (month.firstMonth case final days?) {
        final range = rangeLabel(days, l.localeName);
        final budget = money(month.monthBudget);
        return left < 0
            ? l.firstMonthWillPass(range, budget, money(left))
            : l.firstMonthWillLeave(range, budget, money(left));
      }
    }
    return left < 0
        ? l.budgetWillPass(money(spent), money(left))
        : l.budgetWillLeave(money(spent), money(left));
  }
}
