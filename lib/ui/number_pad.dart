import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// The keys to type an amount with. [onKey] gets what `AmountInput.press`
/// takes: a digit, `000`, or `.` in a currency with decimals.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.decimals,
    required this.onKey,
    required this.onBackspace,
  });

  static const double _gap = 8;
  static const double _keyHeight = 62;
  static const double _minKeyHeight = 48;

  /// The screen height that [_keyHeight] is designed for.
  static const double _fullScreen = 844;

  final int decimals;
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    final height =
        (_keyHeight * MediaQuery.sizeOf(context).height / _fullScreen).clamp(
          _minKeyHeight,
          _keyHeight,
        );
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      [decimals == 0 ? '000' : '.', '0', null],
    ];
    // Like a phone: 1-2-3 runs from the left in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          for (final row in rows)
            SizedBox(
              height: height,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  for (final key in row) Expanded(child: _key(context, key)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// The backspace key when [key] is null.
  Widget _key(BuildContext context, String? key) {
    final tokens = context.tokens;
    final l = context.l10n;
    final radius = BorderRadius.circular(20);
    return Pressable(
      onTap: key == null ? onBackspace : () => onKey(key),
      label: switch (key) {
        null => l.deleteDigit,
        '.' => l.decimalPoint,
        _ => null,
      },
      borderRadius: radius,
      child: Ink(
        decoration: BoxDecoration(color: tokens.s1, borderRadius: radius),
        padding: const EdgeInsets.all(4),
        child: Center(
          child: key == null
              ? AppIcon('del', size: 26, color: tokens.ink)
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    key,
                    style: appText(25, 38, FontWeight.w500, tokens.ink),
                  ),
                ),
        ),
      ),
    );
  }
}
