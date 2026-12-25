import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/today.dart';
import '../../core/context.dart';
import '../../core/date_labels.dart';
import '../../core/local_date.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../domain/txn_filter.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../../ui/choice_pill.dart';

/// Changes [filter], except for its search. Returns null when the sheet is
/// closed without a choice.
Future<TxnFilter?> showFilterSheet(
  BuildContext context, {
  required TxnFilter filter,
  required List<TxnCategory> categories,
  required List<Wallet> wallets,
}) => showAppSheet<TxnFilter>(
  context,
  title: context.l10n.filterTitle,
  builder: (_) => _FilterOptions(
    filter: filter,
    categories: _archivedLast(categories, (category) => category.archived),
    wallets: _archivedLast(wallets, (wallet) => wallet.archived),
  ),
);

/// Archived ones can still be looked up, but are not in the way.
List<T> _archivedLast<T>(List<T> all, bool Function(T) isArchived) => [
  ...all.where((item) => !isArchived(item)),
  ...all.where(isArchived),
];

class _FilterOptions extends ConsumerStatefulWidget {
  const _FilterOptions({
    required this.filter,
    required this.categories,
    required this.wallets,
  });

  final TxnFilter filter;
  final List<TxnCategory> categories;
  final List<Wallet> wallets;

  @override
  ConsumerState<_FilterOptions> createState() => _FilterOptionsState();
}

class _FilterOptionsState extends ConsumerState<_FilterOptions> {
  static const _fewCategories = 3;

  late TxnFilter _draft = widget.filter;
  bool _showsAllCategories = false;

  void _change(TxnFilter draft) => setState(() => _draft = draft);

  /// Categories of another type are dropped: nothing would match them.
  void _setType(TxnType? type) => _change(
    _draft.copyWith(
      type: () => type,
      categoryIds: {
        for (final category in _categoriesOf(type))
          if (_draft.categoryIds.contains(category.id)) category.id,
      },
    ),
  );

  /// A transfer has no category.
  List<TxnCategory> _categoriesOf(TxnType? type) => switch (type) {
    null => widget.categories,
    TxnType.expense => _ofType(CategoryType.expense),
    TxnType.income => _ofType(CategoryType.income),
    TxnType.transfer => const [],
  };

  List<TxnCategory> _ofType(CategoryType type) => [
    for (final category in widget.categories)
      if (category.type == type) category,
  ];

  /// There is no "all" to go back to, so a second tap takes a period off.
  void _togglePeriod(DateRange range) => _change(
    _draft.copyWith(range: () => _draft.range == range ? null : range),
  );

  Future<void> _pickDates(LocalDate today) async {
    DateTime local(LocalDate d) => DateTime(d.year, d.month, d.day);
    final first = LocalDate(2000, 1, 1);
    // This month goes on after today, which the picker does not accept.
    final initial = switch (_draft.range) {
      final range?
          when !range.start.isBefore(first) && !range.start.isAfter(today) =>
        DateRange(range.start, range.end.isAfter(today) ? today : range.end),
      _ => null,
    };

    final picked = await showDateRangePicker(
      context: context,
      firstDate: local(first),
      lastDate: local(today),
      currentDate: local(today),
      saveText: context.l10n.save,
      initialDateRange: initial == null
          ? null
          : DateTimeRange(start: local(initial.start), end: local(initial.end)),
    );
    if (picked == null || !mounted) return;
    final range = DateRange(
      LocalDate.fromDateTime(picked.start),
      LocalDate.fromDateTime(picked.end),
    );
    _change(_draft.copyWith(range: () => range));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final today = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      // Two less than the design here and below, for the space around a pill.
      spacing: 16,
      children: [
        _Options(
          title: l.filterType,
          children: [
            for (final (type, label) in [
              (null, l.allTypes),
              (TxnType.expense, l.expense),
              (TxnType.income, l.income),
              (TxnType.transfer, l.transfer),
            ])
              ChoicePill(
                label,
                selected: _draft.type == type,
                onTap: () => _setType(type),
              ),
          ],
        ),
        _Options(title: l.period, children: _periods(today)),
        if (_categoriesOf(_draft.type) case final categories
            when categories.isNotEmpty)
          _Options(title: l.category, children: _categoryPills(categories)),
        _Options(
          title: l.wallet,
          children: [
            for (final wallet in widget.wallets)
              ChoicePill(
                wallet.name,
                selected: _draft.walletIds.contains(wallet.id),
                exclusive: false,
                onTap: () => _change(
                  _draft.copyWith(
                    walletIds: _toggled(_draft.walletIds, wallet.id),
                  ),
                ),
              ),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            IntrinsicWidth(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 112),
                child: AppButton(
                  l.clear,
                  () => Navigator.pop(context, TxnFilter(query: _draft.query)),
                  kind: AppButtonKind.secondary,
                ),
              ),
            ),
            Expanded(
              child: AppButton(l.apply, () => Navigator.pop(context, _draft)),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _periods(LocalDate today) {
    final l = context.l10n;
    final lastOfPrevious = today.firstOfMonth.addDays(-1);
    final thisMonth = DateRange(today.firstOfMonth, today.lastOfMonth);
    final lastMonth = DateRange(lastOfPrevious.firstOfMonth, lastOfPrevious);
    final range = _draft.range;
    final picked = range == thisMonth || range == lastMonth ? null : range;
    return [
      for (final (month, label) in [
        (thisMonth, l.thisMonth),
        (lastMonth, l.lastMonth),
      ])
        ChoicePill(
          label,
          selected: range == month,
          exclusive: false,
          onTap: () => _togglePeriod(month),
        ),
      ChoicePill(
        picked == null
            ? l.pickDates
            : rangeLabel(picked, l.localeName, today: today),
        icon: 'calendar',
        selected: picked != null,
        exclusive: false,
        onTap: () => _pickDates(today),
      ),
    ];
  }

  /// The first few and the chosen ones, until all are asked for.
  List<Widget> _categoryPills(List<TxnCategory> categories) {
    final l = context.l10n;
    final shown = [
      for (final (index, category) in categories.indexed)
        if (_showsAllCategories ||
            index < _fewCategories ||
            _draft.categoryIds.contains(category.id))
          category,
    ];
    return [
      for (final category in shown)
        ChoicePill(
          categoryName(category, l),
          icon: category.icon,
          selected: _draft.categoryIds.contains(category.id),
          exclusive: false,
          onTap: () => _change(
            _draft.copyWith(
              categoryIds: _toggled(_draft.categoryIds, category.id),
            ),
          ),
        ),
      if (shown.length < categories.length)
        ChoicePill(
          l.allCategories,
          icon: 'chevdown',
          selected: null,
          onTap: () => setState(() => _showsAllCategories = true),
        ),
    ];
  }
}

Set<String> _toggled(Set<String> ids, String id) =>
    ids.contains(id) ? ids.difference({id}) : {...ids, id};

/// A title with its options under it.
class _Options extends StatelessWidget {
  const _Options({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: appText(14, 22, FontWeight.w500, context.tokens.ink2),
        ),
      ),
      Wrap(spacing: 8, runSpacing: 4, children: children),
    ],
  );
}
