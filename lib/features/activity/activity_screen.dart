import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../domain/txn_grouping.dart';
import '../../ui/app_button.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';
import '../../ui/empty_sliver.dart';
import '../../ui/load_error.dart';
import '../../ui/page_header.dart';
import '../../ui/search_field.dart';
import '../../ui/segmented_choice.dart';
import '../../ui/txn_group_list.dart';
import 'activity_providers.dart';
import 'filter_sheet.dart';

/// Every transaction, to search, filter, edit and delete.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  late final _search = TextEditingController(
    text: ref.read(activityFilterProvider).query,
  );
  var _groupBy = GroupBy.day;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilter(ActivityData activity) async {
    final chosen = await showFilterSheet(
      context,
      filter: ref.read(activityFilterProvider),
      categories: activity.categories,
      wallets: activity.wallets,
    );
    if (chosen == null || !mounted) return;
    ref.read(activityFilterProvider.notifier).set(chosen);
  }

  void _setQuery(String query) {
    final filter = ref.read(activityFilterProvider);
    ref
        .read(activityFilterProvider.notifier)
        .set(filter.copyWith(query: query));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Cleared or replaced from elsewhere, and not by typing.
    ref.listen(activityFilterProvider.select((f) => f.query), (_, query) {
      if (query != _search.text) _search.text = query;
    });
    final activity = watchActivity(ref, _groupBy, l);
    final isFiltered = ref.watch(
      activityFilterProvider.select((f) => f.isActive),
    );

    return AppScreen(
      gap: 18,
      header: PageHeader(
        l.tabActivity,
        l.activitySubtitle,
        action: switch (activity) {
          AsyncData(:final value) when value.hasTxns => CircleButton(
            'filter',
            isFiltered ? l.filterOn : l.filter,
            () => _openFilter(value),
            dot: isFiltered,
          ),
          _ => null,
        },
      ),
      slivers: switch (activity) {
        AsyncData(:final value) when !value.hasTxns => [
          EmptySliver(l.noTxns, icon: 'list'),
        ],
        AsyncData(:final value) => [
          ..._controls(l),
          if (value.groups.isEmpty)
            EmptySliver(
              l.noResults,
              icon: 'search',
              action: AppButton(
                l.clearFilter,
                ref.read(activityFilterProvider.notifier).clear,
                kind: AppButtonKind.secondary,
              ),
            )
          else
            TxnGroupList(groups: value.groups, dismissible: true),
        ],
        AsyncError() => [
          SliverToBoxAdapter(child: LoadError(() => retryActivity(ref))),
        ],
        // For a moment only.
        _ => _controls(l),
      },
    );
  }

  List<Widget> _controls(AppLocalizations l) => [
    SliverToBoxAdapter(
      child: SearchField(
        hint: l.searchTxns,
        controller: _search,
        onChanged: _setQuery,
      ),
    ),
    SliverToBoxAdapter(
      child: SegmentedChoice(
        label: l.groupBy,
        options: [
          (GroupBy.day, l.daily),
          (GroupBy.week, l.weekly),
          (GroupBy.month, l.monthly),
        ],
        selected: _groupBy,
        onChanged: (by) => setState(() => _groupBy = by),
      ),
    ),
  ];
}
