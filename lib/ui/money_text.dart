import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/providers.dart';
import '../core/context.dart';
import '../core/currency.dart';
import '../core/money.dart';

enum MoneySign {
  /// A minus sign when negative, and otherwise nothing.
  balance,

  /// A minus sign before a positive amount.
  expense,

  /// A plus sign before a positive amount.
  income,
}

/// An amount in the active currency, on one line. It shrinks when there is no
/// room for it, and is never cut.
class MoneyText extends ConsumerWidget {
  const MoneyText(
    this.minor, {
    super.key,
    this.typed,
    this.sign = MoneySign.balance,
    this.showCurrency = false,
    this.style,
    this.currencySize = 16,
    this.currencyColor,
    this.alignment = AlignmentDirectional.centerStart,
  });

  final int minor;

  /// Shown in place of [minor] while it is typed: `3.` is not yet `3`.
  final String? typed;
  final MoneySign sign;
  final bool showCurrency;
  final TextStyle? style;

  /// The font size of the currency.
  final double currencySize;

  /// That of the amount when null.
  final Color? currencyColor;

  /// Where a shrunk amount is placed.
  final AlignmentGeometry alignment;

  static const _minus = '\u2212';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeCurrencyProvider);
    final digits = typed ?? formatMinor(minor, active?.decimals ?? 0);
    final signText = switch (sign) {
      _ when minor == 0 => '',
      MoneySign.balance => minor < 0 ? _minus : '',
      MoneySign.expense => _minus,
      MoneySign.income => '+',
    };
    final currency = showCurrency && active != null
        ? currencyByCode(active.code)
        : null;
    final isArabic = context.l10n.localeName == 'ar';
    final style = DefaultTextStyle.of(context).style
        .merge(this.style)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return Semantics(
      label: _spoken(context, digits, switch (currency) {
        null => null,
        final c => isArabic ? c.nameAr : c.nameEn,
      }),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text.rich(
          TextSpan(
            text: ltrIsolate('$signText$digits'),
            children: [
              if (currency != null) ...[
                TextSpan(
                  text: '\u00A0',
                  // As wide as the gap of 8 pixels in the design.
                  style: TextStyle(fontSize: min(style.fontSize ?? 14, 32)),
                ),
                TextSpan(
                  text: isArabic ? currency.symbolAr : currency.code,
                  style: TextStyle(
                    fontSize: currencySize,
                    color: currencyColor,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ],
          ),
          style: style,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }

  String _spoken(BuildContext context, String digits, String? currencyName) {
    final amount = currencyName == null ? digits : '$digits $currencyName';
    return switch (sign) {
      MoneySign.expense => context.l10n.spokenExpense(amount),
      MoneySign.income => context.l10n.spokenIncome(amount),
      MoneySign.balance when minor < 0 => context.l10n.spokenNegative(amount),
      MoneySign.balance => amount,
    };
  }
}
