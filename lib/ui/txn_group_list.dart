import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/providers.dart';
import '../app/today.dart';
import '../core/context.dart';
import '../core/date_labels.dart';
import '../core/l10n/app_localizations.dart';
import '../core/local_date.dart';
import '../core/money.dart';
import '../core/theme/app_theme.dart';
import '../domain/models.dart';
import '../domain/txn_grouping.dart';
import 'app_icon.dart';
import 'delete_txn.dart';
import 'txn_row.dart';

/// Transactions on a card for each day, week or month, as a sliver. A tap
/// opens one to edit it.
///
/// Titles and rows are the items of a single list, and each row draws its part
/// of the card. With a card as one item, a month would build all of its rows.
class TxnGroupList extends ConsumerWidget {
  const TxnGroupList({
    super.key,
    required this.groups,
    required this.dismissible,
    this.walletId,
  });

  static const double _groupGap = 18;

  final List<TxnGroup> groups;

  /// Whether a swipe deletes a row.
  final bool dismissible;

  /// The wallet whose page this is on. See [TxnRow.walletId].
  final String? walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A null row is the title of its group.
    final items = <(TxnGroup, int? row)>[
      for (final group in groups) ...[
        (group, null),
        for (var row = 0; row < group.txns.length; row++) (group, row),
      ],
    ];
    Key keyOf((TxnGroup, int?) item) => switch (item) {
      (final group, null) => ValueKey(group.range),
      (final group, final row?) => ValueKey(group.txns[row].id),
    };
    final indexes = {
      for (final (index, item) in items.indexed) keyOf(item): index,
    };

    return SliverList.builder(
      itemCount: items.length,
      findChildIndexCallback: (key) => indexes[key],
      itemBuilder: (_, index) {
        final item = items[index];
        final (group, row) = item;
        if (row == null) {
          return Padding(
            key: keyOf(item),
            padding: EdgeInsets.only(top: index == 0 ? 0 : _groupGap),
            child: _GroupTitle(group),
          );
        }
        return _GroupRow(
          group.txns[row],
          key: keyOf(item),
          isFirst: row == 0,
          isLast: row == group.txns.length - 1,
          showDay: group.range.days > 1,
          dismissible: dismissible,
          walletId: walletId,
        );
      },
    );
  }
}

class _GroupTitle extends ConsumerWidget {
  const _GroupTitle(this.group);

  final TxnGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    final spent = group.spent;
    return MergeSemantics(
      child: Semantics(
        header: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          // The total goes under the title when there is no room beside it.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                _rangeTitle(group.range, ref.watch(todayProvider), l),
                style: appText(15, 22, FontWeight.w600),
              ),
              if (spent > 0)
                Text(
                  l.groupSpent(ltrIsolate(formatMinor(spent, decimals))),
                  style: appText(14, 22, FontWeight.w400, tokens.ink2),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The name of a day or a month, or the first and last day of a week.
String _rangeTitle(DateRange range, LocalDate today, AppLocalizations l) {
  final DateRange(:start, :end) = range;
  if (start == end) return dayLabel(start, today, l);
  if (start == start.firstOfMonth && end == start.lastOfMonth) {
    return monthYearLabel(start, l.localeName);
  }
  return rangeLabel(range, l.localeName, today: today);
}

class _GroupRow extends ConsumerWidget {
  const _GroupRow(
    this.txn, {
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.showDay,
    required this.dismissible,
    required this.walletId,
  });

  static const _corner = Radius.circular(24);
  static const double _edge = 2;

  final Txn txn;
  final bool isFirst;
  final bool isLast;
  final bool showDay;
  final bool dismissible;
  final String? walletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final row = ColoredBox(
      color: context.tokens.s1,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          isFirst ? _edge : 0,
          16,
          isLast ? _edge : 0,
        ),
        child: TxnRow(
          txn,
          walletId: walletId,
          showDay: showDay,
          isLast: isLast,
          onTap: () => context.push<void>('/txn/${txn.id}'),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: isFirst ? _corner : Radius.zero,
        bottom: isLast ? _corner : Radius.zero,
      ),
      child: dismissible ? _deletable(context, ref, row) : row,
    );
  }

  Widget _deletable(BuildContext context, WidgetRef ref, Widget row) {
    Future<bool> delete() => tryDeleteTxn(context, ref, txn);

    return MergeSemantics(
      child: Semantics(
        customSemanticsActions: {
          CustomSemanticsAction(label: context.l10n.deleteTxn): delete,
        },
        // To a screen reader, a row that can be swiped is one that scrolls, and
        // scrolling it would delete it. The action above is enough there.
        child: MediaQuery.accessibleNavigationOf(context)
            ? row
            : Dismissible(
                key: ValueKey(txn.id),
                // The row leaves with the transaction, when the list is read
                // again.
                confirmDismiss: (_) => delete(),
                resizeDuration: null,
                movementDuration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                background: const _DeleteBackground(
                  AlignmentDirectional.centerStart,
                ),
                secondaryBackground: const _DeleteBackground(
                  AlignmentDirectional.centerEnd,
                ),
                child: row,
              ),
      ),
    );
  }
}

/// Behind a row that is swiped, with the icon on the side that opens first.
class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground(this.alignment);

  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Container(
    color: context.tokens.dangerButton,
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: AppIcon('trash', color: context.tokens.onDangerButton),
  );
}
