import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../domain/stats.dart';
import '../../domain/txn_filter.dart';
import '../../ui/category_disk.dart';
import '../../ui/money_text.dart';
import '../../ui/pressable.dart';
import '../../ui/progress_bar.dart';
import '../../ui/section_header.dart';
import '../../ui/surface_card.dart';
import '../activity/activity_providers.dart';
import 'stats_providers.dart';

/// The colour of the grouped small categories.
const otherColor = CategoryColor.gray;

String sliceName(StatSlice slice, StatsData data, AppLocalizations l) =>
    slice.isOther
    ? l.otherCategories
    : categoryName(data.categories[slice.categoryIds.single]!, l);

CategoryColor sliceColor(StatSlice slice, StatsData data) => slice.isOther
    ? otherColor
    : data.categories[slice.categoryIds.single]!.color;

/// Something was spent, so it is never 0%.
String slicePercent(StatSlice slice) =>
    ltrIsolate(slice.percent == 0 ? '<1%' : '${slice.percent}%');

/// The largest categories, each opening its transactions, and then the others
/// together, which open in place.
class BreakdownList extends ConsumerStatefulWidget {
  const BreakdownList(this.data, {super.key});

  final StatsData data;

  @override
  ConsumerState<BreakdownList> createState() => _BreakdownListState();
}

class _BreakdownListState extends ConsumerState<BreakdownList> {
  var _isOtherOpen = false;

  void _openTxns(String categoryId) {
    // A new filter: what was searched for before could hide them.
    ref
        .read(activityFilterProvider.notifier)
        .set(
          TxnFilter(categoryIds: {categoryId}, range: widget.data.period.range),
        );
    context.go('/activity');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = widget.data;
    final slices = data.stats.slices;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SectionHeader(l.spendingBreakdown),
        SurfaceCard(
          child: Column(
            children: [
              for (final (index, slice) in slices.indexed)
                if (slice.isOther)
                  ..._other(slice, l)
                else
                  _SliceRow(
                    icon: data.categories[slice.categoryIds.single]!.icon,
                    color: sliceColor(slice, data),
                    name: sliceName(slice, data, l),
                    slice: slice,
                    isLast: index == slices.length - 1,
                    onTap: () => _openTxns(slice.categoryIds.single),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _other(StatSlice slice, AppLocalizations l) {
    final categories = [
      for (final id in slice.categoryIds) widget.data.categories[id]!,
    ];
    return [
      MergeSemantics(
        child: Semantics(
          expanded: _isOtherOpen,
          child: _SliceRow(
            icon: 'dots',
            color: otherColor,
            name: l.otherCategories,
            names: categories
                .map((category) => _isolate(categoryName(category, l)))
                .join(l.listSeparator),
            slice: slice,
            isLast: !_isOtherOpen,
            onTap: () => setState(() => _isOtherOpen = !_isOtherOpen),
          ),
        ),
      ),
      if (_isOtherOpen)
        for (final (index, category) in categories.indexed)
          _Row(
            icon: category.icon,
            color: category.color,
            diskSize: 34,
            name: TextSpan(text: categoryName(category, l)),
            amount: widget.data.spentByCategory[category.id]!,
            isLast: index == categories.length - 1,
            onTap: () => _openTxns(category.id),
          ),
    ];
  }
}

/// Keeps the direction of a typed name from moving the ones next to it.
String _isolate(String text) => '\u2068$text\u2069';

/// A row with the share of the total, as a bar and in words.
class _SliceRow extends StatelessWidget {
  const _SliceRow({
    required this.icon,
    required this.color,
    required this.name,
    this.names,
    required this.slice,
    required this.isLast,
    required this.onTap,
  });

  final String icon;
  final CategoryColor color;
  final String name;

  /// What is grouped under [name].
  final String? names;
  final StatSlice slice;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final small = appText(13, 18, FontWeight.w400, tokens.ink2);
    return _Row(
      icon: icon,
      color: color,
      name: TextSpan(
        text: name,
        children: [
          if (names case final names?)
            TextSpan(text: ' ($names)', style: small),
        ],
      ),
      amount: slice.amount,
      isLast: isLast,
      onTap: onTap,
      below: Row(
        spacing: 10,
        children: [
          Expanded(
            child: ProgressBar(
              percent: slice.percent,
              color: tokens.category(color),
              height: 6,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32),
            child: Text(
              slicePercent(slice),
              textAlign: TextAlign.end,
              style: small,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.color,
    this.diskSize = _diskSize,
    required this.name,
    required this.amount,
    this.below,
    required this.isLast,
    required this.onTap,
  });

  static const double _diskSize = 42;

  final String icon;
  final CategoryColor color;
  final double diskSize;
  final InlineSpan name;
  final int amount;
  final Widget? below;
  final bool isLast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Pressable(
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: tokens.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: diskSize + 8),
          child: Row(
            spacing: 12,
            children: [
              // Names start at the same place whatever the size of the icon.
              SizedBox(
                width: _diskSize,
                child: Center(
                  child: CategoryDisk(icon: icon, color: color, size: diskSize),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 7,
                  children: [
                    LayoutBuilder(
                      builder: (_, constraints) => Row(
                        spacing: 8,
                        children: [
                          Expanded(
                            child: Text.rich(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: appText(
                                15,
                                23,
                                FontWeight.w500,
                                tokens.ink,
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth * 0.55,
                            ),
                            child: MoneyText(
                              amount,
                              alignment: AlignmentDirectional.centerEnd,
                              style: appText(
                                15,
                                23,
                                FontWeight.w600,
                                tokens.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ?below,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
