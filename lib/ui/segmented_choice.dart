import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';
import 'pressable.dart';

/// A few options side by side, one of which is selected.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  }) : icons = null,
       flexes = null;

  /// Inside a card: smaller, with an icon in each option. [flexes] shares the
  /// width between the options.
  const SegmentedChoice.onCard({
    super.key,
    required this.label,
    required this.options,
    required List<String> this.icons,
    required List<int> this.flexes,
    required this.selected,
    required this.onChanged,
  });

  /// Names the group for screen readers.
  final String label;
  final List<(T value, String label)> options;
  final List<String>? icons;
  final List<int>? flexes;
  final T selected;
  final ValueChanged<T> onChanged;

  bool get _isOnCard => icons != null;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _isOnCard ? context.tokens.s2 : context.tokens.s1,
        borderRadius: BorderRadius.circular(_isOnCard ? 20 : 22),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: [
            for (final (index, (value, label)) in options.indexed)
              Expanded(
                flex: flexes?[index] ?? 1,
                child: _segment(context, value, label, icons?[index]),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _segment(BuildContext context, T value, String label, String? icon) {
    final tokens = context.tokens;
    final isSelected = value == selected;
    final color = isSelected
        ? tokens.onLime
        : _isOnCard
        ? tokens.ink
        : tokens.ink2;
    final weight = isSelected ? FontWeight.w600 : FontWeight.w500;
    final radius = BorderRadius.circular(_isOnCard ? 16 : 18);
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
                child: Row(
                  spacing: 6,
                  children: [
                    if (icon != null)
                      AppIcon(icon, size: 17, color: color, strokeWidth: 2),
                    Text(
                      label,
                      style: _isOnCard
                          ? appText(14, 22, weight, color)
                          : appText(15, 23, weight, color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
