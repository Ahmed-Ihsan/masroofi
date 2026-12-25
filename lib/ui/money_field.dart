import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/providers.dart';
import '../core/context.dart';
import '../core/currency.dart';
import '../core/money.dart';
import '../core/text_normalize.dart';
import '../core/theme/app_theme.dart';
import 'app_text_field.dart';

const _minus = '\u2212';

/// A field for an amount in the active currency.
class MoneyField extends ConsumerStatefulWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.onChanged,
    this.initial,
    this.allowNegative = false,
    this.helper,
  });

  final String label;

  /// Called with null while the field holds no valid amount.
  final ValueChanged<int?> onChanged;
  final int? initial;
  final bool allowNegative;
  final String? helper;

  @override
  ConsumerState<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends ConsumerState<MoneyField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final decimals = ref.read(activeCurrencyProvider)?.decimals ?? 0;
    _controller = TextEditingController(
      text: switch (widget.initial) {
        null => '',
        final minor =>
          '${minor < 0 ? _minus : ''}'
              '${formatMinor(minor, decimals)}',
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? _parse(int decimals) => parseMinor(
    _controller.text,
    decimals,
    allowNegative: widget.allowNegative,
  );

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeCurrencyProvider);
    final decimals = active?.decimals ?? 0;
    // A sign or a point alone is the start of an amount, not a mistake.
    final isStarted = _controller.text.contains(RegExp(r'\d'));
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AppTextField(
      label: widget.label,
      controller: _controller,
      onChanged: (_) {
        setState(() {});
        widget.onChanged(_parse(decimals));
      },
      helper: widget.helper,
      error: isStarted && _parse(decimals) == null
          ? context.l10n.invalidAmount
          : null,
      suffix: switch (active) {
        null => null,
        (:final code, decimals: _) =>
          isRtl ? currencyByCode(code).symbolAr : code,
      },
      style: appText(
        20,
        24,
        FontWeight.w600,
        context.tokens.ink,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      textDirection: TextDirection.ltr,
      textAlign: isRtl ? TextAlign.right : TextAlign.left,
      keyboardType: TextInputType.numberWithOptions(
        decimal: decimals > 0,
        signed: widget.allowNegative,
      ),
      inputFormatters: [
        MoneyInputFormatter(allowNegative: widget.allowNegative),
      ],
    );
  }
}

/// Groups the digits in thousands while they are typed.
///
/// It removes only the commas it has added itself. Any other comma stays, so
/// that `1,5` is an invalid amount and never 15.
class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter({this.allowNegative = false});

  final bool allowNegative;

  static final _allowed = RegExp('^$_minus?[0-9.,]*\$');
  static final _invisible = RegExp('[\\s\u2066-\u2069\u200E\u200F]');
  static final _thousands = RegExp(r'\B(?=(\d{3})+$)');
  static final _leadingZeros = RegExp(r'^0+(?=\d)');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final wasGrouped = _isGrouped(oldValue.text);
    if (wasGrouped && _deletesOnlyComma(oldValue, newValue)) {
      return _regroup(_deleteNextDigit(oldValue, newValue));
    }

    final text = _normalize(newValue.text);
    if (!_allowed.hasMatch(text)) return oldValue;
    if (!allowNegative && text.startsWith(_minus)) return oldValue;

    final commasAreOurs =
        !text.contains(',') ||
        _isGrouped(text) ||
        (wasGrouped && _addsNoComma(oldValue, newValue));
    return commasAreOurs ? _regroup(newValue) : _withText(newValue, text);
  }

  /// [value] with its commas in the right places.
  static TextEditingValue _regroup(TextEditingValue value) =>
      _withText(value, _group(_normalize(value.text).replaceAll(',', '')));

  /// [value] showing [result], which has the same digits.
  static TextEditingValue _withText(TextEditingValue value, String result) {
    // The caret stays before the same digits, whatever commas are added.
    final caret = value.selection.isValid
        ? value.selection.end
        : value.text.length;
    final digitsAfter = _normalize(value.text.substring(caret))
        .replaceAll(',', '')
        .length;
    return TextEditingValue(
      text: result,
      selection: TextSelection.collapsed(
        offset: _offsetBefore(result, digitsAfter),
      ),
    );
  }

  static String _normalize(String text) =>
      toLatinDigits(text)
          .replaceAll(_invisible, '')
          .replaceAll('\u066B', '.')
          .replaceAll('\u066C', ',')
          // The comma of Arabic keyboards.
          .replaceAll('\u060C', ',')
          .replaceAll('-', _minus);

  /// Groups the whole part of [plain], which has no commas.
  static String _group(String plain) {
    final sign = plain.startsWith(_minus) ? _minus : '';
    final digits = plain.substring(sign.length);
    final point = digits.indexOf('.');
    final whole = point < 0 ? digits : digits.substring(0, point);
    final fraction = point < 0 ? '' : digits.substring(point);
    final grouped = whole
        .replaceFirst(_leadingZeros, '')
        .replaceAll(_thousands, ',');
    return '$sign$grouped$fraction';
  }

  static bool _isGrouped(String text) =>
      _group(text.replaceAll(',', '')) == text;

  /// Whether the edit only deleted text, or inserted some without a comma.
  static bool _addsNoComma(TextEditingValue before, TextEditingValue after) {
    final selection = before.selection;
    if (!selection.isValid) return false;
    final head = selection.textBefore(before.text);
    final tail = selection.textAfter(before.text);
    final text = after.text;
    if (text.length >= head.length + tail.length &&
        text.startsWith(head) &&
        text.endsWith(tail)) {
      final inserted = text.substring(head.length, text.length - tail.length);
      return !_normalize(inserted).contains(',');
    }
    // Backspace or delete. Any other change cannot be explained: be careful.
    return selection.isCollapsed && text.length == before.text.length - 1;
  }

  static bool _deletesOnlyComma(
    TextEditingValue before,
    TextEditingValue after,
  ) =>
      before.selection.isValid &&
      before.selection.isCollapsed &&
      after.selection.isValid &&
      after.text.length == before.text.length - 1 &&
      after.text.replaceAll(',', '') == before.text.replaceAll(',', '');

  /// The comma would come back at once, so the key deletes the digit behind
  /// it: the one before for backspace, and the one after for delete.
  static TextEditingValue _deleteNextDigit(
    TextEditingValue before,
    TextEditingValue after,
  ) {
    final caret = after.selection.end;
    final isBackspace = caret < before.selection.end;
    final start = isBackspace ? caret - 1 : caret;
    return after.replaced(TextRange(start: start, end: start + 1), '');
  }

  /// The offset in [text] with [count] characters after it, commas aside.
  static int _offsetBefore(String text, int count) {
    var offset = text.length;
    var left = count;
    while (offset > 0 && left > 0) {
      offset--;
      if (text[offset] != ',') left--;
    }
    return offset;
  }
}
