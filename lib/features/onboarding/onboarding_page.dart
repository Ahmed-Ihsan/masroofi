import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_screen.dart';
import '../../ui/circle_button.dart';

/// The frame of a step after the welcome page.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.step,
    required this.title,
    required this.children,
    required this.bottom,
    this.gap = 16,
  });

  /// From 1 to [_stepCount].
  final int step;
  final String title;
  final List<Widget> children;
  final Widget bottom;
  final double gap;

  static const _stepCount = 3;

  @override
  Widget build(BuildContext context) => AppScreen(
    gap: gap,
    header: Row(
      children: [
        CircleButton(
          'back',
          context.l10n.back,
          () => Navigator.maybePop(context),
        ),
        Expanded(child: Center(child: _dots(context))),
        // As wide as the button, so the dots are in the middle.
        const SizedBox(width: 48),
      ],
    ),
    slivers: [
      SliverToBoxAdapter(
        child: Semantics(
          header: true,
          child: Text(title, style: appText(30, 44, FontWeight.w600)),
        ),
      ),
      for (final child in children) SliverToBoxAdapter(child: child),
    ],
    bottom: bottom,
  );

  Widget _dots(BuildContext context) {
    final tokens = context.tokens;
    return Semantics(
      label: context.l10n.onboardingStep(step, _stepCount),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 1; i <= _stepCount; i++)
            Container(
              width: i == step ? 28 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i <= step ? tokens.accent : tokens.ink2,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
