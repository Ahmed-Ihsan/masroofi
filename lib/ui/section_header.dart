import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'pressable.dart';

/// The title of a part of a page, with an optional link at its end.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.link, this.onLink});

  final String title;
  final String? link;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 32),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: appText(17, 26, FontWeight.w600)),
          ),
        ),
        if (link case final link?)
          Pressable(
            onTap: onLink,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  link,
                  style: appText(
                    14,
                    22,
                    FontWeight.w500,
                    context.tokens.accent,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
