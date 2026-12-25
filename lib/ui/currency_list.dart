import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/currency.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';
import 'search_field.dart';
import 'surface_card.dart';

/// The currency of the phone's region. The app's own locale has no region.
Currency suggestedCurrency(BuildContext context) => suggestCurrency(
  View.of(context).platformDispatcher.locales
      .map((locale) => locale.countryCode)
      .nonNulls
      .firstOrNull,
);

/// Every currency with a search box. It does not scroll by itself.
class CurrencyList extends StatefulWidget {
  const CurrencyList({
    super.key,
    required this.selected,
    required this.onSelect,
    this.onSheet = false,
  });

  /// The code of the marked currency.
  final String? selected;
  final ValueChanged<Currency> onSelect;

  /// Whether it is on a bottom sheet, which needs backgrounds that stand out.
  final bool onSheet;

  @override
  State<CurrencyList> createState() => _CurrencyListState();
}

class _CurrencyListState extends State<CurrencyList> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SearchField(
          hint: l.currencySearch,
          controller: _search,
          onChanged: (_) => setState(() {}),
          onSheet: widget.onSheet,
        ),
        if (_search.text.trim().isEmpty)
          ..._sections(context)
        else
          _results(context),
      ],
    );
  }

  List<Widget> _sections(BuildContext context) {
    final l = context.l10n;
    final suggested = suggestedCurrency(context);
    final others = kCurrencies.where((c) => c != suggested);
    return [
      for (final (title, currencies) in [
        (l.currencySuggested, [suggested]),
        (l.currencyArab, others.where(kArabCurrencies.contains)),
        (l.currencyOthers, others.where((c) => !kArabCurrencies.contains(c))),
      ])
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: appText(14, 21, FontWeight.w400, context.tokens.ink2),
              ),
            ),
            _card(context, [...currencies]),
          ],
        ),
    ];
  }

  Widget _results(BuildContext context) {
    final results = searchCurrencies(_search.text);
    if (results.isNotEmpty) return _card(context, results);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Semantics(
        liveRegion: true,
        child: Text(
          context.l10n.currencyNoMatch,
          textAlign: TextAlign.center,
          style: appText(16, 26, FontWeight.w400, context.tokens.ink2),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, List<Currency> currencies) => SurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    color: widget.onSheet ? context.tokens.sheetField : null,
    child: Column(
      children: [
        for (final (index, currency) in currencies.indexed)
          _row(context, currency, isLast: index == currencies.length - 1),
      ],
    ),
  );

  Widget _row(BuildContext context, Currency currency, {required bool isLast}) {
    final tokens = context.tokens;
    final isSelected = currency.code == widget.selected;
    final isArabic = context.l10n.localeName == 'ar';
    return Pressable(
      onTap: () => widget.onSelect(currency),
      selected: isSelected,
      child: Ink(
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(bottom: BorderSide(color: tokens.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ConstrainedBox(
          // 62 pixels with the padding and the line.
          constraints: BoxConstraints(minHeight: isLast ? 50 : 49),
          child: Row(
            spacing: 14,
            children: [
              Expanded(
                child: Text(
                  isArabic ? currency.nameAr : currency.nameEn,
                  style: appText(16, 24, FontWeight.w500, tokens.ink),
                ),
              ),
              Text(
                currency.code,
                style: appText(14, 21, FontWeight.w400, tokens.ink2),
              ),
              _mark(context, isSelected),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mark(BuildContext context, bool isSelected) {
    final tokens = context.tokens;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? tokens.lime : null,
        border: isSelected ? null : Border.all(color: tokens.ink2, width: 2),
      ),
      child: isSelected
          ? Center(
              child: AppIcon(
                'check',
                size: 16,
                color: tokens.onLime,
                strokeWidth: 3,
              ),
            )
          : null,
    );
  }
}
