import 'package:material_ui/material_ui.dart';

import '../core/context.dart';

/// How much of something is used. The percentage is always written next to it,
/// so it is silent for screen readers.
class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.percent,
    required this.color,
    this.height = 8,
    this.track,
  });

  /// More than 100 fills the bar.
  final int percent;
  final Color color;
  final double height;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: track ?? context.tokens.s2,
          borderRadius: radius,
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: percent.clamp(0, 100) / 100,
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: radius),
          ),
        ),
      ),
    );
  }
}
