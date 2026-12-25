import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/category_disk.dart';
import '../../ui/pressable.dart';

/// Categories to choose from, four in a row.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelect,
    this.onShowAll,
  });

  static const double _gap = 4;

  final List<TxnCategory> categories;
  final String? selectedId;
  final ValueChanged<TxnCategory> onSelect;

  /// Adds a last tile that opens the whole list.
  final VoidCallback? onShowAll;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Names would be cut after a letter or two.
    final columns = isLargeText(context) ? 2 : 4;
    final tiles = [
      for (final category in categories)
        _Tile(
          icon: category.icon,
          color: category.color,
          label: categoryName(category, l),
          selected: category.id == selectedId,
          onTap: () => onSelect(category),
        ),
      if (onShowAll case final onShowAll?)
        _Tile(
          icon: 'dots',
          color: CategoryColor.gray,
          label: l.allShort,
          onTap: onShowAll,
        ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l.category,
      child: Column(
        spacing: _gap,
        children: [
          for (var start = 0; start < tiles.length; start += columns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                ...tiles
                    .sublist(start, min(start + columns, tiles.length))
                    .map((tile) => Expanded(child: tile)),
                for (var i = tiles.length; i < start + columns; i++)
                  const Expanded(child: SizedBox()),
              ],
            ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
    this.selected,
  });

  final String icon;
  final CategoryColor color;
  final String label;
  final VoidCallback onTap;

  /// Null when it is not a category.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final isSelected = selected ?? false;
    final radius = BorderRadius.circular(22);
    return Pressable(
      onTap: onTap,
      selected: selected,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          color: isSelected ? tokens.s2 : null,
          borderRadius: radius,
          border: isSelected
              ? Border.all(color: tokens.accent, width: 2)
              : null,
        ),
        // The same with and without the border, which is inside the tile.
        padding: EdgeInsets.all(isSelected ? 2 : 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 74),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 5,
            children: [
              CategoryDisk(icon: icon, color: color),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: appText(
                  13,
                  20,
                  isSelected ? FontWeight.w600 : FontWeight.w500,
                  isSelected ? tokens.ink : tokens.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
