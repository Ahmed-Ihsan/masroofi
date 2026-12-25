import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'pressable.dart';

/// A few options side by side, one of which is selected.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// Names the group for screen readers.
  final String label;
  final List<(T value, String label)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.tokens.s1,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            for (final (value, label) in options)
              Expanded(child: _segment(context, value, label)),
          ],
        ),
      ),
    ),
  );

  Widget _segment(BuildContext context, T value, String label) {
    final tokens = context.tokens;
    final isSelected = value == selected;
    final radius = BorderRadius.circular(18);
    return Pressable(
      onTap: () => onChanged(value),
      selected: isSelected,
      borderRadius: radius,
      // Tappable up to the edge of the group, 52 pixels high, around a shape
      // of 44.
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected ? tokens.lime : null,
            borderRadius: radius,
          ),
          padding: const EdgeInsets.all(4),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Center(
              heightFactor: 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: appText(
                    15,
                    23,
                    isSelected ? FontWeight.w600 : FontWeight.w500,
                    isSelected ? tokens.onLime : tokens.ink2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
