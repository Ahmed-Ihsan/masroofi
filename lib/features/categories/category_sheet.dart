import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/category_name.dart';
import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/report_error.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models.dart';
import '../../ui/app_button.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_sheet.dart';
import '../../ui/app_text_field.dart';
import '../../ui/category_disk.dart';
import '../../ui/error_note.dart';
import '../../ui/pressable.dart';
import '../../ui/toast.dart';

/// Adds a category of [type], or changes or archives [edit]. Returns it once it
/// is saved, or null when it is archived or the sheet is closed.
Future<TxnCategory?> showCategorySheet(
  BuildContext context, {
  TxnCategory? edit,
  required CategoryType type,
}) => showAppSheet<TxnCategory>(
  context,
  title: edit == null ? context.l10n.newCategory : context.l10n.editCategory,
  builder: (_) => _CategoryForm(edit: edit, type: type),
);

const _icons = [
  'coffee',
  'food',
  'cart',
  'bag',
  'car',
  'house2',
  'book',
  'game',
  'gift',
  'health',
  'phone',
  'laptop',
];

const _colors = [
  CategoryColor.green,
  CategoryColor.blue,
  CategoryColor.orange,
  CategoryColor.aqua,
  CategoryColor.yellow,
  CategoryColor.pink,
  CategoryColor.violet,
];

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({required this.edit, required this.type});

  final TxnCategory? edit;
  final CategoryType type;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  TextEditingController? _name;
  late String _icon = widget.edit?.icon ?? _icons.first;
  late CategoryColor _color = widget.edit?.color ?? _colors.first;

  /// While working, and after it worked: the sheet is closing then.
  bool _isBusy = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Not in initState: the name of a built-in category needs the language.
    _name ??= TextEditingController(
      text: switch (widget.edit) {
        null => '',
        final edit => categoryName(edit, context.l10n),
      },
    );
  }

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  Future<void> _save() => _finish(
    () async {
      final repository = ref.read(categoryRepositoryProvider);
      final name = _name!.text.trim();
      final TxnCategory category;
      if (widget.edit case final edit?) {
        // A built-in category is translated until its name is changed.
        final isRenamed = name != categoryName(edit, context.l10n);
        category = edit.copyWith(
          name: isRenamed ? () => name : null,
          nameKey: isRenamed ? () => null : null,
          icon: _icon,
          color: _color,
        );
      } else {
        category = TxnCategory(
          id: const Uuid().v4(),
          name: name,
          type: widget.type,
          icon: _icon,
          color: _color,
          sortOrder: await repository.nextSortOrder(widget.type),
        );
      }
      await repository.save(category);
      return category;
    },
    error: context.l10n.saveFailed,
    doing: 'while saving a category',
  );

  Future<void> _archive(TxnCategory category) => _finish(
    () async {
      await ref.read(categoryRepositoryProvider).setArchived(category.id, true);
      return null;
    },
    done: context.l10n.categoryArchived,
    error: context.l10n.archiveFailed,
    doing: 'while archiving a category',
  );

  /// Runs [work], then closes the sheet with its result and the message [done],
  /// if any. Or shows [error] and leaves the sheet as it was.
  Future<void> _finish(
    Future<TxnCategory?> Function() work, {
    String? done,
    required String error,
    required String doing,
  }) async {
    // A second tap can come before the buttons are disabled.
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      final result = await work();
      if (!mounted) return;
      if (done != null) showToast(context, done);
      Navigator.pop(context, result);
    } catch (exception, stack) {
      reportError(exception, stack, doing);
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final edit = widget.edit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 12,
          children: [
            CategoryDisk(icon: _icon, color: _color, size: 56),
            Expanded(
              child: AppTextField(
                label: l.name,
                controller: _name!,
                onChanged: (_) => setState(() {}),
                onSheet: true,
              ),
            ),
          ],
        ),
        _group(
          l.icon,
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              // Six in a row, or fewer when they would be too small to tap.
              final width = constraints.maxWidth;
              final columns = ((width + gap) / (48 + gap)).floor().clamp(1, 6);
              final size = (width + gap) / columns - gap;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final icon in {
                    // One that a built-in category has.
                    if (edit != null && !_icons.contains(edit.icon)) edit.icon,
                    ..._icons,
                  })
                    // Rounding could push the last one to the next line.
                    SizedBox(
                      width: size - 0.01,
                      height: 50,
                      child: _iconOption(icon),
                    ),
                ],
              );
            },
          ),
        ),
        _group(
          l.color,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 4,
            children: [
              for (final color in {
                if (edit != null && !_colors.contains(edit.color)) edit.color,
                ..._colors,
              })
                _colorOption(color),
            ],
          ),
        ),
        if (_error case final error?) ErrorNote(error),
        AppButton(
          l.saveCategory,
          _name!.text.trim().isEmpty || _isBusy ? null : _save,
        ),
        if (edit != null && !edit.archived) _archiving(edit),
      ],
    );
  }

  Widget _archiving(TxnCategory edit) {
    final l = context.l10n;
    // Unknown for a moment only, when it cannot be archived yet.
    final others = ref.watch(
      categoriesProvider.select(
        (all) => all.value?.any(
          (c) => c.type == edit.type && c.id != edit.id && !c.archived,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          l.archiveCategory,
          others == true && !_isBusy ? () => _archive(edit) : null,
          kind: AppButtonKind.quiet,
          icon: 'archive',
        ),
        if (others == false)
          Text(
            l.onlyActiveCategory,
            textAlign: TextAlign.center,
            style: appText(13, 20, FontWeight.w400, context.tokens.ink2),
          ),
      ],
    );
  }

  Widget _group(String label, Widget options) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: appText(14, 21, FontWeight.w400, context.tokens.ink2),
        ),
      ),
      Semantics(
        container: true,
        explicitChildNodes: true,
        label: label,
        child: options,
      ),
    ],
  );

  Widget _iconOption(String icon) {
    final tokens = context.tokens;
    final isSelected = icon == _icon;
    final radius = BorderRadius.circular(17);
    return Pressable(
      onTap: () => setState(() => _icon = icon),
      selected: isSelected,
      label: _iconName(icon, context.l10n),
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(
          color: isSelected ? tokens.lime : tokens.s2,
          borderRadius: radius,
        ),
        child: Center(
          child: AppIcon(
            icon,
            size: 23,
            color: isSelected ? tokens.onLime : tokens.ink,
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  Widget _colorOption(CategoryColor color) {
    final tokens = context.tokens;
    final isSelected = color == _color;
    final radius = BorderRadius.circular(16);
    return Pressable(
      onTap: () => setState(() => _color = color),
      selected: isSelected,
      label: _colorName(color, context.l10n),
      borderRadius: radius,
      // 48 pixels to tap around a shape of 44.
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: tokens.category(color),
            borderRadius: radius,
          ),
          child: isSelected
              ? Center(
                  child: AppIcon(
                    'check',
                    color: tokens.diskInk,
                    strokeWidth: 2.8,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  static String _iconName(String icon, AppLocalizations l) => switch (icon) {
    'coffee' => l.iconCoffee,
    'food' => l.iconFood,
    'cart' => l.iconCart,
    'bag' => l.iconBag,
    'car' => l.iconCar,
    'house2' => l.iconBuilding,
    'book' => l.iconEducation,
    'game' => l.iconGames,
    'gift' => l.iconGift,
    'health' => l.iconHealth,
    'phone' => l.iconPhone,
    'laptop' => l.iconLaptop,
    _ => l.iconCurrent,
  };

  static String _colorName(CategoryColor color, AppLocalizations l) =>
      switch (color) {
        CategoryColor.blue => l.colorBlue,
        CategoryColor.orange => l.colorOrange,
        CategoryColor.aqua => l.colorAqua,
        CategoryColor.yellow => l.colorYellow,
        CategoryColor.pink => l.colorPink,
        CategoryColor.green => l.colorGreen,
        CategoryColor.violet => l.colorViolet,
        CategoryColor.red => l.colorRed,
        CategoryColor.gray => l.colorGray,
      };
}
