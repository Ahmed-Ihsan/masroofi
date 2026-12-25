import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/currency.dart';
import '../../core/date_labels.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/local_date.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/period.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/load_error.dart';
import '../../ui/money_text.dart';
import '../../ui/page_header.dart';
import '../../ui/segmented_choice.dart';
import '../../ui/surface_card.dart';
import 'breakdown_list.dart';
import 'donut_chart.dart';
import 'stats_providers.dart';

/// Where the money of a week, month or year went.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  var _kind = PeriodKind.month;

  /// A day in the period that is shown. Null for the current one, which moves
  /// on with the days.
  LocalDate? _day;

  /// Stays in view while another period is read, so the page does not jump.
  StatsData? _latest;

  void _show(Period period, LocalDate today) => setState(
    () => _day = period.range.contains(today) ? null : period.range.end,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = ref.watch(todayProvider);
    final weekStart = ref.watch(
      currentSettingsProvider.select((s) => s.weekStart),
    );
    final day = _day;
    final period = Period.containing(
      _kind,
      // Later than today if the clock was moved back.
      day == null || day.isAfter(today) ? today : day,
      weekStart,
    );
    final stats = watchStats(ref, period);
    if (stats case AsyncData(:final value)) _latest = value;
    final data = stats.hasError ? null : _latest;

    return AppScreen(
      gap: 18,
      header: PageHeader(l.tabStats, l.statsSubtitle),
      slivers: [
        for (final section in [
          if (stats.hasError)
            LoadError(() => retryStats(ref))
          else ...[
            SegmentedChoice(
              label: l.period,
              options: [
                (PeriodKind.week, l.week),
                (PeriodKind.month, l.month),
                (PeriodKind.year, l.year),
              ],
              selected: _kind,
              onChanged: (kind) => setState(() => _kind = kind),
            ),
            _PeriodNav(
              label: switch (period.kind) {
                PeriodKind.week => rangeLabel(
                  period.range,
                  l.localeName,
                  today: today,
                ),
                PeriodKind.month => monthYearLabel(
                  period.range.start,
                  l.localeName,
                ),
                PeriodKind.year => '${period.range.start.year}',
              },
              onPrevious: () => _show(period.previous, today),
              onNext: period.range.contains(today)
                  ? null
                  : () => _show(period.next, today),
            ),
          ],
          if (data != null) ...[
            // The keys start over in another period.
            _Chart(data, key: ValueKey(('chart', data.period))),
            if (data.stats.total == 0)
              const _NoSpending()
            else ...[
              _Figures(data, today: today),
              BreakdownList(data, key: ValueKey(('list', data.period))),
            ],
          ],
        ])
          SliverToBoxAdapter(child: section),
      ],
    );
  }
}

/// The name of the period between two arrows.
class _PeriodNav extends StatelessWidget {
  const _PeriodNav({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;

  /// Null in the current period.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    return Row(
      spacing: 8,
      children: [
        CircleButton(
          'back',
          l.previousPeriod,
          onPrevious,
          background: tokens.s1,
        ),
        Expanded(
          child: Semantics(
            // Read when an arrow changes it.
            liveRegion: true,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: appText(17, 26, FontWeight.w600),
            ),
          ),
        ),
        CircleButton(
          'fwd',
          l.nextPeriod,
          onNext,
          color: onNext == null ? tokens.ink2 : null,
          background: onNext == null ? Colors.transparent : tokens.s1,
        ),
      ],
    );
  }
}

/// The ring, around the total or the part that was tapped.
class _Chart extends ConsumerStatefulWidget {
  const _Chart(this.data, {super.key});

  final StatsData data;

  @override
  ConsumerState<_Chart> createState() => _ChartState();
}

class _ChartState extends ConsumerState<_Chart> {
  /// Not its place, which changes when a transaction is added.
  String? _selectedKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = widget.data;
    final slices = data.stats.slices;
    final keys = [
      for (final slice in slices)
        slice.isOther ? 'other' : slice.categoryIds.single,
    ];
    final index = _selectedKey == null ? -1 : keys.indexOf(_selectedKey!);
    final selected = index < 0 ? null : slices[index];
    final small = appText(14, 22, FontWeight.w400, context.tokens.ink2);
    final isEmpty = slices.isEmpty;

    return Center(
      child: DonutChart(
        amounts: [for (final slice in slices) slice.amount],
        colors: [
          for (final slice in slices)
            context.tokens.category(sliceColor(slice, data)),
        ],
        label: isEmpty ? null : _description(l),
        selected: selected == null ? null : index,
        onTap: (tapped) => setState(
          () => _selectedKey = tapped == index ? null : keys[tapped],
        ),
        child: MergeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected != null)
                Text(
                  sliceName(selected, data, l),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small,
                )
              else if (!isEmpty)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l.totalSpent, maxLines: 1, style: small),
                ),
              MoneyText(
                selected?.amount ?? data.stats.total,
                alignment: Alignment.center,
                style: appText(32, 42, FontWeight.w600),
              ),
              if (!isEmpty) Text(_currency(l), style: small),
            ],
          ),
        ),
      ),
    );
  }

  /// "توزيع المصروف: سكن 38%، بقالة 23%"
  String _description(AppLocalizations l) {
    final parts = [
      for (final slice in widget.data.stats.slices)
        '${sliceName(slice, widget.data, l)} ${slicePercent(slice)}',
    ];
    return '${l.spendingBreakdown}: ${parts.join(l.listSeparator)}';
  }

  String _currency(AppLocalizations l) {
    final code = ref.watch(activeCurrencyProvider)?.code;
    if (code == null) return '';
    return l.localeName == 'ar' ? currencyByCode(code).symbolAr : code;
  }
}

/// The change since the period before, and the daily average.
class _Figures extends StatelessWidget {
  const _Figures(this.data, {required this.today});

  final StatsData data;
  final LocalDate today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final change = data.stats.changePercent;
    final percent = ltrIsolate('${change?.abs()}%');
    final before = _comparedWith(l);
    final comparison = switch (change) {
      null => _Figure(icon: 'info', label: l.nothingToCompare),
      0 => _Figure(
        icon: 'updown',
        value: _FigureText(l.spentSame),
        label: l.asPeriod(before),
      ),
      < 0 => _Figure(
        icon: 'trend',
        value: _FigureText(l.spentLess(percent)),
        label: l.thanPeriod(before),
      ),
      _ => _Figure(
        icon: 'trend',
        isIconFlipped: true,
        value: _FigureText(l.spentMore(percent)),
        label: l.thanPeriod(before),
      ),
    };
    final average = _Figure(
      icon: 'week',
      value: MoneyText(data.stats.averagePerDay, style: _figureStyle),
      label: l.averagePerDay,
    );

    return isLargeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [comparison, average],
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: comparison),
                Expanded(child: average),
              ],
            ),
          );
  }

  /// "أول 25 يومًا في نوفمبر", or only "نوفمبر" when all of it counts.
  String _comparedWith(AppLocalizations l) {
    final previous = data.period.previous;
    final name = switch (previous.kind) {
      PeriodKind.week => l.previousWeek,
      PeriodKind.month => monthLabel(previous.range.start, today, l.localeName),
      PeriodKind.year => l.yearNamed('${previous.range.start.year}'),
    };
    return data.comparedWith == previous.range
        ? name
        : l.firstDaysOf(data.comparedWith.days, name);
  }
}

final _figureStyle = appText(19, 30, FontWeight.w600);

/// Shrinks instead of being cut, as amounts do.
class _FigureText extends StatelessWidget {
  const _FigureText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, style: _figureStyle),
  );
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    this.isIconFlipped = false,
    this.value,
    required this.label,
  });

  final String icon;

  /// Upside down: the arrow of `trend` goes down.
  final bool isIconFlipped;
  final Widget? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return MergeSemantics(
      child: SurfaceCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Transform.flip(
                flipY: isIconFlipped,
                child: AppIcon(icon, color: tokens.accent, strokeWidth: 2),
              ),
            ),
            ?value,
            Text(label, style: appText(13, 21, FontWeight.w400, tokens.ink2)),
          ],
        ),
      ),
    );
  }
}

class _NoSpending extends StatelessWidget {
  const _NoSpending();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(
            l.noSpendingTitle,
            textAlign: TextAlign.center,
            style: appText(20, 32, FontWeight.w600),
          ),
        ),
        Text(
          l.noSpendingBody,
          textAlign: TextAlign.center,
          style: appText(15, 26, FontWeight.w400, context.tokens.ink2),
        ),
      ],
    );
  }
}
