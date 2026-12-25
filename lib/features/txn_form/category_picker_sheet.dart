import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_sheet.dart';
import '../categories/category_sheet.dart';
import 'category_grid.dart';

/// Every category of [type], and a button to add one. Returns the chosen or
/// added one, or null when the sheet is closed.
Future<TxnCategory?> showCategoryPicker(
  BuildContext context, {
  required CategoryType type,
  required List<TxnCategory> categories,
  required String? selectedId,
  String? title,
}) => showAppSheet<TxnCategory>(
  context,
  title: title ?? context.l10n.allCategories,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 18,
    children: [
      CategoryGrid(
        categories: categories,
        selectedId: selectedId,
        onSelect: (category) => Navigator.pop(context, category),
      ),
      AppButton(
        context.l10n.newCategory,
        () async {
          final added = await showCategorySheet(context, type: type);
          if (added != null && context.mounted) Navigator.pop(context, added);
        },
        kind: AppButtonKind.secondary,
        icon: 'plus',
      ),
    ],
  ),
);
