import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_sheet.dart';
import '../../ui/archived_row.dart';
import '../../ui/category_disk.dart';

/// Lists the archived categories of [type], to bring them back.
Future<void> showArchivedCategories(BuildContext context, CategoryType type) =>
    showAppSheet<void>(
      context,
      title: context.l10n.archivedItems,
      builder: (_) => _ArchivedCategories(type),
    );

class _ArchivedCategories extends ConsumerWidget {
  const _ArchivedCategories(this.type);

  final CategoryType type;

  List<TxnCategory> _archivedIn(AsyncValue<List<TxnCategory>> categories) => [
    for (final category in categories.value ?? const <TxnCategory>[])
      if (category.type == type && category.archived) category,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Closes with the last one.
    ref.listen(categoriesProvider, (before, now) {
      final hadSome = before != null && _archivedIn(before).isNotEmpty;
      if (hadSome && now.hasValue && _archivedIn(now).isEmpty) {
        Navigator.pop(context);
      }
    });
    return Column(
      spacing: 8,
      children: [
        for (final category in _archivedIn(ref.watch(categoriesProvider)))
          _ArchivedCategory(category, key: ValueKey(category.id)),
      ],
    );
  }
}

class _ArchivedCategory extends ConsumerWidget {
  const _ArchivedCategory(this.category, {super.key});

  final TxnCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = categoryName(category, context.l10n);
    return ArchivedRow(
      name: name,
      onRestore: () =>
          ref.read(categoryRepositoryProvider).setArchived(category.id, false),
      child: Row(
        spacing: 12,
        children: [
          CategoryDisk(icon: category.icon, color: category.color, size: 38),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: appText(16, 25, FontWeight.w500, context.tokens.ink),
            ),
          ),
        ],
      ),
    );
  }
}
