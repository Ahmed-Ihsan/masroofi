import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/local_date.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/budget_period.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../../ui/error_note.dart';
import '../../ui/toast.dart';
import 'budget_note.dart';

/// "من 25 ديسمبر إلى 2 فبراير · 40 يومًا", or the calendar month.
String periodText(BudgetPeriod? period, LocalDate today, AppLocalizations l) {
  if (period == null) return l.calendarMonth;
  final range = rangeLabel(period.containing(today), l.localeName);
  // The number stays on the line of its word.
  final days = l.periodDays(period.days).replaceAll(' ', '\u00A0');
  return '$range · $days';
}

/// Chooses the days the budgets are for.
Future<void> showPeriodSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: context.l10n.budgetPeriod,
  builder: (_) => const _PeriodForm(),
);

class _PeriodForm extends ConsumerStatefulWidget {
  const _PeriodForm();

  @override
  ConsumerState<_PeriodForm> createState() => _PeriodFormState();
}

class _PeriodFormState extends ConsumerState<_PeriodForm> {
  /// While saving, and after it worked: the sheet is closing then.
  bool _isBusy = false;
  String? _error;

  Future<void> _pick() async {
    final l = context.l10n;
    final today = ref.read(todayProvider);
    final current = ref.read(budgetDaysProvider);
    DateTime local(LocalDate d) => DateTime(d.year, d.month, d.day);

    final picked = await showDateRangePicker(
      context: context,
      // Any period with today in it is between these.
      firstDate: local(today.addDays(1 - BudgetPeriod.maxDays)),
      lastDate: local(today.addDays(BudgetPeriod.maxDays - 1)),
      currentDate: local(today),
      initialDateRange: DateTimeRange(
        start: local(current.start),
        end: local(current.end),
      ),
      helpText: l.budgetPeriod,
      saveText: l.save,
      selectableDayPredicate: (day, start, end) => _canPick(day, start, end),
    );
    if (picked == null || !mounted) return;

    final range = DateRange(
      LocalDate.fromDateTime(picked.start),
      LocalDate.fromDateTime(picked.end),
    );
    if (range.days > BudgetPeriod.maxDays) {
      return setState(() => _error = l.periodTooLong);
    }
    if (!range.contains(ref.read(todayProvider))) {
      return setState(() => _error = l.periodWithoutToday);
    }
    await _save(BudgetPeriod(start: range.start, days: range.days));
  }

  /// Leaves out the last days that are too far from the first one. Dates can
  /// also be typed, so the result is checked again.
  static bool _canPick(DateTime day, DateTime? start, DateTime? end) {
    if (start == null || end != null || day.isBefore(start)) return true;
    final first = LocalDate.fromDateTime(start);
    return first.daysUntil(LocalDate.fromDateTime(day)) < BudgetPeriod.maxDays;
  }

  Future<void> _save(BudgetPeriod? period) async {
    // A second tap can come before the buttons are disabled.
    if (_isBusy) return;
    final l = context.l10n;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await ref
          .read(settingsRepositoryProvider)
          .update((s) => s.copyWith(budgetPeriod: () => period));
    } catch (error, stack) {
      reportError(error, stack, 'while saving the budget period');
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = l.saveFailed;
      });
      return;
    }
    if (!mounted) return;
    showToast(context, l.saved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final period = ref.watch(
      currentSettingsProvider.select((s) => s.budgetPeriod),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          periodText(period, ref.watch(todayProvider), l),
          style: appText(18, 28, FontWeight.w600, context.tokens.ink),
        ),
        BudgetNote(l.periodAbout),
        if (_error case final error?) ErrorNote(error),
        AppButton(l.choosePeriod, _isBusy ? null : _pick),
        if (period != null)
          AppButton(
            l.useCalendarMonth,
            _isBusy ? null : () => _save(null),
            kind: AppButtonKind.text,
          ),
      ],
    );
  }
}
