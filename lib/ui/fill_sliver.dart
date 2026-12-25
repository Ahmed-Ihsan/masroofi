import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'app_screen.dart';

/// Gives [child] what is left of an [AppScreen] with a bottom, or as much as it
/// needs with large text.
class FillSliver extends StatelessWidget {
  const FillSliver({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (_, constraints) => SliverToBoxAdapter(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(
            0,
            constraints.viewportMainAxisExtent -
                constraints.precedingScrollExtent -
                AppScreen.endSpace,
          ),
        ),
        child: child,
      ),
    ),
  );
}
