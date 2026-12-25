import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/currency.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_icon.dart';
import '../../ui/app_sheet.dart';
import '../../ui/currency_list.dart';
import '../../ui/pressable.dart';

/// Chooses one of [options]. Returns null when the sheet is closed.
Future<T?> showChoiceSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<(T value, String label)> options,
  required T selected,
}) => showAppSheet<T>(
  context,
  title: title,
  builder: (context) => Column(
    spacing: 8,
    children: [
      for (final (value, label) in options)
        _Option(
          label,
          selected: value == selected,
          onTap: () => Navigator.pop(context, value),
        ),
    ],
  ),
);

/// Chooses a currency. [selected] is the code of the one in use.
Future<Currency?> showCurrencySheet(
  BuildContext context, {
  required String? selected,
}) => showAppSheet<Currency>(
  context,
  title: context.l10n.currency,
  builder: (context) => CurrencyList(
    selected: selected,
    onSelect: (currency) => Navigator.pop(context, currency),
    onSheet: true,
  ),
);

class _Option extends StatelessWidget {
  const _Option(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(20);
    return Pressable(
      onTap: onTap,
      selected: selected,
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: tokens.s2, borderRadius: radius),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: appText(16, 25, FontWeight.w500, tokens.ink),
                ),
              ),
              if (selected)
                AppIcon('check', color: tokens.accent, strokeWidth: 2.6),
            ],
          ),
        ),
      ),
    );
  }
}
