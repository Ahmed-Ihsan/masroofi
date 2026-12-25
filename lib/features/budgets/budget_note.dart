import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/context.dart';
import '../../core/money.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_icon.dart';

/// A short explanation after an icon.
class BudgetNote extends StatelessWidget {
  const BudgetNote(this.text, {super.key, this.icon = 'info', this.iconColor});

  final String text;
  final String icon;

  /// That of the text when null.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ink2 = context.tokens.ink2;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: AppIcon(
            icon,
            size: 18,
            color: iconColor ?? ink2,
            strokeWidth: 2,
          ),
        ),
        Expanded(
          child: Text(text, style: appText(14, 22, FontWeight.w400, ink2)),
        ),
      ],
    );
  }
}

/// Points out category budgets that are together above the one of the month.
/// They can be saved all the same.
class CategoriesAboveMonthNote extends ConsumerWidget {
  const CategoriesAboveMonthNote(this.above, {super.key});

  final ({int sum, int total}) above;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decimals = ref.watch(activeCurrencyProvider)?.decimals ?? 0;
    String money(int minor) => ltrIsolate(formatMinor(minor, decimals));
    return BudgetNote(
      context.l10n.categoriesAboveMonth(money(above.sum), money(above.total)),
      icon: 'alert',
      iconColor: context.tokens.warn,
    );
  }
}
