import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_screen.dart';
import '../../ui/category_disk.dart';
import '../../ui/circle_button.dart';
import '../../ui/load_error.dart';
import '../../ui/page_header.dart';
import '../../ui/pressable.dart';
import '../../ui/segmented_choice.dart';
import '../../ui/settings_row.dart';
import '../../ui/surface_card.dart';
import '../../ui/toast.dart';
import 'archived_categories_sheet.dart';
import 'category_sheet.dart';

/// The categories of one type at a time. Their handles move them.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  CategoryType _type = CategoryType.expense;

  /// The ids of all categories of a type as they were just dropped, until that
  /// is saved and read again. Without it the row would jump back for a moment.
  ({CategoryType type, List<String> ids})? _dropped;

  List<TxnCategory> _inOrder(List<TxnCategory> ofType) {
    final dropped = _dropped;
    if (dropped == null || dropped.type != _type) return ofType;
    final places = {for (final (i, id) in dropped.ids.indexed) id: i};
    return [...ofType]..sort(
      (a, b) => (places[a.id] ?? places.length).compareTo(
        places[b.id] ?? places.length,
      ),
    );
  }

  Future<void> _move(List<TxnCategory> ofType, int from, int to) async {
    final active = [
      for (final category in ofType)
        if (!category.archived) category.id,
    ];
    active.insert(to, active.removeAt(from));
    // Archived categories keep their places between the others.
    final moved = active.iterator;
    final order = [
      for (final TxnCategory(:id, :archived) in ofType)
        if (archived) id else (moved..moveNext()).current,
    ];
    setState(() => _dropped = (type: _type, ids: order));
    try {
      await ref.read(categoryRepositoryProvider).reorder(order);
    } catch (error, stack) {
      reportError(error, stack, 'while ordering the categories');
      if (!mounted) return;
      setState(() => _dropped = null);
      showToast(context, context.l10n.saveFailed, icon: 'alert');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final tokens = context.tokens;
    ref.listen(categoriesProvider, (_, _) => setState(() => _dropped = null));
    return AppScreen(
      gap: 18,
      header: SubHeader(
        l.categories,
        action: CircleButton(
          'plus',
          l.newCategory,
          () => showCategorySheet(context, type: _type),
          color: tokens.onLime,
          background: tokens.lime,
        ),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SegmentedChoice(
            label: l.categoryTypes,
            options: [
              (CategoryType.expense, l.expense),
              (CategoryType.income, l.income),
            ],
            selected: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
        ),
        ...switch (ref.watch(categoriesProvider)) {
          AsyncData(:final value) => _content(value, l),
          AsyncError() => [
            SliverToBoxAdapter(
              child: LoadError(() => ref.invalidate(categoriesProvider)),
            ),
          ],
          // For a moment only.
          _ => const <Widget>[],
        },
      ],
    );
  }

  List<Widget> _content(List<TxnCategory> all, AppLocalizations l) {
    final ofType = _inOrder([
      for (final category in all)
        if (category.type == _type) category,
    ]);
    final active = [
      for (final category in ofType)
        if (!category.archived) category,
    ];
    return [
      DecoratedSliver(
        decoration: BoxDecoration(
          color: context.tokens.s1,
          borderRadius: BorderRadius.circular(24),
        ),
        sliver: SliverPadding(
          // The sides are inside the rows, so that a held one is as wide.
          padding: const EdgeInsets.symmetric(vertical: 4),
          sliver: SliverReorderableList(
            itemCount: active.length,
            onReorderItem: (from, to) => _move(ofType, from, to),
            proxyDecorator: _lifted,
            itemBuilder: (_, index) => _CategoryRow(
              active[index],
              key: ValueKey(active[index].id),
              index: index,
              isLast: index == active.length - 1,
            ),
          ),
        ),
      ),
      if (active.length < ofType.length)
        SliverToBoxAdapter(
          child: SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SettingsRow(
              icon: 'archive',
              label: l.archivedItems,
              isLast: true,
              onTap: () => showArchivedCategories(context, _type),
            ),
          ),
        ),
    ];
  }

  /// A held row is over the others, without the card behind it.
  Widget _lifted(Widget child, int _, Animation<double> _) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.tokens.s2,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(
    this.category, {
    super.key,
    required this.index,
    required this.isLast,
  });

  final TxnCategory category;
  final int index;

  /// The last row has no line under it.
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: tokens.line)),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 1),
          child: Row(
            children: [
              Expanded(
                child: Pressable(
                  onTap: () => showCategorySheet(
                    context,
                    edit: category,
                    type: category.type,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  // The list makes each row one stop, with the actions that move
                  // it.
                  isOwnNode: false,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 60),
                    child: Row(
                      spacing: 12,
                      children: [
                        CategoryDisk(
                          icon: category.icon,
                          color: category.color,
                          size: 38,
                        ),
                        Expanded(
                          child: Text(
                            categoryName(category, context.l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: appText(16, 25, FontWeight.w500, tokens.ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                // With a colour, all of it can be touched.
                child: Container(
                  width: 48,
                  height: 60,
                  color: Colors.transparent,
                  alignment: Alignment.center,
                  child: AppIcon(
                    'grip',
                    size: 20,
                    color: tokens.ink2,
                    strokeWidth: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
