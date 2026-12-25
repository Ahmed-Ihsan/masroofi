import 'package:material_ui/material_ui.dart';

import '../core/context.dart';

/// A rounded surface that groups rows or facts.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// For a card that is not on the background of a page.
  final Color? color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color ?? context.tokens.s1,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Padding(padding: padding, child: child),
  );
}
