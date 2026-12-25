import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'circle_button.dart';

/// The top of a tab: a large title, a short line and at most one button.
class PageHeader extends StatelessWidget {
  const PageHeader(this.title, this.subtitle, {super.key, this.action});

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 16,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: appText(28, 38, FontWeight.w600)),
            ),
            Text(
              subtitle,
              style: appText(14, 22, FontWeight.w400, context.tokens.ink2),
            ),
          ],
        ),
      ),
      ?action,
    ],
  );
}

/// The top of a page opened from another one.
class SubHeader extends StatelessWidget {
  const SubHeader(this.title, {super.key, this.close = false, this.action});

  final String title;

  /// Shows a cross in place of the back arrow.
  final bool close;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      spacing: 14,
      children: [
        CircleButton(
          close ? 'x' : 'back',
          close ? l.close : l.back,
          () => Navigator.maybePop(context),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: appText(20, 30, FontWeight.w600)),
          ),
        ),
        ?action,
      ],
    );
  }
}
